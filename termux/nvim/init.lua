-- Neovim on the phone: light scripting and config editing. Everything required below
-- is copied by deploy from the desktop config in ~/dotfiles/.config/nvim, so change it
-- there. Left out: language servers, debugging, tests, Laravel and Vue.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("could not download lazy.nvim:\n" .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = ","

require("core.options")
-- The desktop keymaps also set up Laravel tests, which do not exist here
package.preload["utils.laravel-testing"] = function()
  return { setup_keymaps = function() end }
end
require("core.keymaps")

require("lazy").setup({
  { import = "modules.editor" },
  { import = "modules.ui" },
  {
    "hrsh7th/nvim-cmp",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = { "hrsh7th/cmp-buffer", "hrsh7th/cmp-path", "hrsh7th/cmp-cmdline" },
    config = function()
      local cmp = require("cmp")
      local desktop = require("modules.completion.config")
      -- The desktop Tab mapping asks LuaSnip, which is not installed here
      local no_snippets = {
        expand_or_jumpable = function() return false end,
        jumpable = function() return false end,
      }
      cmp.setup({
        formatting = desktop.formatting,
        mapping = desktop.get_mappings(cmp, no_snippets),
        sources = { { name = "path" }, { name = "buffer" } },
      })
      desktop.setup_cmdline(cmp)
    end,
  },
  {
    -- The desktop status line needs more than a phone's 65 columns
    "nvim-lualine/lualine.nvim",
    lazy = false,
    opts = {
      options = {
        theme = "gruvbox",
        icons_enabled = false,
        component_separators = "",
        section_separators = "",
        globalstatus = true,
      },
      sections = {
        lualine_a = { { "mode", fmt = function(mode) return mode:sub(1, 1) end } },
        lualine_b = {},
        lualine_c = { { "filename", path = 1, shorting_target = 25 } },
        lualine_x = {},
        lualine_y = { "filetype" },
        lualine_z = { "location" },
      },
      extensions = { "oil", "man" },
    },
  },
}, {
  defaults = { lazy = true },
  install = { colorscheme = { "gruvbox" } },
  change_detection = { notify = false },
})
