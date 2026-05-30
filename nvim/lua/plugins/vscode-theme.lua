return {
  "Mofiqul/vscode.nvim",
  priority = 1000,
  config = function()
    require("vscode").setup({
      transparent = true,
      italic_comments = true,
    })
    require("vscode").load()
  end,
}
