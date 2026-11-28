return {
	-- for outlining function outlining
  'stevearc/aerial.nvim',
	opts = {
  layout = {
    default_direction = "float", -- "left"|"right"|"float"|"prefer_left"|"prefer_right"
    -- width = 30,                 -- fixed width, or a float like 0.2 for 20% of window
    -- min_width = 20,
    resize_to_content = true,  -- set true to auto-size to symbol name lengths
  },
	filter_kind = false,
   keymaps = {
    },
},
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons"
  },
  keys = {
    { "<leader>o", "<cmd>AerialToggle<CR>", desc = "Toggle Aerial Outline" },
    { "<leader>O", "<cmd>AerialToggle right<CR>", desc = "Toggle Aerial Outline" },
  },
}
