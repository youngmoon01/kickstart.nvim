-- Launchers that point nvim at another config or data directory (by
-- setting XDG_*_HOME for it) can pass the values from before as
-- NVIM_ORIG_XDG_<NAME>_HOME, an empty value for "was not set". The
-- variables are put back, so the programs nvim starts (:terminal, :!git,
-- language servers) see their own; stdpath() reads them on every call, so
-- the directories nvim was started with are kept for it first.
do
  local restore = {}
  for _, name in ipairs { 'CONFIG', 'DATA', 'STATE', 'CACHE' } do
    local value = vim.uv.os_getenv('NVIM_ORIG_XDG_' .. name .. '_HOME')
    if value ~= nil then
      restore[name] = value
    end
  end
  if next(restore) then
    local kept = {}
    for _, kind in ipairs { 'config', 'data', 'state', 'cache', 'log' } do
      kept[kind] = vim.fn.stdpath(kind)
    end
    local stdpath = vim.fn.stdpath
    vim.fn.stdpath = function(what)
      return kept[what] or stdpath(what)
    end
    for name, value in pairs(restore) do
      if value == '' then
        vim.uv.os_unsetenv('XDG_' .. name .. '_HOME')
      else
        vim.uv.os_setenv('XDG_' .. name .. '_HOME', value)
      end
      vim.uv.os_unsetenv('NVIM_ORIG_XDG_' .. name .. '_HOME')
    end
  end
end

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = false

-- [[ Setting options ]]
-- See `:help vim.opt`

vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.wrapscan = false

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
  -- Use OSC 52 when no display server is available (SSH, Zellij, etc.)
  -- Paste via OSC 52 query is blocked by Zellij, so we cache on copy
  -- and return the cache on paste. For external clipboard, use Ctrl+Shift+V.
  if not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
    local osc52 = require 'vim.ui.clipboard.osc52'
    local cached = { '' }
    vim.g.clipboard = {
      name = 'OSC 52',
      copy = {
        ['+'] = function(lines)
          cached = lines
          osc52.copy '+'(lines)
        end,
        ['*'] = function(lines)
          cached = lines
          osc52.copy '*'(lines)
        end,
      },
      paste = {
        ['+'] = function()
          return cached
        end,
        ['*'] = function()
          return cached
        end,
      },
    }
  end
end)

-- Enable break indent
vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time
vim.opt.timeoutlen = 50

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Show which line your cursor is on
vim.opt.cursorline = true

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<C-n>', 'gt', { desc = 'Move focus to the next tab' })
vim.keymap.set('n', '<C-p>', 'gT', { desc = 'Move focus to the previous tab' })

vim.keymap.set('n', '<leader>wv', '<C-w><C-v>', { desc = 'Split window vertically' })
vim.keymap.set('n', '<leader>ws', '<C-w><C-s>', { desc = 'Split window horizontally' })
vim.keymap.set('n', '<leader>wc', ':tabnew<CR>', { desc = 'Create new tab' })
vim.keymap.set('n', '<leader>ww', ':w<CR>', { desc = 'Save buffer' })
vim.keymap.set('n', '<leader>qq', '<C-w><C-q>', { desc = 'Close window' })
vim.keymap.set('n', '<leader>fq', ':q!<CR>', { desc = 'Force quit window' })
vim.keymap.set('n', '<leader>wq', ':wq<CR>', { desc = 'Save and close buffer' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic' })
vim.keymap.set('n', '<leader>k', vim.lsp.buf.hover, { desc = 'Hover Documentation' })
vim.keymap.set('n', '<leader>w=', '<C-w>=', { desc = 'Make windows equal size' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy

-- NOTE: Here is where you install your plugins.
require('lazy').setup({
  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically
  'chaoren/vim-wordmotion',
  {
    'ray-x/lsp_signature.nvim',
    config = function()
      require('lsp_signature').setup { always_trigger = true }
    end,
  },

  require 'custom/gitsigns',
  require 'custom/which-key',
  require 'custom/telescope',
  require 'custom/lsp',
  require 'custom/conform',
  require 'custom/colorscheme',
  require 'custom/mini',
  require 'custom/cmp',
  require 'custom/treesitter',
  require 'custom/lazygit',
  require 'custom/flash',
  require 'custom/snacks',

  -- Highlight todo, notes, etc in comments
  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },

  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  require 'kickstart.plugins.indent_line',
  require 'kickstart.plugins.autopairs',
  require 'kickstart.plugins.neo-tree',
  -- require 'kickstart.plugins.lint',

  -- In normal mode type `<space>sh` then write `lazy.nvim-plugin`
  -- you can continue same window with `<space>sr` which resumes last telescope search
}, {
  -- SANDBOX_MODE: plugins are installed beforehand, not at startup (see
  -- also lua/custom/treesitter.lua and lua/custom/lsp.lua).
  install = { missing = vim.env.SANDBOX_MODE == nil },
  -- Where :Lazy update and friends write the lock file, for a config
  -- directory that is read-only (default: lazy-lock.json next to init.lua).
  lockfile = vim.env.NVIM_LAZY_LOCKFILE or (vim.fn.stdpath 'config' .. '/lazy-lock.json'),
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- Remember cursor position between sessions
vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Open file at the last position it was edited earlier',
  pattern = '*',
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.env.PYENV_VERSION = vim.fn.system('pyenv version'):match '(%S+)%s+%(.-%)'

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
