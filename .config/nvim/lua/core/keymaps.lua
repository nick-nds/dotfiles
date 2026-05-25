local opts = { noremap = true, silent = true }

-- Pane Navigation
vim.keymap.set('n', '<C-h>', '<C-w>h', opts)
vim.keymap.set('n', '<C-j>', '<C-w>j', opts)
vim.keymap.set('n', '<C-k>', '<C-w>k', opts)
vim.keymap.set('n', '<C-l>', '<C-w>l', opts)

-- Clipboard operations
vim.keymap.set({'n', 'v'}, 'cp', '"+y', opts) -- Yank to system clipboard

--simple remaps
vim.keymap.set('n', '<leader>e', '<cmd>q<cr>',  opts) --quit vim
vim.keymap.set('n', '<leader>q', '<cmd>qa<cr>',  opts) --quit vim
vim.keymap.set('n', '<leader>T', '<cmd>tabclose<cr>',  opts) --close active tab
vim.keymap.set('n', '<leader>t', '<cmd>tabs<cr>',  opts) --view tabs
vim.keymap.set('n', '<C-t>', '<cmd>tabnew<cr>',  opts) --new tab
vim.keymap.set('n', '<C-left>', '<cmd>tabmove -1<cr>',  opts) --move tab left
vim.keymap.set('n', '<C-right>', '<cmd>tabmove +1<cr>',  opts) --move tab right
vim.keymap.set('n', '<leader>b', '<C-^>',  opts)

-- Snippet-specific keybindings
vim.keymap.set('n', '<leader>ss', function()
    -- Use pcall to handle errors gracefully
    local status, error = pcall(function()
        local snippets = require("utils.snippets")
        snippets.reload()
    end)
    
    if not status then
        vim.notify("Error reloading snippets: " .. tostring(error), vim.log.levels.ERROR)
    end
end, { noremap = true, silent = true, desc = "Reload snippets" })

-- Laravel Pint tools loaded when needed

local lsp_tools_loaded = false
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function()
    if lsp_tools_loaded then return end
    lsp_tools_loaded = true
    require("modules.lsp.tailwind").setup()
    require("modules.lsp.control").setup()
  end,
})

-- Global LSP keybindings (fallback if buffer-local ones don't work)
vim.keymap.set('n', '<leader>gd', vim.lsp.buf.definition,
  { noremap = true, silent = true, desc = "Go to Definition (Global)" })

-- Macros
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
})

-- Config commands
vim.api.nvim_create_user_command('KeybindingsEdit', function()
    vim.cmd('edit ' .. vim.fn.stdpath('config') .. '/KEYBINDINGS.md')
end, { desc = 'Open Neovim keybindings reference' })

-- Config keybindings
vim.keymap.set('n', '<leader>hc', '<cmd>KeybindingsEdit<cr>', { desc = 'Open Keybindings Reference' })

-- Load Laravel testing utilities (for system PHP)
require("utils.laravel-testing").setup_keymaps()
