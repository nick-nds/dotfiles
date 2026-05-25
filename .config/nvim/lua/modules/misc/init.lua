return {
	 {'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
	 'nvim-tree/nvim-web-devicons',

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
