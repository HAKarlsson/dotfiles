-- ====================================================================
-- GENERAL & UI SETTINGS
-- ====================================================================
-- Neovim defaults cover: syntax, filetype plugin indent,
-- termguicolors (auto-detected), incsearch, hlsearch, smarttab.
vim.g.mapleader = ' '

vim.cmd.colorscheme('wildcharm')

vim.opt.background = 'light'
vim.opt.number = true
vim.opt.mouse = 'a'  -- Neovim's default is 'nvi'
vim.opt.signcolumn = 'auto'
vim.opt.shortmess:append('I')
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.scrolloff = 5


-- ====================================================================
-- PLUGINS (vim.pack, built into Neovim 0.12+)
-- ====================================================================
-- Plugins are cloned on first start into stdpath('data')/site/pack/core/opt.
-- Exact commits are recorded in nvim-pack-lock.json next to this file.
-- Update with :lua vim.pack.update()
vim.pack.add({
    'https://github.com/ibhagwan/fzf-lua',             -- replaces fzf + fzf.vim
    'https://github.com/nvim-tree/nvim-tree.lua',      -- replaces NERDTree
    'https://github.com/lewis6991/gitsigns.nvim',      -- replaces vim-gitgutter
})


-- ====================================================================
-- INDENTATION & FORMATTING
-- ====================================================================
-- Indentation comes from each filetype's indent rules (no smartindent).
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.shiftround = true
vim.opt.linebreak = true
vim.opt.breakindent = true


-- ====================================================================
-- SEARCH CONFIGURATION
-- ====================================================================
vim.opt.ignorecase = true
vim.opt.smartcase = true


-- ====================================================================
-- FILE MANAGEMENT & PERSISTENCE
-- ====================================================================
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.writebackup = false
-- Undo files go to Neovim's default undodir (~/.local/state/nvim/undo),
-- which Neovim creates automatically.
vim.opt.undofile = true


-- ====================================================================
-- PLUGIN CONFIGS
-- ====================================================================
local map = vim.keymap.set

-- nvim-tree asks for netrw to be disabled; set before setup().
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
require('nvim-tree').setup({
    renderer = { icons = { show = { file = false, folder = false, folder_arrow = false, git = false } } },
})

local fzf = require('fzf-lua')
fzf.setup({})
fzf.register_ui_select()  -- use fzf for vim.ui.select (e.g. code actions)

require('gitsigns').setup({
    on_attach = function(buf)
        local gs = require('gitsigns')
        local o = { buffer = buf }
        map('n', ']h', function() gs.nav_hunk('next') end, o)
        map('n', '[h', function() gs.nav_hunk('prev') end, o)
        map('n', '<Leader>hp', gs.preview_hunk, o)
        map('n', '<Leader>hs', gs.stage_hunk, o)
        map('n', '<Leader>hr', gs.reset_hunk, o)
    end,
})


-- ====================================================================
-- LSP (built in; server configs live in lsp/<name>.lua)
-- ====================================================================
-- Neovim maps K (hover), grn (rename), gra (code action),
-- grr (references), gri (implementation) and gO (symbols) by default.
for _, server in ipairs({ 'texlab', 'ocamllsp' }) do
    if vim.fn.executable(server) == 1 then
        vim.lsp.enable(server)
    end
end

vim.opt.completeopt = { 'menuone', 'noselect', 'popup' }


-- ====================================================================
-- KEYBINDINGS
-- ====================================================================

-- Window Navigation
map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')

-- Clear search highlighting
map('n', '<Esc>', '<Cmd>nohlsearch<CR>', { silent = true })

-- FZF Navigation
map('n', '<Leader>f', '<Cmd>FzfLua files<CR>')
map('n', '<Leader>b', '<Cmd>FzfLua buffers<CR>')
map('n', '<Leader>g', '<Cmd>FzfLua live_grep<CR>')
map('n', '<Leader>?', '<Cmd>FzfLua helptags<CR>')

-- File tree
map('', '<Leader><Leader>', '<Cmd>NvimTreeToggle<CR>')

-- System Clipboard Integration
map('x', '<Leader>y', '"+y')
map('n', '<Leader>y', '"+yy')
map('n', '<Leader>p', '"+p')
map('v', '<Leader>p', '"+p')


-- ====================================================================
-- AUTOCOMMANDS
-- ====================================================================
local group = vim.api.nvim_create_augroup('VimCustomConfig', { clear = true })

-- Restore cursor position when opening files
vim.api.nvim_create_autocmd('BufReadPost', {
    group = group,
    callback = function(args)
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        local lines = vim.api.nvim_buf_line_count(args.buf)
        if mark[1] > 1 and mark[1] <= lines then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Clean up trailing whitespace on save, keeping the view in place.
-- Markdown is skipped: two trailing spaces there mean a line break.
vim.api.nvim_create_autocmd('BufWritePre', {
    group = group,
    callback = function()
        if vim.bo.filetype == 'markdown' then return end
        local view = vim.fn.winsaveview()
        vim.cmd([[silent keepjumps keeppatterns %s/\s\+$//e]])
        vim.fn.winrestview(view)
    end,
})

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd('TextYankPost', {
    group = group,
    callback = function() vim.hl.on_yank() end,
})

-- LSP completion as you type
vim.api.nvim_create_autocmd('LspAttach', {
    group = group,
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client:supports_method('textDocument/completion') then
            vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
        end
    end,
})
