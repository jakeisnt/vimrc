-- Tree-sitter parsers and queries (nvim-treesitter `main` branch).
-- Highlighting and folding are built into Neovim; this plugin installs
-- parsers and provides queries and (experimental) indentation.
-- Parsers build with the tree-sitter CLI from modules.editors.tree-sitter.

-- Installed up front; anything else is installed the first time a
-- filetype that needs it is opened.
local ensure_installed = {
  "bash",
  "c",
  "clojure",
  "cpp",
  "css",
  "diff",
  "fennel",
  "git_rebase",
  "gitcommit",
  "haskell",
  "html",
  "javascript",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "nix",
  "ocaml",
  "python",
  "query",
  "racket",
  "regex",
  "rust",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
  "zig",
}

local function attach(buf, lang)
  if not pcall(vim.treesitter.start, buf, lang) then
    return
  end
  if vim.treesitter.query.get(lang, "indents") then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false, -- does not support lazy-loading
  build = ":TSUpdate",
  dependencies = { "windwp/nvim-ts-autotag" },
  config = function()
    local ts = require("nvim-treesitter")
    ts.install(ensure_installed)

    local available -- computed on first miss; get_available() is not free
    local function is_available(lang)
      if not available then
        available = {}
        for _, l in ipairs(ts.get_available()) do
          available[l] = true
        end
      end
      return available[lang]
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true }),
      callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang then
          return
        end
        if vim.list_contains(ts.get_installed("parsers"), lang) or not is_available(lang) then
          -- installed, or a parser bundled with Neovim (if any)
          attach(ev.buf, lang)
        else
          ts.install(lang):await(function()
            if vim.api.nvim_buf_is_valid(ev.buf) then
              attach(ev.buf, lang)
            end
          end)
        end
      end,
    })

    require("nvim-ts-autotag").setup({
      opts = {
        enable_close = true, -- Auto close tags
        enable_rename = true, -- Auto rename pairs of tags
        enable_close_on_slash = false, -- Auto close on trailing </
      },
      -- Per-filetype overrides take priority over opts
      per_filetype = {
        ["html"] = {
          enable_close = false,
        },
      },
    })
  end,
}
