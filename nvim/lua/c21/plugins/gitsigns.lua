return  {
    'lewis6991/gitsigns.nvim',  -- gitsigns plugin
  version = "v3.0.0",
		event = "VeryLazy",

		config = function()
			require('gitsigns').setup{
				  current_line_blame_formatter = '<abbrev_sha> <author>, - <summary> - <author_time:%R> ',
			  current_line_blame_opts = {
    			virt_text_pos = 'eol', -- 'eol' | 'overlay' | 'right_align'
    			delay = 200,
		  }
		}

			vim.api.nvim_set_keymap('n', '<leader>gB', ':Gitsigns blame<cr>', { noremap = true, silent = true, desc = "gitsigns Blame toggle"})
			vim.api.nvim_set_keymap('n', '<leader>gp', ':Gitsigns preview_hunk<cr>', { noremap = true, silent = true, desc = "gitsigns preview hunk"})
			vim.api.nvim_set_keymap('n', '<leader>gn', ':Gitsigns next_hunk<cr>', { noremap = true, silent = true, desc = "gitsigns next hunk"})

		end
  }
