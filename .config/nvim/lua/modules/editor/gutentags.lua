return {
  "ludovicchabant/vim-gutentags",
  lazy = false, -- Load immediately to start indexing
  event = { "BufReadPost", "BufNewFile" },
  init = function()
    -- Gutentags configuration must be set before plugin loads

    -- Enable/disable gutentags
    vim.g.gutentags_enabled = 1

    -- Project root markers (stop searching at these)
    vim.g.gutentags_project_root = {
      '.git',
      'composer.json',  -- PHP/Laravel projects
      'package.json',   -- Node.js projects
      '.hg',
      '.svn'
    }

    -- Cache directory for tags files
    local cache_dir = vim.fn.expand('~/.cache/nvim/ctags')
    vim.fn.mkdir(cache_dir, 'p')
    vim.g.gutentags_cache_dir = cache_dir

    -- Generate tags for these file types
    vim.g.gutentags_ctags_tagfile = '.tags'

    -- Ctags executable options
    vim.g.gutentags_ctags_extra_args = {
      '--tag-relative=yes',
      '--fields=+ailmnS',
      '--extras=+q',
      '--languages=PHP,JavaScript,TypeScript,Vue,Python,Rust,Go',

      -- PHP specific
      '--PHP-kinds=+cdfint-av',  -- classes, functions, interfaces, namespaces, traits (exclude variables)

      -- JavaScript/TypeScript specific
      '--javascript-kinds=+cfmCGS',

      -- Exclude common directories
      '--exclude=.git',
      '--exclude=node_modules',
      '--exclude=vendor',
      '--exclude=storage',
      '--exclude=public/storage',
      '--exclude=public/build',
      '--exclude=public/hot',
      '--exclude=bootstrap/cache',
      '--exclude=dist',
      '--exclude=build',
      '--exclude=*.min.js',
      '--exclude=*.min.css',
      '--exclude=coverage',
      '--exclude=.phpunit.result.cache',
    }

    -- Docker support: Use system ctags (not container's)
    -- Gutentags will use local ctags binary even if project is in Docker
    vim.g.gutentags_ctags_executable = 'ctags'

    -- Don't generate tags for these file patterns
    vim.g.gutentags_ctags_exclude = {
      '*.min.js',
      '*.min.css',
      '*.map',
      'node_modules/*',
      'vendor/*',
      'storage/*',
      'public/storage/*',
      'public/build/*',
      'bootstrap/cache/*',
      '.git/*',
      '.cache/*',
      'dist/*',
      'build/*',
      'coverage/*',
      '*.lock',
      'package-lock.json',
      'composer.lock',
      '*.log',
    }

    -- Generate datatypes, usefull for complex code bases
    vim.g.gutentags_generate_on_missing = 1
    vim.g.gutentags_generate_on_write = 1
    vim.g.gutentags_generate_on_new = 1

    -- Performance: Don't generate for empty buffers
    vim.g.gutentags_generate_on_empty_buffer = 0

    -- Verbose output for debugging (disable after testing)
    -- vim.g.gutentags_trace = 1

    -- Add statusline indicator (optional - integrates with lualine if needed)
    vim.g.gutentags_add_default_project_roots = 0
  end,
  config = function()
    -- Keymaps for tag navigation
    local keymap = vim.keymap.set
    local opts = { noremap = true, silent = true }

    -- Tag navigation
    keymap('n', '<leader>gt', '<cmd>tag<CR>', vim.tbl_extend('force', opts, { desc = 'Jump to tag under cursor' }))
    keymap('n', '<leader>gT', '<cmd>pop<CR>', vim.tbl_extend('force', opts, { desc = 'Pop tag stack (go back)' }))
    keymap('n', '<C-]>', '<cmd>tag <C-r><C-w><CR>', vim.tbl_extend('force', opts, { desc = 'Jump to tag under cursor' }))
    keymap('n', 'g]', '<cmd>tjump <C-r><C-w><CR>', vim.tbl_extend('force', opts, { desc = 'Tag jump with selection' }))

    -- Tag search with Telescope integration (if available)
    local ok, telescope = pcall(require, 'telescope.builtin')
    if ok then
      keymap('n', '<leader>ft', telescope.tags, vim.tbl_extend('force', opts, { desc = 'Find tags (Telescope)' }))
      keymap('n', '<leader>fT', telescope.current_buffer_tags, vim.tbl_extend('force', opts, { desc = 'Find buffer tags (Telescope)' }))
    end

    -- Commands for manual control
    vim.api.nvim_create_user_command('GutentagsUpdate', function()
      vim.cmd('GutentagsUpdate!')
      vim.notify('Tags regeneration started', vim.log.levels.INFO)
    end, { desc = 'Force regenerate tags' })

    vim.api.nvim_create_user_command('GutentagsStatus', function()
      local enabled = vim.g.gutentags_enabled == 1
      local cache_dir = vim.g.gutentags_cache_dir
      local project_root = vim.fn['gutentags#get_project_root'](vim.fn.getcwd())

      print('=== Gutentags Status ===')
      print('Enabled: ' .. (enabled and '✅ Yes' or '❌ No'))
      print('Project root: ' .. (project_root ~= '' and project_root or '❌ Not detected'))
      print('Cache directory: ' .. cache_dir)
      print('Tags file: ' .. vim.g.gutentags_ctags_tagfile)

      if project_root ~= '' then
        local tags_file = cache_dir .. '/' .. vim.fn.fnamemodify(project_root, ':t') .. '.tags'
        local exists = vim.fn.filereadable(tags_file) == 1
        print('Tags file exists: ' .. (exists and '✅ Yes' or '⏳ Being generated'))
        if exists then
          local size = vim.fn.getfsize(tags_file)
          print('Tags file size: ' .. string.format('%.2f KB', size / 1024))
        end
      end
    end, { desc = 'Show gutentags status' })

    vim.api.nvim_create_user_command('GutentagsToggle', function()
      if vim.g.gutentags_enabled == 1 then
        vim.g.gutentags_enabled = 0
        vim.notify('Gutentags disabled', vim.log.levels.INFO)
      else
        vim.g.gutentags_enabled = 1
        vim.notify('Gutentags enabled', vim.log.levels.INFO)
      end
    end, { desc = 'Toggle gutentags on/off' })

  end,
}
