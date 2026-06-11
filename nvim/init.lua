-- Neovim Config

-- Keep netrw enabled so Vim explorer commands like :Ex, :Sex, :Vex, and :Tex
-- use their stock behavior.

-- Leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Tabs and indentation
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- Appearance
vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.laststatus = 2
vim.opt.title = true
vim.opt.list = true
vim.opt.listchars = {}

-- Behavior
vim.opt.hidden = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true
vim.opt.swapfile = false
vim.opt.scrolloff = 30
vim.opt.visualbell = true
vim.opt.autoread = true
vim.opt.virtualedit = "block"
vim.opt.backspace = "indent,eol,start"
vim.opt.history = 1000
vim.opt.undoreload = 1000
vim.opt.completeopt:remove("preview")
vim.opt.nrformats:remove("octal")
vim.opt.fileformats = "unix,dos,mac"

-- macOS clipboard shortcuts
vim.keymap.set("n", "<D-c>", '"+yy', { desc = "Copy line to system clipboard" })
vim.keymap.set("v", "<D-c>", '"+y', { desc = "Copy selection to system clipboard" })
vim.keymap.set({ "n", "v" }, "<D-v>", '"+p', { desc = "Paste from system clipboard" })
vim.keymap.set("i", "<D-v>", "<C-r>+", { desc = "Paste from system clipboard" })
vim.keymap.set("c", "<D-v>", "<C-r>+", { desc = "Paste from system clipboard" })

-- Encoding
vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"

-- Directories
vim.opt.directory = vim.fn.expand("$HOME/.vim/swapfiles//")
vim.opt.undodir = vim.fn.expand("$HOME/.vim/undo//")
vim.opt.backupdir = vim.fn.expand("$HOME/.vim/backup//")

-- Window navigation (Ctrl+hjkl)
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Clear search highlight
vim.keymap.set("n", "<Esc>", ":nohl<CR>", { silent = true })

-- Better indenting in visual mode
vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")

-- Move lines up/down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { silent = true })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { silent = true })

-- Keep cursor centered when scrolling
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- Reload files when they change outside Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  callback = function() vim.cmd("checktime") end,
})
-- Poll for changes on sshfs/remote mounts (every 2 seconds)
vim.fn.timer_start(2000, function() vim.cmd("checktime") end, { ["repeat"] = -1 })

-- File finder
vim.keymap.set("n", "<leader>e", "<cmd>Files<cr>", { desc = "Find files" })
vim.keymap.set("n", "<leader>o", "<cmd>Buffers<cr>", { desc = "Open buffers" })

-- Git status (fugitive)
vim.keymap.set("n", "<leader>g", vim.cmd.Git, { desc = "Git status" })

-- In Fugitive status buffers, open files in a vertical diff
vim.api.nvim_create_autocmd("FileType", {
  pattern = "fugitive",
  callback = function()
    local opts = { buffer = true, silent = true, remap = true }
    vim.keymap.set("n", "<CR>", "dv", opts)
    vim.keymap.set("n", "<2-LeftMouse>", "dv", opts)
  end,
})

-- Toggle undotree
vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle, { desc = "Toggle undotree" })


-- Splits
vim.keymap.set("n", "<leader>v", "<cmd>vsplit<cr>", { desc = "Vertical split" })
vim.keymap.set("n", "<leader>s", "<cmd>split<cr>", { desc = "Horizontal split" })

-- Jump to definition + search/replace
vim.keymap.set("n", "gv", "gd[{V%::s/<C-R>///gc<left><left><left>")
vim.keymap.set("n", "gV", "gD:%s/<C-R>///gc<left><left><left>")

-- Write with sudo
vim.keymap.set("c", "w!!", "w !sudo tee % >/dev/null")

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")
