-- Keymaps for the VS Code Neovim extension
-- Mirrors lua/config/keymaps.lua using native VS Code commands.

-- leaders must match the normal Neovim config
vim.g.mapleader = " "
vim.g.maplocalleader = "//"

local function notify(command)
	return function()
		vim.fn.VSCodeNotify(command)
	end
end

local function map(mode, lhs, command, desc)
	vim.keymap.set(mode, lhs, notify(command), { desc = desc, silent = true })
end

-- file explorer
map("n", "<leader>e", "workbench.view.explorer", "Open file explorer")

-- git
map("n", "<leader>lg", "workbench.view.scm", "Open source control")

-- which-key equivalent
map("n", "<leader>?", "workbench.action.openGlobalKeybindings", "Show keyboard shortcuts")

-- find
map("n", "<leader>ff", "workbench.action.quickOpen", "Find files")
map("n", "<leader>fg", "workbench.action.findInFiles", "Live grep")
map("n", "<leader>fb", "workbench.action.showAllEditors", "Find buffers")
map("n", "<leader>fh", "workbench.action.showCommands", "Command palette")
map("n", "<leader>fd", "workbench.actions.view.problems", "Find diagnostics")
map("n", "<leader>fD", "workbench.actions.view.problems", "Find buffer diagnostics")
map("n", "<leader>fc", "workbench.action.selectTheme", "Find colorscheme")
map("n", "<leader>ft", "workbench.action.findInFiles", "Find todo comments")

-- splits
map("n", "sv", "workbench.action.splitEditor", "Split vertically")
map("n", "ss", "workbench.action.splitEditorOrthogonal", "Split horizontally")

-- buffers
map("n", "<S-h>", "workbench.action.previousEditor", "Previous buffer")
map("n", "<S-l>", "workbench.action.nextEditor", "Next buffer")

-- window navigation
map("n", "<C-h>", "workbench.action.focusLeftGroup", "Go to left window")
map("n", "<C-j>", "workbench.action.focusBelowGroup", "Go to lower window")
map("n", "<C-k>", "workbench.action.focusAboveGroup", "Go to upper window")
map("n", "<C-l>", "workbench.action.focusRightGroup", "Go to right window")

-- window resize
map("n", "<C-Up>", "workbench.action.increaseViewHeight", "Increase window height")
map("n", "<C-Down>", "workbench.action.decreaseViewHeight", "Decrease window height")
map("n", "<C-Left>", "workbench.action.decreaseViewWidth", "Decrease window width")
map("n", "<C-Right>", "workbench.action.increaseViewWidth", "Increase window width")

-- todo comments (closest native equivalent: problem navigation)
map("n", "]t", "editor.action.marker.next", "Next problem")
map("n", "[t", "editor.action.marker.prev", "Previous problem")

-- format
map("n", "<leader>cf", "editor.action.formatDocument", "Format buffer")
map("v", "<leader>cf", "editor.action.formatSelection", "Format selection")

-- diagnostics
map("n", "<leader>cd", "editor.action.showHover", "Line diagnostics")

-- trouble
map("n", "<leader>xx", "workbench.actions.view.problems", "Toggle diagnostics")
map("n", "<leader>xs", "workbench.action.gotoSymbol", "Toggle symbols")

-- buffers
map("n", "<leader>bd", "workbench.action.closeActiveEditor", "Delete buffer")
map("n", "<leader>bo", "workbench.action.closeOtherEditors", "Close other buffers")

-- terminal
map("n", "<leader>tt", "workbench.action.terminal.toggleTerminal", "Toggle terminal")
