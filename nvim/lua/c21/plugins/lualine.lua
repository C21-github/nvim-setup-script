return {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
		options = { theme = 'molokai' },
    config = function()
		require('lualine').setup {
			options = {
				icons_enabled = true,
				--theme = 'auto',
				theme = 'everforest',
				component_separators = { left = '|', right = '|'},
				section_separators = { left = '', right = ''},
			},
			sections = {
				lualine_a = {'mode'},
				lualine_b = {{'branch', icon = ''}},
				lualine_c = {{
					'filename',
					path = 1, --Relative path
				}},
				lualine_x = {'diagnostics'	},
				lualine_y = {'progress'},
				-- lualine_z = {
				-- 	{
    --   		'datetime',
    --   		-- options: default, us, uk, iso, or your own format string ("%H:%M", etc..)
    --   		style = '%H:%M'
    -- 			}
				-- }
			},
			-- winbar = {
			-- lualine_a = {},
			-- lualine_b = {},
			-- lualine_c = {},
			-- lualine_x = {},
			-- lualine_y = {},
			-- lualine_z = {}
			-- },
		}
		end
}
