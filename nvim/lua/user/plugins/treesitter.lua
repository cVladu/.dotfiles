return {
  { "nvim-treesitter/nvim-treesitter", -- treesitter: Better highlighting
    -- `master` is frozen and breaks on Neovim >= 0.12; `main` is the rewrite.
    -- Needs tree-sitter-cli (installed with `cargo install --locked tree-sitter-cli`).
    branch = "main",
    lazy = false, -- main does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      -- Replacement for master's `highlight.enable` + `auto_install`:
      -- on every FileType, install the parser if nvim-treesitter knows it,
      -- then start treesitter highlighting when a parser is available.
      local available = {}
      for _, lang in ipairs(ts.get_available()) do
        available[lang] = true
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang then
            return
          end
          local function start()
            if vim.api.nvim_buf_is_valid(args.buf) then
              pcall(vim.treesitter.start, args.buf, lang)
            end
          end
          if vim.list_contains(ts.get_installed(), lang) or not available[lang] then
            start()
          else
            ts.install({ lang }):await(vim.schedule_wrap(start))
          end
        end,
      })
    end,
  },
}
