local o = vim.opt

-- local function disable_default_plugins()
--   g.loaded_gzip = 1
--   g.loaded_tar = 1
--   g.loaded_tarPlugin = 1
--   g.loaded_zip = 1
--   g.loaded_zipPlugin = 1
--   g.loaded_getscript = 1
--   g.loaded_getscriptPlugin = 1
--   g.loaded_vimball = 1
--   g.loaded_vimballPlugin = 1
--   g.loaded_matchit = 1
--   g.loaded_matchparen = 1
--   g.loaded_2html_plugin = 1
--   g.loaded_logiPat = 1
--   g.loaded_rrhelper = 1
--   g.loaded_netrw = 1
--   g.loaded_netrwPlugin = 1
--   g.loaded_netrwSettings = 1
--   g.loaded_netrwFileHandlers = 1
--   -- remove f from shortmess to show log messages
--   vim.opt_global.shortmess:remove("F")
-- end
--
-- g.coq_settings = { auto_start = true }
--
-- local luadev = require("lua-dev").setup({})
-- require("lspconfig").sumneko_lua.setup(luadev)

-- Appearance
o.cursorline = true
o.foldenable = false
o.ruler = false -- Statusline takes care of that
o.showmode = false
o.showmatch = true
o.signcolumn = "yes"
o.wrap = true
o.sidescrolloff = 8

-- Backups
o.backup = false
o.writebackup = false
o.swapfile = false
o.undofile = true

-- Completion
o.completeopt = { "menuone", "noselect" }
o.pumheight = 6
o.pumblend = 10

-- General
o.clipboard = "unnamedplus"
o.hidden = true
o.joinspaces = false
o.mouse = "a"
o.scrolloff = 4
o.splitbelow = true
o.splitright = true
o.timeoutlen = 1000
o.updatetime = 100
o.virtualedit = "block"
o.iskeyword:append("-")
o.smartindent = true

-- Search
o.inccommand = "nosplit" -- Show substitutions incrementally
o.ignorecase = true
o.smartcase = true
o.wildignore = { ".git", "**/node_modules/**" }
o.wildignorecase = true

-- Tabs
o.expandtab = true
o.shiftwidth = 4

-- Shortmess
o.shortmess:append({ A = true, c = true, I = true, W = true })

-- Highlighting
-- Italic comments, reapplied whenever a colorscheme resets highlights
local function italic_comments()
  local hl = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
  hl.italic = true
  vim.api.nvim_set_hl(0, "Comment", hl)
end
italic_comments()
vim.api.nvim_create_autocmd("ColorScheme", { callback = italic_comments })

-- Format options
-- Neovim 0.13 rejects chained `+`/`-` on vim.opt, so use append/remove.
o.formatoptions:append({
  "j", -- Auto-remove comments when combining lines ( <C-J> )
  "n", -- Indent past the formatlistpat, not underneath it.
  "q", -- Allow formatting comments w/ gq
})
o.formatoptions:remove({
  "c", -- In general, I like it when comments respect textwidth
  "r", -- But do continue when pressing enter.
  "o", -- O and o, don't continue comments
  "t", -- Don't auto format my code. I have linters for that.
})
