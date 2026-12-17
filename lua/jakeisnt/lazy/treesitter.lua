-- Tree-sitter parsers and queries (nvim-treesitter `main` branch).
-- Highlighting and folding are built into Neovim; this plugin provides
-- parsers, queries and (experimental) indentation.
--
-- On NixOS, modules/editors/vim.nix links nvim-treesitter with every
-- grammar prebuilt (from nixpkgs-unstable, so queries and parsers match)
-- to stdpath("data")/nix/nvim-treesitter, and nothing is compiled here.
-- Elsewhere this falls back to the git checkout, which compiles a core
-- set of parsers up front and the rest the first time they are needed.

local nix_dir = vim.fn.stdpath("data") .. "/nix/nvim-treesitter"
local from_nix = vim.uv.fs_stat(nix_dir) ~= nil

-- Compiled up front when not using the Nix build.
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

local spec = from_nix and { dir = nix_dir, name = "nvim-treesitter" }
  or { "nvim-treesitter/nvim-treesitter", branch = "main", build = ":TSUpdate" }

return vim.tbl_extend("force", spec, {
  lazy = false, -- does not support lazy-loading
  dependencies = { "windwp/nvim-ts-autotag" },
  config = function()
    local ts = require("nvim-treesitter")
    -- main compiles parsers with the tree-sitter CLI
    local has_cli = vim.fn.executable("tree-sitter") == 1
    if not from_nix then
      if has_cli then
        ts.install(ensure_installed)
      else
        vim.notify(
          "nvim-treesitter: install tree-sitter-cli to compile parsers",
          vim.log.levels.WARN
        )
      end
    end

    local available -- computed on first miss; get_available() is not free
    local function can_install(lang)
      if not has_cli then
        return false
      end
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
        -- finds parsers anywhere on runtimepath: Nix, compiled, or bundled
        local ok, found = pcall(vim.treesitter.language.add, lang)
        if ok and found then
          attach(ev.buf, lang)
        elseif can_install(lang) then
          ts.install(lang):await(function()
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(ev.buf) then
                attach(ev.buf, lang)
              end
            end)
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
})
