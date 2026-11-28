return {
  "NeogitOrg/neogit",
  version = "v3.0.0",
	dependencies = {
    "nvim-lua/plenary.nvim",         -- required
    "sindrets/diffview.nvim",        -- optional - Diff integration
		"folke/snacks.nvim",
  },
	event = "VeryLazy",
  config = function()
		local neogit = require('neogit')
		neogit.setup {
		  graph_style = "kitty",
		  -- graph_style = "unicode",
			 -- git_services = {
			 -- ["github.com"] = "https://github.com/${owner}/${repository}/compare/${branch_name}?expand=1",
			 -- ["bitbucket.org"] = "https://bitbucket.org/${owner}/${repository}/pull-requests/new?source=${branch_name}&t=1",
			 -- ["gitlab.com"] = "https://gitlab.com/${owner}/${repository}/merge_requests/new?merge_request[source_branch]=${branch_name}",
			 -- ["azure.com"] = "https://dev.azure.com/${owner}/_git/${repository}/pullrequestcreate?sourceRef=${branch_name}&targetRef=${target}",
  -- },
	require("diffview").setup({
  view = {
    merge_tool = {
      layout = "diff3_mixed",
    },
    -- default = {
    --   layout = "diff2_horizontal",
    -- },
  },
})
		}
		vim.api.nvim_set_keymap('n', '<leader>gh', ":DiffviewFileHistory %<CR>", { noremap = true, silent = true, desc = "[G]it file [H]istory"})

		vim.api.nvim_set_keymap('n', '<leader>dm', ':DiffviewOpen master...<CR>', { noremap = true, silent = true, desc = "Diffview master...HEAD"})
		vim.api.nvim_set_keymap('n', '<leader>dh', ':DiffviewOpen HEAD<CR>', { noremap = true, silent = true, desc = "Diffview master...HEAD"})
		vim.keymap.set('n', '<leader>dv', function()
	  vim.api.nvim_feedkeys(":DiffviewOpen ", "c", false)
		end, { desc = "[D]iffviewOpen (prefill)" })

		vim.api.nvim_set_keymap('n', '<leader>gs', ":Neogit<CR>", { noremap = true, silent = true, desc = "Neogit status"})

		vim.api.nvim_set_keymap('n', '<leader>gd', ":Neogit diff<CR>", { noremap = true, silent = true, desc = "Neogit diff"})

		vim.api.nvim_set_keymap('n', '<leader>gl', ':Neogit log<CR>', { noremap = true, silent = true, desc = "NeoGit log"})
	end
}

