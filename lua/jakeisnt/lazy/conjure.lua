return {
  "Olical/conjure",
  version = "*", -- tagged releases; master is abandoned for main
  ft = { "clojure", "fennel", "python" }, -- etc
  init = function()
    -- Uncomment this to get verbose logging to help diagnose internal Conjure issues
    -- vim.g["conjure#debug"] = true
  end,
}
