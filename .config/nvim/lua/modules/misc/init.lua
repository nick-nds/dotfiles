return {

	 --telescope recommended dependcies
	 { 'nvim-treesitter/nvim-treesitter', build = ':TSUpdate' },
	 {'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
	 --lua `fork` of vim-web-devicons for neovim
	 'nvim-tree/nvim-web-devicons',

	 'christoomey/vim-system-copy',

	 --A git blame plugin for neovim inspired by VS Code's GitLens plugin
	 { 'APZelos/blamer.nvim', cmd = { "BlamerToggle", "BlamerShow", "BlamerHide" } },

    -- A lightweight Vim/Neovim plugin to display buffers and tabs in the tabline 
    -- 'pacha/vem-tabline',
    
    {
      "iamcco/markdown-preview.nvim",
      cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
      build = "cd app && npm install",
      init = function()
        vim.g.mkdp_filetypes = { "markdown" }
      end,
      ft = { "markdown" },
    },
}
