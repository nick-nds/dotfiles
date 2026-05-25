return {
    'nvim-lualine/lualine.nvim',
    lazy = false,  -- Load immediately to show statusline
    priority = 1000,  -- Load early
    dependencies = {
        { 'nvim-tree/nvim-web-devicons', opts = true },
        { 'stevearc/aerial.nvim', optional = true },
    },
    config = function()
        -- Custom component for LSP status
        local function lsp_status()
            local ok, clients = pcall(vim.lsp.get_clients, { bufnr = 0 })
            if not ok or not clients or #clients == 0 then
                return ''
            end

            local buf_client_names = {}
            for _, client in pairs(clients) do
                if client.name ~= 'null-ls' and client.name ~= 'copilot' then
                    table.insert(buf_client_names, client.name)
                end
            end

            if #buf_client_names > 0 then
                return ' [' .. table.concat(buf_client_names, ', ') .. ']'
            else
                return ''
            end
        end

        -- Custom component for test status (if in test file)
        local function test_file_indicator()
            local ok, path = pcall(vim.api.nvim_buf_get_name, 0)
            if not ok or not path then
                return ''
            end

            if path:match('Test%.php$') or path:match('%.test%.') or path:match('%.spec%.') then
                return '󰙨 Test'
            end
            return ''
        end

        -- Custom component for Docker indicator (cached)
        local docker_indicator_cache = nil
        local function docker_indicator()
            if docker_indicator_cache ~= nil then return docker_indicator_cache end
            docker_indicator_cache = ''
            if vim.fn.filereadable('.env') == 1 then
                local ok, env = pcall(vim.fn.readfile, '.env')
                if ok and env then
                    for _, line in ipairs(env) do
                        if line:match('^COMPOSE_PROJECT=') then
                            docker_indicator_cache = '󰡨 Docker'
                            break
                        end
                    end
                end
            end
            return docker_indicator_cache
        end

        require('lualine').setup({
            options = {
                theme = 'gruvbox',
                component_separators = { left = '', right = '' },
                section_separators = { left = '', right = '' },
                disabled_filetypes = {
                    statusline = { 'NvimTree', 'aerial' },
                    winbar = {},
                },
                ignore_focus = {},
                always_divide_middle = true,
                globalstatus = true,
                refresh = {
                    statusline = 1000,
                    tabline = 1000,
                    winbar = 1000,
                }
            },
            sections = {
                lualine_a = {
                    {
                        'mode',
                        fmt = function(str) return str:sub(1, 1) end
                    },
                },
                lualine_b = {
                    {
                        'branch',
                        icon = '',
                        color = { gui = 'bold' },
                    },
                    {
                        'diff',
                        colored = true,
                        symbols = { added = ' ', modified = ' ', removed = ' ' },
                    },
                },
                lualine_c = {
                    {
                        'filename',
                        file_status = true,
                        path = 1,
                        shorting_target = 40,
                        symbols = {
                            modified = '[+]',
                            readonly = '[-]',
                            unnamed = '[No Name]',
                            newfile = '[New]',
                        }
                    },
                    {
                        test_file_indicator,
                        color = { fg = '#fe8019', gui = 'bold' },
                        cond = function()
                            return test_file_indicator() ~= ''
                        end
                    },
                },
                lualine_x = {
                    {
                        'aerial',
                        sep = ' ',
                        depth = nil,  -- Show full breadcrumb (nil = all levels)
                        dense = false,
                        dense_sep = '.',
                        colored = true,
                        cond = function()
                            local ok, aerial = pcall(require, 'aerial')
                            if not ok then
                                return false
                            end
                            local ok2, symbols = pcall(aerial.get_location, true)
                            return ok2 and symbols and #symbols > 0
                        end,
                    },
                    {
                        'diagnostics',
                        sources = { 'nvim_diagnostic' },
                        sections = { 'error', 'warn', 'info', 'hint' },
                        symbols = {
                            error = ' ',
                            warn = ' ',
                            info = ' ',
                            hint = ' ',
                        },
                        colored = true,
                        update_in_insert = false,
                        always_visible = false,
                    },
                    {
                        lsp_status,
                        icon = '',
                        color = { fg = '#b8bb26' },
                        cond = function()
                            return lsp_status() ~= ''
                        end
                    },
                    {
                        docker_indicator,
                        color = { fg = '#83a598' },
                        cond = function()
                            return docker_indicator() ~= ''
                        end
                    },
                },
                lualine_y = {
                    {
                        'filetype',
                        colored = true,
                        icon_only = false,
                    },
                    {
                        'progress',
                    },
                },
                lualine_z = {
                    { 'location' },
                },
            },
            inactive_sections = {
                lualine_a = {},
                lualine_b = {},
                lualine_c = {
                    {
                        'filename',
                        file_status = true,
                        path = 1,
                    }
                },
                lualine_x = { 'location' },
                lualine_y = {},
                lualine_z = {},
            },
            tabline = {},
            winbar = {},
            inactive_winbar = {},
            extensions = { 'fugitive', 'oil', 'toggleterm', 'man' },
        })
    end,
}
