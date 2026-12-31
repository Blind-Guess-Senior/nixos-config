  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key
  -- See `:help mapleader`
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  vim.g.have_nerd_font = true

  vim.o.relativenumber = true
  vim.o.mouse = 'a'

  -- Sync clipboard between OS and Neovim
  --  Schedule the setting after 'UiEnter' because it can increase startup-time.
  --  See `:help clipboard`
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

  -- Enable break indent
  vim.o.breakindent = true

  -- Enable undo/redo even after closing and reopening file
  vim.o.undofile = true

  -- Case-insensitive searching in defualt, unless \C
  vim.o.ignorecase = true
  -- or one or more captical letters in the search term
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Increase update speed
  vim.o.updatetime = 250
  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Show unvisiable chars
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  vim.o.inccommand = 'split'

  vim.o.cursorline = true

  vim.o.scrolloff = 10

  vim.o.tabstop = 4
  vim.o.shiftwidth = 4
  vim.o.softtabstop = 4
































  
