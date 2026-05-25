return {
  "stevearc/aerial.nvim",
  event = "VeryLazy",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons"
  },
  opts = {
    -- Backend priority: prefer LSP, fallback to Treesitter, then ctags
    backends = { "lsp", "treesitter", "markdown", "asciidoc", "man" },

    -- Layout configuration
    layout = {
      -- Width of the aerial window (default 30)
      default_direction = "prefer_right",
      max_width = { 40, 0.2 }, -- 40 cols or 20% of screen width
      min_width = 25,

      -- Position in the window layout
      placement = "edge", -- "edge" or "window"

      -- Preserve sidebar width when opening
      preserve_equality = false,
    },

    -- Automatically open aerial when entering buffer
    -- Set to false for manual control (recommended)
    attach_mode = "global",

    -- Close aerial automatically when selecting symbol
    close_on_select = false,

    -- Auto-close aerial when it's the last window
    close_automatic_events = { "unsupported" },

    -- Keymaps in aerial window
    keymaps = {
      ["?"] = "actions.show_help",
      ["g?"] = "actions.show_help",
      ["<CR>"] = "actions.jump",
      ["<2-LeftMouse>"] = "actions.jump",
      ["<C-v>"] = "actions.jump_vsplit",
      ["<C-s>"] = "actions.jump_split",
      ["p"] = "actions.scroll",
      ["<C-j>"] = "actions.down_and_scroll",
      ["<C-k>"] = "actions.up_and_scroll",
      ["{"] = "actions.prev",
      ["}"] = "actions.next",
      ["[["] = "actions.prev_up",
      ["]]"] = "actions.next_up",
      ["q"] = "actions.close",
      ["o"] = "actions.tree_toggle",
      ["za"] = "actions.tree_toggle",
      ["O"] = "actions.tree_toggle_recursive",
      ["zA"] = "actions.tree_toggle_recursive",
      ["l"] = "actions.tree_open",
      ["zo"] = "actions.tree_open",
      ["L"] = "actions.tree_open_recursive",
      ["zO"] = "actions.tree_open_recursive",
      ["h"] = "actions.tree_close",
      ["zc"] = "actions.tree_close",
      ["H"] = "actions.tree_close_recursive",
      ["zC"] = "actions.tree_close_recursive",
      ["zr"] = "actions.tree_increase_fold_level",
      ["zR"] = "actions.tree_open_all",
      ["zm"] = "actions.tree_decrease_fold_level",
      ["zM"] = "actions.tree_close_all",
      ["zx"] = "actions.tree_sync_folds",
      ["zX"] = "actions.tree_sync_folds",
    },

    -- Disable aerial in certain buffers
    disable_max_lines = 10000,
    disable_max_size = 2000000, -- 2MB

    -- Filter symbols to show
    filter_kind = {
      "Class",
      "Constructor",
      "Enum",
      "Function",
      "Interface",
      "Module",
      "Method",
      "Struct",
      "Trait",
      "Constant",
      "Variable",
      "Property",
      "Field",
      -- Uncomment to show more granular symbols
      -- "Namespace",
      -- "Package",
      -- "String",
      -- "Number",
      -- "Boolean",
      -- "Array",
      -- "Object",
      -- "Key",
      -- "Null",
    },

    -- Highlight the symbol in the source buffer when cursor is in aerial
    highlight_mode = "split_width",
    highlight_on_hover = true,
    highlight_on_jump = 300, -- ms to highlight after jump

    -- Icons for different symbol types
    icons = {
      Class = " ",
      Constructor = " ",
      Enum = " ",
      Function = "󰊕 ",
      Interface = " ",
      Method = "󰊕 ",
      Module = " ",
      Struct = " ",
      Trait = " ",
      Variable = " ",
      Property = " ",
      Field = " ",
      Constant = " ",
      Namespace = " ",
      Array = " ",
      Object = " ",
      Collapsed = "",
      Expanded = "",
    },

    -- Show box drawing characters for hierarchy
    show_guides = true,
    guides = {
      mid_item = "├─",
      last_item = "└─",
      nested_top = "│ ",
      whitespace = "  ",
    },

    -- Auto-update on buffer changes
    update_events = "TextChanged,InsertLeave",

    -- Virtual text indicator in source buffer
    on_attach = function(bufnr)
      -- Add buffer-local keymaps when aerial attaches
      vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr, desc = "Jump to previous symbol" })
      vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr, desc = "Jump to next symbol" })
    end,

    -- Language-specific settings
    -- Disable for certain filetypes
    ignore = {
      filetypes = {
        "NvimTree",
        "TelescopePrompt",
        "oil",
        "toggleterm",
        "help",
        "man",
        "gitcommit",
        "gitrebase",
      },
      buftypes = { "terminal", "nofile" },
    },

    -- LSP-specific configuration
    lsp = {
      -- Auto-update symbols from LSP
      diagnostics_trigger_update = true,
      update_when_errors = true,
      update_delay = 300, -- ms

      -- Priority for LSP symbol kinds (order matters)
      priority = {
        -- PHPActor
        phpactor = 10,
        -- TypeScript/JavaScript
        ts_ls = 10,
        volar = 10,
        -- Others
        pyright = 10,
      },
    },

    -- Treesitter configuration
    treesitter = {
      experimental_selection_range = true,
    },

    -- Float window configuration
    float = {
      border = "rounded",
      relative = "cursor",
      max_height = 0.9,
      height = nil,
      min_height = { 8, 0.1 },
      override = function(conf, source_winid)
        -- Calculate position based on source window
        return conf
      end,
    },

    -- Markdown-specific
    markdown = {
      -- Use which heading levels
      headings = { "h1", "h2", "h3", "h4", "h5", "h6" },
    },
  },
  config = function(_, opts)
    require("aerial").setup(opts)

    -- Global keymaps
    local keymap = vim.keymap.set
    local aerial_opts = { noremap = true, silent = true }

    -- Toggle aerial window
    keymap("n", "<leader>a", "<cmd>AerialToggle!<CR>",
      vim.tbl_extend("force", aerial_opts, { desc = "Toggle Aerial (symbol outline)" }))

    -- Open aerial in float
    keymap("n", "<leader>A", "<cmd>AerialNavToggle<CR>",
      vim.tbl_extend("force", aerial_opts, { desc = "Toggle Aerial navigation (float)" }))

    -- Navigate symbols
    keymap("n", "<leader>an", "<cmd>AerialNext<CR>",
      vim.tbl_extend("force", aerial_opts, { desc = "Next symbol" }))
    keymap("n", "<leader>ap", "<cmd>AerialPrev<CR>",
      vim.tbl_extend("force", aerial_opts, { desc = "Previous symbol" }))

    -- Info
    keymap("n", "<leader>ai", "<cmd>AerialInfo<CR>",
      vim.tbl_extend("force", aerial_opts, { desc = "Aerial info" }))

    -- Telescope integration
    local has_telescope, telescope = pcall(require, "telescope")
    if has_telescope then
      telescope.load_extension("aerial")

      keymap("n", "<leader>fs", "<cmd>Telescope aerial<CR>",
        vim.tbl_extend("force", aerial_opts, { desc = "Find symbols (Aerial)" }))
    end

    -- Commands for manual control
    vim.api.nvim_create_user_command("AerialStatus", function()
      local bufnr = vim.api.nvim_get_current_buf()
      local aerial = require("aerial")

      print("=== Aerial Status ===")
      print("Buffer: " .. vim.api.nvim_buf_get_name(bufnr))
      print("Filetype: " .. vim.bo[bufnr].filetype)

      -- Get current location in symbol tree
      local location = aerial.get_location(false)
      if location and #location > 0 then
        print("Has symbols: ✅ Yes")
        print("Current symbol: " .. location[#location].name .. " (" .. location[#location].kind .. ")")

        -- Show breadcrumb
        local breadcrumb = {}
        for _, item in ipairs(location) do
          table.insert(breadcrumb, item.name)
        end
        print("Breadcrumb: " .. table.concat(breadcrumb, " > "))
      else
        print("Has symbols: ❌ No")
        print("Current symbol: (none)")
      end

      -- Check LSP clients (indicates which backend is likely being used)
      local clients = vim.lsp.get_clients({ bufnr = bufnr })
      if #clients > 0 then
        print("\nLSP clients (likely backend):")
        for _, client in ipairs(clients) do
          print("  - " .. client.name)
        end
      else
        print("\nLSP clients: None (using Treesitter or ctags)")
      end

      -- Check if aerial window is open
      local is_open = aerial.is_open()
      print("\nAerial window: " .. (is_open and "✅ Open" or "❌ Closed"))

      -- Show configured backends
      print("\nConfigured backends: lsp, treesitter, markdown, asciidoc, man")
    end, { desc = "Show Aerial status and backend info" })

    -- Auto-commands for better integration

    -- Auto-open aerial for certain file types (optional - disabled by default)
    -- Uncomment to enable auto-open
    -- vim.api.nvim_create_autocmd("FileType", {
    --   pattern = { "php", "javascript", "typescript", "vue", "python" },
    --   callback = function()
    --     vim.defer_fn(function()
    --       require("aerial").open()
    --     end, 100)
    --   end,
    -- })

    -- Close aerial when it's the last window
    vim.api.nvim_create_autocmd("BufEnter", {
      callback = function()
        local wins = vim.api.nvim_list_wins()
        local aerial_wins = 0
        for _, win in ipairs(wins) do
          local buf = vim.api.nvim_win_get_buf(win)
          if vim.bo[buf].filetype == "aerial" then
            aerial_wins = aerial_wins + 1
          end
        end

        if aerial_wins > 0 and #wins == aerial_wins then
          vim.cmd("qall")
        end
      end,
    })

    -- Integration with lualine (optional - shows current symbol)
    -- Add this to your lualine config if desired:
    -- sections = {
    --   lualine_x = {
    --     {
    --       "aerial",
    --       sep = " ) ",
    --       depth = nil,
    --       dense = false,
    --       dense_sep = ".",
    --     },
    --   },
    -- }
  end,
}
