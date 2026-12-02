-- Customize Treesitter
-- --------------------
-- Treesitter customizations are handled with AstroCore
-- as nvim-treesitter simply provides a download utility for parsers

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    treesitter = {
      highlight = true, -- enable/disable treesitter based highlighting
      indent = true, -- enable/disable treesitter based indentation
      auto_install = true, -- enable/disable automatic installation of detected languages
      ensure_installed = {
        -- core languages
        "lua",
        "vim",
        "vimdoc",
        -- shell scripts (no zsh parser exists; bash covers sh-family syntax)
        "bash",
        "fish",
        -- programming languages
        "c",
        "cpp",
        "go",
        "python",
        "asm",
        -- web technologies
        "html",
        "css",
        "javascript",
        "typescript",
        "json",
        "jsonc",
        "yaml",
        "toml",
        -- markup and documentation
        "markdown",
        "markdown_inline",
        -- build and config files
        "cmake",
        "make",
        "dockerfile",
        -- version control
        "git_config",
        "gitcommit",
        "git_rebase",
        "gitignore",
        -- other useful parsers
        "csv",
        "just",
        "nu",
        "powershell",
        "regex",
        "sql",
        "typst",
        "xml",
      },
    },
  },
}
