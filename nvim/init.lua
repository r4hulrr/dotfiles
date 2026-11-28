vim.g.mapleader = " "
local o = vim.opt
o.number = true
o.relativenumber = true
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.termguicolors = true
o.signcolumn = "yes"
o.ignorecase = true
o.smartcase = true
o.clipboard = "unnamedplus"
o.wrap = false         -- long lines scroll sideways instead of wrapping
o.sidescrolloff = 8
o.scrolloff = 8
o.mouse = "a"           -- drag window borders with the mouse
o.fillchars:append({ vert = "┃" })   -- thicker, easier-to-grab split line
-- Ctrl+Left / Ctrl+Right : resize the current window from the keyboard
vim.keymap.set("n", "<C-Left>", "<cmd>vertical resize -4<cr>")
vim.keymap.set("n", "<C-Right>", "<cmd>vertical resize +4<cr>")

-- plugin manager (lazy.nvim) bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { "ellisonleao/gruvbox.nvim", priority = 1000,
    config = function() vim.cmd.colorscheme("gruvbox") end },

  -- syntax highlighting
  { "nvim-treesitter/nvim-treesitter", branch = "master", build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "rust", "cpp", "c", "lua", "toml", "vim", "vimdoc" },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end },

  -- completion
  { "hrsh7th/nvim-cmp",
    dependencies = { "hrsh7th/cmp-nvim-lsp", "hrsh7th/cmp-buffer", "hrsh7th/cmp-path" },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = { expand = function(args) vim.snippet.expand(args.body) end },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
        sources = { { name = "nvim_lsp" }, { name = "path" }, { name = "buffer" } },
      })
    end },

  -- LSP: rust-analyzer (Rust) + clangd (C/C++)
  { "neovim/nvim-lspconfig", dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      local caps = require("cmp_nvim_lsp").default_capabilities()
      for _, name in ipairs({ "rust_analyzer", "clangd" }) do
        if vim.lsp.config then            -- nvim 0.11+
          vim.lsp.config(name, { capabilities = caps })
          vim.lsp.enable(name)
        else
          require("lspconfig")[name].setup({ capabilities = caps })
        end
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local map = function(k, f) vim.keymap.set("n", k, f, { buffer = ev.buf }) end
          map("gd", vim.lsp.buf.definition)
          map("gr", vim.lsp.buf.references)
          map("K", vim.lsp.buf.hover)
          map("<leader>rn", vim.lsp.buf.rename)
          map("<leader>ca", vim.lsp.buf.code_action)
          map("<leader>f", function() vim.lsp.buf.format({ async = true }) end)
          map("<leader>e", vim.diagnostic.open_float)
        end,
      })
    end },

  -- file tree sidebar: \ toggles it
  { "nvim-neo-tree/neo-tree.nvim", branch = "v3.x", lazy = false, -- so `nvim .` opens the tree
    dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
    keys = { { "\\", "<cmd>Neotree toggle reveal<cr>", desc = "File tree" } },
    opts = {
      window = { position = "left", width = 30 },   -- narrow sidebar, not half the screen
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        hijack_netrw_behavior = "open_default",      -- `nvim .` opens tree as a sidebar
      },
    } },

  -- git: changed lines in the gutter, ]c / [c to jump between hunks
  { "lewis6991/gitsigns.nvim", opts = {
    on_attach = function(buf)
      local gs = require("gitsigns")
      vim.keymap.set("n", "]c", function() gs.nav_hunk("next") end, { buffer = buf })
      vim.keymap.set("n", "[c", function() gs.nav_hunk("prev") end, { buffer = buf })
      vim.keymap.set("n", "<leader>hp", gs.preview_hunk, { buffer = buf })
    end } },

  -- browse all changed files + diffs: <leader>gd open, <leader>gq close
  { "sindrets/diffview.nvim",
    keys = { { "<leader>gd", "<cmd>DiffviewOpen<cr>" }, { "<leader>gq", "<cmd>DiffviewClose<cr>" },
             { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>" } } },

  -- Claude Code inside nvim; its edits open as diffs like in VS Code
  { "coder/claudecode.nvim", dependencies = { "folke/snacks.nvim" }, config = true,
    keys = {
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send selection to Claude" },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
    } },
})
