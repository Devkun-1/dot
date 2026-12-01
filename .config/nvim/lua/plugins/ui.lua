-- web dev icons
require("nvim-web-devicons").setup({})

-- which-key
require("which-key").setup({
	preset = "modern",
	spec = {
		{ "<leader>f", group = "Find" },
		{ "<leader>l", group = "Lazygit" },
		{ "<leader>c", group = "Code" },
		{ "<leader>b", group = "Buffer" },
		{ "<leader>t", group = "Terminal" },
		{ "<leader>h", group = "Git hunk" },
		{ "<leader>x", group = "Trouble" },
	},
})

-- noice
require("noice").setup({
	cmdline = {
		enabled = true,
		view = "cmdline_popup",
		format = {
			cmdline = { pattern = "^:", icon = "", lang = "vim" },
			search_down = { kind = "search", pattern = "^/", icon = " 󰥗", lang = "regex" },
			search_up = { kind = "search", pattern = "^%?", icon = " 󰥗", lang = "regex" },
			filter = { pattern = "^:%s*!", icon = "$", lang = "bash" },
			lua = { pattern = { "^:%s*lua%s+", "^:%s*lua%s*=%s*", "^:%s*=%s*" }, icon = "", lang = "lua" },
			help = { pattern = "^:%s*he?l?p?%s+", icon = "󰋖" },
			input = { view = "cmdline_input", icon = "󰥻 " },
		},
	},
	views = {
		cmdline_popup = {
			border = {
				style = "rounded",
				padding = { 0, 1 },
			},
			filter_options = {},
			win_options = {
				winhighlight = { Normal = "Normal", FloatBorder = "DiagnosticInfo" },
			},
		},
	},
	notify = { enabled = true },
})

-- treesitter
local treesitter = require("nvim-treesitter")

treesitter.install({
	"json",
	"javascript",
	"typescript",
	"tsx",
	"go",
	"yaml",
	"html",
	"css",
	"python",
	"http",
	"prisma",
	"svelte",
	"graphql",
	"bash",
	"vim",
	"dockerfile",
	"gitignore",
	"query",
	"vimdoc",
	"c",
	"cpp",
	"java",
	"rust",
	"ron",
	"lua",
	"markdown",
	"markdown_inline",
	"toml",
})

-- safe treesitter start + indentation
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		local buf = args.buf
		local ft = vim.bo[buf].filetype

		pcall(vim.treesitter.start, buf)

		-- yaml and markdown keep their own indentation
		if ft ~= "yaml" and ft ~= "markdown" then
			vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			vim.bo[buf].smartindent = false
			vim.bo[buf].cindent = false
		end
	end,
})

-- nvim-highlight-colors
require("nvim-highlight-colors").setup({
	enable_ansi = true,
	enable_xterm256 = true,
	enable_xtermTrueColor = true,
	custom_colors = {
		{ label = "%-%-theme%-primary%-color", color = "#0f1219" },
		{ label = "%-%-theme%-secondary%-color", color = "#5a5d64" },
	},
})

-- lualine (LazyVim-style)
local lualine_icons = require("config.icons")

-- Apply an arbitrary highlight group to a lualine component (from LazyVim)
local function lualine_format(component, text, hl_group)
	text = text:gsub("%%", "%%%%")
	if not hl_group or hl_group == "" then
		return text
	end
	component.hl_cache = component.hl_cache or {}
	local lualine_hl_group = component.hl_cache[hl_group]
	if not lualine_hl_group then
		local utils = require("lualine.utils.utils")
		local gui = vim.tbl_filter(function(x)
			return x
		end, {
			utils.extract_highlight_colors(hl_group, "bold") and "bold",
			utils.extract_highlight_colors(hl_group, "italic") and "italic",
		})
		lualine_hl_group = component:create_hl({
			fg = utils.extract_highlight_colors(hl_group, "fg"),
			gui = #gui > 0 and table.concat(gui, ",") or nil,
		}, "LV_" .. hl_group)
		component.hl_cache[hl_group] = lualine_hl_group
	end
	return component:format_hl(lualine_hl_group) .. text .. component:get_default_hl()
end

-- Path relative to cwd/root, with a bold filename (from LazyVim)
local function pretty_path(opts)
	opts = vim.tbl_extend("force", {
		relative = "cwd",
		modified_hl = "MatchParen",
		directory_hl = "",
		filename_hl = "Bold",
		modified_sign = "",
		readonly_icon = " 󰌾 ",
		length = 3,
	}, opts or {})

	return function(self)
		local path = vim.fn.expand("%:p")
		if path == "" then
			return ""
		end

		path = vim.fs.normalize(path)
		local cwd = vim.fs.normalize(vim.fn.getcwd())
		local root = vim.fs.root(0, { ".git", "lua", "package.json", "go.mod", "Cargo.toml", "pyproject.toml" })
		root = root and vim.fs.normalize(root) or cwd

		if opts.relative == "cwd" and path:find(cwd, 1, true) == 1 then
			path = path:sub(#cwd + 2)
		elseif path:find(root, 1, true) == 1 then
			path = path:sub(#root + 2)
		end

		local sep = package.config:sub(1, 1)
		local parts = vim.split(path, "[\\/]")

		if opts.length == 0 then
			-- keep all parts
		elseif #parts > opts.length then
			parts = { parts[1], "…", unpack(parts, #parts - opts.length + 2, #parts) }
		end

		if opts.modified_hl and vim.bo.modified then
			parts[#parts] = parts[#parts] .. opts.modified_sign
			parts[#parts] = lualine_format(self, parts[#parts], opts.modified_hl)
		else
			parts[#parts] = lualine_format(self, parts[#parts], opts.filename_hl)
		end

		local dir = ""
		if #parts > 1 then
			dir = table.concat({ unpack(parts, 1, #parts - 1) }, sep)
			dir = lualine_format(self, dir .. sep, opts.directory_hl)
		end

		local readonly = ""
		if vim.bo.readonly then
			readonly = lualine_format(self, opts.readonly_icon, opts.modified_hl)
		end

		return dir .. parts[#parts] .. readonly
	end
end

-- Project root directory name (from LazyVim)
local function root_dir()
	local function get()
		local root = vim.fs.root(0, {
			".git",
			"lua",
			"package.json",
			"go.mod",
			"Cargo.toml",
			"pyproject.toml",
			"Makefile",
		})
		if not root then
			return nil
		end
		if vim.fs.normalize(root) == vim.fs.normalize(vim.fn.getcwd()) then
			return nil
		end
		return vim.fs.basename(root)
	end

	return {
		function()
			return "󱉭 " .. (get() or "")
		end,
		cond = function()
			return get() ~= nil
		end,
	}
end

require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = vim.o.laststatus == 3,
		disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			root_dir(),
			{
				"diagnostics",
				symbols = {
					error = lualine_icons.Diagnostics.Error,
					warn = lualine_icons.Diagnostics.Warn,
					info = lualine_icons.Diagnostics.Info,
					hint = lualine_icons.Diagnostics.Hint,
				},
			},
			{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
			{ pretty_path() },
		},
		lualine_x = {
			{
				function()
					return require("noice").api.status.command.get()
				end,
				cond = function()
					return package.loaded["noice"] and require("noice").api.status.command.has()
				end,
				color = function()
					return { fg = require("lualine.utils.utils").extract_highlight_colors("Statement", "fg") }
				end,
			},
			{
				function()
					return require("noice").api.status.mode.get()
				end,
				cond = function()
					return package.loaded["noice"] and require("noice").api.status.mode.has()
				end,
				color = function()
					return { fg = require("lualine.utils.utils").extract_highlight_colors("Constant", "fg") }
				end,
			},
			{
				"diff",
				symbols = {
					added = lualine_icons.Git.Added,
					modified = lualine_icons.Git.Modified,
					removed = lualine_icons.Git.Removed,
				},
				source = function()
					local gitsigns = vim.b.gitsigns_status_dict
					if gitsigns then
						return {
							added = gitsigns.added,
							modified = gitsigns.changed,
							removed = gitsigns.removed,
						}
					end
				end,
			},
		},
		lualine_y = {
			{ "progress", separator = " ", padding = { left = 1, right = 0 } },
			{ "location", padding = { left = 0, right = 1 } },
		},
		lualine_z = {
			function()
				return " " .. os.date("%R")
			end,
		},
	},
	extensions = { "oil", "lazy", "fzf", "quickfix", "man", "mason" },
})

-- todo-comments
require("todo-comments").setup({})

-- trouble
require("trouble").setup({})

-- gitsigns
local gitsigns = require("gitsigns")

gitsigns.setup({
	signs = {
		delete = { text = "_" },
		topdelete = { text = "‾" },
	},
	signs_staged = {
		delete = { text = "_" },
		topdelete = { text = "‾" },
		untracked = { text = "┆" },
	},
})

vim.keymap.set("n", "]h", gitsigns.next_hunk, { desc = "Next git hunk" })
vim.keymap.set("n", "[h", gitsigns.prev_hunk, { desc = "Previous git hunk" })
vim.keymap.set("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Stage hunk" })
vim.keymap.set("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Reset hunk" })
vim.keymap.set("v", "<leader>hs", function()
	gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
end, { desc = "Stage selected lines" })
vim.keymap.set("v", "<leader>hr", function()
	gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
end, { desc = "Reset selected lines" })
vim.keymap.set("n", "<leader>hp", gitsigns.preview_hunk, { desc = "Preview hunk" })
vim.keymap.set("n", "<leader>hb", gitsigns.blame_line, { desc = "Blame line" })
vim.keymap.set("n", "<leader>hd", gitsigns.diffthis, { desc = "Diff this" })
