return {
  'stevearc/oil.nvim',
  ---@module 'oil'
  ---@type oil.SetupOpts
  opts = {},
  dependencies = { { "echasnovski/mini.icons", opts = {} } },
  cmd = { "Oil" },
  keys = {
      { '<leader>-', '<cmd>Oil<cr>', desc = "Open parent directory" },
  }
}
