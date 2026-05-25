return {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = {
        "nvim-treesitter/nvim-treesitter-textobjects",
    },
    config = function()
        require("nvim-treesitter.configs").setup({
            ensure_installed = {
                "php",
                "vue",
                "typescript",
                "javascript",
                "json",
                "html",
                "css",
                "lua",
                "bash",
                "markdown",
                "markdown_inline",
                "yaml",
                "vimdoc",
                "regex",
                "dockerfile",
                "sql",
            },

            -- Only install what's listed above, don't pull extras
            auto_install = false,

            highlight = {
                enable = true,
                -- Disable on very large files to avoid lag
                disable = function(_, buf)
                    local max_filesize = 200 * 1024 -- 200 KB
                    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
                    if ok and stats and stats.size > max_filesize then
                        return true
                    end
                end,
                additional_vim_regex_highlighting = false,
            },

            incremental_selection = {
                enable = true,
                keymaps = {
                    init_selection    = "<CR>",
                    node_incremental  = "<CR>",
                    node_decremental  = "<BS>",
                    scope_incremental = false, -- not needed, keep it lean
                },
            },

            indent = {
                enable = true,
                -- PHP indentation via treesitter can be unreliable; disable if it causes pain
                disable = {},
            },

            textobjects = {
                select = {
                    enable = true,
                    lookahead = true, -- jump forward to next match automatically
                    keymaps = {
                        ["af"] = { query = "@function.outer", desc = "outer function" },
                        ["if"] = { query = "@function.inner", desc = "inner function" },
                        ["ac"] = { query = "@class.outer",    desc = "outer class" },
                        ["ic"] = { query = "@class.inner",    desc = "inner class" },
                        ["aa"] = { query = "@parameter.outer", desc = "outer parameter" },
                        ["ia"] = { query = "@parameter.inner", desc = "inner parameter" },
                    },
                },

                move = {
                    enable = true,
                    set_jumps = true, -- populate the jumplist
                    goto_next_start = {
                        ["]m"] = { query = "@function.outer", desc = "Next method start" },
                    },
                    goto_next_end = {
                        ["]M"] = { query = "@function.outer", desc = "Next method end" },
                    },
                    goto_previous_start = {
                        ["[m"] = { query = "@function.outer", desc = "Prev method start" },
                    },
                    goto_previous_end = {
                        ["[M"] = { query = "@function.outer", desc = "Prev method end" },
                    },
                },

                swap = {
                    enable = true,
                    swap_next = {
                        ["<leader>sp"] = { query = "@parameter.inner", desc = "Swap parameter forward" },
                    },
                    swap_previous = {
                        ["<leader>sP"] = { query = "@parameter.inner", desc = "Swap parameter backward" },
                    },
                },
            },
        })
    end,
}
