return {
  "akinsho/toggleterm.nvim",
  version = "*",
  config = function()
    require("toggleterm").setup({})

    -- escape from terminal mode with <esc>
    vim.api.nvim_create_autocmd("TermOpen", {
      group = vim.api.nvim_create_augroup("ToggletermKeymaps", { clear = true }),
      pattern = "term://*",
      callback = function(ev)
        vim.keymap.set("t", "<esc>", [[<C-\><C-n>]], { buffer = ev.buf })
      end,
    })
  end,
}
