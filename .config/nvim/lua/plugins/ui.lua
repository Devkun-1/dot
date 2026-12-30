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

-- noice (minimal: keep LSP progress only, leave cmdline/messages/popupmenu to Neovim)
require("noice").setup({
	cmdline = { enabled = false },
	messages = { enabled = false },
	popupmenu = { enabled = false },
	notify = { enabled = false },
	lsp = {
		progress = { enabled = true },
		hover = { enabled = false },
		signature = { enabled = false },
		message = { enabled = false },
	},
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
local icons = require("config.icons")

local root_markers = {
	".git",
	"package.json",
	"go.mod",
	"Cargo.toml",
	"pyproject.toml",
	"Makefile",
}

local function has_file()
	return vim.fn.expand("%:t") ~= ""
end

local function normalize(path)
	if path == "" then
		return ""
	end
	local ret = vim.fs.normalize(path)
	if ret:sub(-1) == "/" and #ret > 1 then
		ret = ret:sub(1, -2)
	end
	return ret
end

local function format_component(component, text, hl_group)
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

local function pretty_path(opts)
	opts = vim.tbl_extend("force", {
		modified_hl = "MatchParen",
		directory_hl = "",
		filename_hl = "Bold",
		modified_sign = " ●",
		readonly_icon = " ",
		length = 3,
	}, opts or {})

	return function(self)
		local path = vim.fn.expand("%:p")
		if path == "" then
			return ""
		end

		local norm_path = vim.fs.normalize(path)
		local root = vim.fs.root(0, root_markers)
		local cwd = normalize(vim.fn.getcwd())
		root = root and normalize(root) or nil

		if root and norm_path:find(root, 1, true) == 1 then
			path = path:sub(#root + 2)
		elseif norm_path:find(cwd, 1, true) == 1 then
			path = path:sub(#cwd + 2)
		end

		local sep = package.config:sub(1, 1)
		local parts = vim.split(path, "[\\/]")

		if opts.length ~= 0 and #parts > opts.length then
			parts = { parts[1], "…", unpack(parts, #parts - opts.length + 2, #parts) }
		end

		if opts.modified_hl and vim.bo.modified then
			parts[#parts] = parts[#parts] .. opts.modified_sign
			parts[#parts] = format_component(self, parts[#parts], opts.modified_hl)
		else
			parts[#parts] = format_component(self, parts[#parts], opts.filename_hl)
		end

		local dir = ""
		if #parts > 1 then
			dir = table.concat({ unpack(parts, 1, #parts - 1) }, sep)
			dir = format_component(self, dir .. sep, opts.directory_hl)
		end

		local readonly = ""
		if vim.bo.readonly then
			readonly = format_component(self, opts.readonly_icon, opts.modified_hl)
		end

		return dir .. parts[#parts] .. readonly
	end
end

local function root_dir()
	return {
		function()
			local root = vim.fs.root(0, root_markers)
			local folder
			if root then
				folder = vim.fs.basename(root)
			else
				local file = vim.fn.expand("%:p")
				if file == "" then
					return ""
				end
				folder = vim.fs.basename(vim.fn.fnamemodify(file, ":h"))
			end
			if not folder or folder == "" then
				return ""
			end
			return icons.Folder .. folder
		end,
		color = "Special",
		cond = has_file,
	}
end

require("lualine").setup({
	options = {
		theme = "auto", -- follow the active colorscheme
		icons_enabled = true,
		globalstatus = vim.o.laststatus == 3,
		disabled_filetypes = {
			statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" },
		},
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
	},
	sections = {
		lualine_a = {
			{ "mode", cond = has_file },
		},
		lualine_b = {
			{ "branch", icon = "", cond = has_file },
		},
		lualine_c = {
			root_dir(),
			{
				"diagnostics",
				symbols = {
					error = icons.Diagnostics.Error,
					warn = icons.Diagnostics.Warn,
					info = icons.Diagnostics.Info,
					hint = icons.Diagnostics.Hint,
				},
				cond = has_file,
			},
			{
				"filetype",
				icon_only = true,
				separator = "",
				padding = { left = 1, right = 0 },
				cond = has_file,
			},
			{ pretty_path(), cond = has_file },
		},
		lualine_x = {
			{
				"diff",
				symbols = {
					added = icons.Git.Added,
					modified = icons.Git.Modified,
					removed = icons.Git.Removed,
				},
				-- use gitsigns data instead of running git diff in the background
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
				cond = has_file,
			},
		},
		lualine_y = {
			{ "progress", separator = " ", padding = { left = 1, right = 0 }, cond = has_file },
			{ "location", padding = { left = 0, right = 1 }, cond = has_file },
		},
		lualine_z = {
			{
				function()
					return " " .. os.date("%R")
				end,
				cond = has_file,
			},
		},
	},
	inactive_sections = {
		lualine_a = {},
		lualine_b = {},
		lualine_c = {},
		lualine_x = {},
		lualine_y = {},
		lualine_z = {},
	},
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
