-------------------  Prerequisite -------------------  
-- Install ripgrep --
-- Install nerd font or change vim.g.have_nerd_font = false --

-- New experimental messaging ui
require('vim._core.ui2').enable({})
-- nvim v0.12 undo tree
vim.cmd("packadd nvim.undotree")

------------------- Basic vim setup like line number, keymaps -------------------
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.opt.breakindent = true
-- option to persist undo (enables to do undo after re-opening vim). Disabling this as I
-- don't want to persist undo for each file. Its possible to configure which files to persist undo for. (see vim undo help section on how to).
-- vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.cursorline = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.wrap = true

--- up,down equivalent in command mode. See tip 34 Practical Vim for more info.
vim.keymap.set('c', '<C-p>', '<Up>', { noremap = true })
vim.keymap.set('c', '<C-n>', '<Down>', { noremap = true })

--- Map Ctrl + W + h/l to switch tabs ----
  vim.api.nvim_set_keymap('n', '<C-W>h', ':tabprevious<CR>', { noremap = true, silent = true })
  vim.api.nvim_set_keymap('n', '<C-W>l', ':tabnext<CR>', { noremap = true, silent = true })
	-- Ctrl + W + q to close tab
	vim.api.nvim_set_keymap('n', '<C-W>q', ':tabclose<CR>', { noremap = true, silent = true })

------------------- Terminal within vim -------------------
-- Exit terminal mode with <Esc>
vim.api.nvim_set_keymap('t', '<Esc>', [[<C-\><C-n>]], { noremap = true, silent = true })
vim.api.nvim_set_keymap('t', '<C-w>', [[<C-\><C-n>]], { noremap = true, silent = true })

------------------- Useful vim stuff like line yanking visual, tabs display -------------------

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true
vim.opt.scrolloff = 10 -- Minimal number of screen lines to keep above and below the cursor.
vim.opt.timeoutlen = 600 -- Decrease mapped sequence wait time.
vim.opt.list = true -- Sets how neovim will display certain whitespace characters in the editor.
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' } -- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

vim.keymap.set("n", "<leader>u", require("undotree").open)

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Toggle comment on current line in normal mode
vim.keymap.set("n", "<C-_>", "gcc", { remap = true, desc = "Toggle comment line" })

-- Toggle comment on selection in visual mode
vim.keymap.set("v", "<C-_>", "gc", { remap = true, desc = "Toggle comment selection" })

----------------------------- LSP ----------------------------
vim.lsp.log.set_level("off")

-- 1. Configure the built-in completion menu
vim.opt.completeopt = "fuzzy,menu,menuone,noselect,popup"
vim.o.autocomplete = true
vim.o.complete = ".,o" -- use buffer and omnifunc
vim.o.pumheight = 10

-- 2. Automatically attach completion when an LSP server connects
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_completion", { clear = true }),
  callback = function(args)
    local client_id = args.data.client_id
    if not client_id then
      return
    end

    local client = vim.lsp.get_client_by_id(client_id)
    if client and client.server_capabilities.completionProvider then

      -- Enable native LSP completion for this client + buffer
      vim.lsp.completion.enable(true, client_id, args.buf, {
        autotrigger = true,   -- auto-show menu as you type 
      })
    end
  end,
})

-- 3. Map <Tab> to accept the completion (matching your old cmp config)
vim.keymap.set({ 'i', 's' }, '<Tab>', function()
  -- Check 1: Is the popup menu visible?
  if vim.fn.pumvisible() == 1 then
    local info = vim.fn.complete_info({ 'selected' })
    if info.selected == -1 then
      return '<C-n><C-y>' 
    end
    return '<C-y>' 
  end
  
  -- Check 2: Are we inside a snippet that can jump forward?
  if vim.snippet.active({ direction = 1 }) then
    -- <cmd> allows us to execute Lua seamlessly inside an expr mapping
    return '<cmd>lua vim.snippet.jump(1)<cr>'
  end
  
  -- Check 3: Normal Tab
  return '<Tab>'
end, { expr = true, replace_keycodes = true, desc = "Smart Tab" })

-- Map <C-s> to trigger signature help, sweeping the completion menu out of the way
vim.keymap.set('i', '<C-s>', function()
  -- Check if the autocomplete popup menu is visible
  if vim.fn.pumvisible() == 1 then
    -- <C-e> is the native vim command to cancel and close the completion menu
    -- Then we use <cmd> to trigger the signature help without leaving insert mode
    return '<C-e><cmd>lua vim.lsp.buf.signature_help({ border = "rounded", focusable = false })<CR>'
  end
  
  -- If the menu is already closed, just trigger the signature help
  return '<cmd>lua vim.lsp.buf.signature_help({ border = "rounded", focusable = false })<CR>'
end, { expr = true, replace_keycodes = true, desc = "Signature Help" })
-- 4. Set diagnostic icons
local diagnostic_icons = {
	[vim.diagnostic.severity.ERROR] = '', -- Error
	[vim.diagnostic.severity.WARN]  = '', -- Warning
	[vim.diagnostic.severity.INFO]  = '', -- Info
	[vim.diagnostic.severity.HINT]  = '󰠠', -- Hint
}


vim.diagnostic.config({
  signs = {
    text = diagnostic_icons,
  },
  -- Optional: You can also control virtual text (the text at the end of the line) here
  virtual_text = {
	prefix = function(diagnostic)
      return diagnostic_icons[diagnostic.severity]
    end,
	}
})

-- 5. Configure lsp clang server
vim.lsp.config('clangd', {
  cmd = { 
    'clangd', 
    '--enable-config',
    '--background-index',
    '--clang-tidy',
    '--header-insertion=iwyu',
  },
  
  -- The standard C/C++ filetypes clangd supports
  filetypes = { 'c', 'cpp'},
})

-- 6. Enable config
vim.lsp.enable('clangd')

------------------- Plugin Manager setup -------------------

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end ---@diagnostic disable-next-line: undefined-field

vim.opt.rtp:prepend(lazypath)

-- Setup lazy.nvim
require("lazy").setup("c21.plugins", {
  spec = {
    -- add your plugins here
},
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { colorscheme = { "habamax" } },
  -- automatically check for plugin updates
  checker = { enabled = false },
})

------------------- Custom setup -------------------
require("c21.clangformat")
-- require("c21.quickview")

-- vim.o.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"
-- vim.cmd("colorscheme  tokyonight-night")
vim.cmd("colorscheme  kanagawa-wave")
-- vim.cmd("colorscheme  zellner")
