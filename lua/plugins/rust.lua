return {
	{
		"mrcjkb/rustaceanvim",
		lazy = true,
		version = "^9",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"mfussenegger/nvim-dap",
		},
		ft = { "rust" },
		config = function()
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(event)
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					local buf = event.buf
					if not client or client.name ~= "rust-analyzer" or vim.b[buf].rust_hints_initialized then
						return
					end
					vim.b[buf].rust_hints_initialized = true
					if not require("config.presentation").defer_hints(buf) then
						vim.lsp.inlay_hint.enable(true, { bufnr = buf })
					end
				end,
			})
			vim.g.rustaceanvim = {
				server = {
					default_settings = {
						["rust-analyzer"] = {
							cargo = {
								features = "all",
							},
						},
					},
				},
			}
		end,
	},
	{
		"saecki/crates.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
		ft = "toml",
		lazy = true,
	},
}
