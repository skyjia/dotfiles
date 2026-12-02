-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- Customize Treesitter

---@type LazySpec
return {
  "nvim-treesitter/nvim-treesitter",
  -- Pin to commit before Neovim 0.12 support was dropped (2026-03-23)
  commit = "42fc28ba",
  opts = {
    ensure_installed = {
      "lua",
      "vim",
      -- add more arguments for adding more treesitter parsers
      "asm",
      "awk",
      "bash",
      "c",
      "cmake",
      "cpp",
      "csv",
      "git_config",
      "gitcommit",
      "gitignore",
      -- FIXME: broken parser
    --   "latex",
      "nu",
      "powershell",
      "python",
      "typst",
    },
  },
}
