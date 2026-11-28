return {
  "folke/snacks.nvim",
  priority = 1000,
	version = "2.30.0",
  lazy = false,
  ---@type snacks.Config
  opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    bigfile = { enabled = true },
    dashboard = { 
			enabled = false,
			sections = {
				{ section = "header" },
				{ icon = " ", title = "Keymaps", section = "keys", indent = 2, padding = 1 },
				-- { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
				{ icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
				{ section = "startup" },
		},
			preset = {
  		  header = [[]],
			}
		},
    explorer = { enabled = true,

      replace_netrw = true, -- Replace netrw with the snacks explorer
			git_status = true,
	},
		gitbrowse = {},
    indent = { enabled = true },
    input = { enabled = true },
    picker = { enabled = true },
    notifier = { enabled = true },
    quickfile = { enabled = true },
    scope = { enabled = true },
		git = {},
		image = {},
    -- scroll = { enabled = true },
    -- statuscolumn = { enabled = true },
    words = { enabled = true },
    zen = {enabled=true},
  },
	keys = {
			{ "<leader>rn", vim.lsp.buf.rename, desc = "[R]e[n]ame" },
			{ "<leader>ca", vim.lsp.buf.code_action, mode = { "n", "x" }, desc = "[C]ode [A]ction" },
			{
				"<leader>cI",
				function()
					local enabled = vim.lsp.inlay_hint.is_enabled()
					vim.lsp.inlay_hint.enable(not enabled)
				end,
				desc = "Toggle Inlay Hints",
			},
		  { "<leader>sH", function() Snacks.picker.help() end, desc = "[S]earch [H]elp" },
		  { "<leader>sl", function() Snacks.picker.lines() end, desc = "[S]earch [L]ines" },
			{ "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
			{ "<C-p>", function() Snacks.picker.files() end, desc = "Find Files" },
			{ "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Visual selection or word", mode = { "n", "x" } },
			{ "<leader>sg", function() Snacks.picker.grep() end, desc = "Grep" },
    	{ "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
    	{ "<leader>sm", function() Snacks.picker.marks() end, desc = "Marks" },
    { "<leader>sr", function() Snacks.picker.resume() end, desc = "Resume" },	
		{ "<C-b>", function() Snacks.picker.recent() end, desc = "Recent" },
		{ "<leader><leader>", function() Snacks.picker.buffers() end, desc = "Buffers" },
		{ "<leader>ss", function() Snacks.picker() end, desc = "Search pickers" },
		{ "<leader>sc", function() Snacks.picker.commands({layout = {preset = "select"}}) end, desc = "Search Commands" },
		{ "<leader>s/", function() Snacks.picker.grep_buffers() end, desc = "Search in buffers" },

		-- lsp keys

		-- reuse_win=true opens the definition by switching tab if another tab has the definintion file open, but this seems to mess with ctrl+o/i behaviour, so have disabled it
	  { "gd", function() Snacks.picker.lsp_definitions({jump={tagstack=true,reuse_win=false}}) end, desc = "Goto Definition" },
    { "gD", function() Snacks.picker.lsp_declarations() end, desc = "Goto Declaration" },
    { "gr", function() Snacks.picker.lsp_references() end, nowait = true, desc = "References" },
    { "gI", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation" },
    { "gy", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto T[y]pe Definition" },
    { "<leader>ds", function() Snacks.picker.lsp_symbols() end, desc = "LSP Symbols" },
    { "<leader>ws", function() Snacks.picker.lsp_workspace_symbols() end, desc = "LSP Workspace Symbols" },
	
		-- git
    { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "git branch" },
		
		{"<leader>fe", function() Snacks.explorer() end, desc= "toggle snacks explorer"},
		--zen
	  { "<leader>z", function() Snacks.zen() end, desc = "toogle zen mode" },

	}

}
