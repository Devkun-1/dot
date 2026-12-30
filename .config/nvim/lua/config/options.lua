vim.g.mapleader = " "
vim.g.maplocalleader = "//"

vim.o.number = true
vim.o.relativenumber = false
vim.o.wrap = false
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.signcolumn = "yes"
vim.o.cursorline = false

vim.o.pumheight = 10
vim.o.pumwidth = 10

-- use the system clipboard when a provider is available
if vim.fn.executable("wl-copy") == 1 or vim.fn.executable("xclip") == 1 or vim.fn.executable("xsel") == 1 then
	vim.o.clipboard = "unnamedplus"
end

vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.updatetime = 250
vim.o.mouse = "a"
vim.o.confirm = true
vim.o.winborder = "rounded"

vim.o.guicursor = ""

-- blank start screen (no intro message)
vim.opt.shortmess:append("I")
