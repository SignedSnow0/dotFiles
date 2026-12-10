local cmp_nvim_lsp = require("cmp_nvim_lsp")
local keymap = vim.keymap

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", {}),
	callback = function(ev)
		local opts = { buffer = ev.buf, silent = true }

		opts.desc = "Show LSP usages"
		keymap.set("n", "ju", "<cmd>Telescope lsp_references<CR>", opts)

		opts.desc = "Jump to declaration"
		keymap.set("n", "jD", vim.lsp.buf.declaration, opts)

		opts.desc = "Show LSP definitions"
		keymap.set("n", "jd", "<cmd>Telescope lsp_definitions<CR>", opts)

		opts.desc = "Show LSP implementations"
		keymap.set("n", "ji", "<cmd>Telescope lsp_implementations<CR>", opts)

		opts.desc = "Show LSP type definitions"
		keymap.set("n", "jt", "<cmd>Telescope lsp_type_definitions<CR>", opts)

		opts.desc = "Show available code actions"
		keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)

		opts.desc = "Rename"
		keymap.set("n", "<leader>rr", vim.lsp.buf.rename, opts)

		opts.desc = "Show buffer diagnostics"
		keymap.set("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", opts)

		opts.desc = "Show line diagnostics"
		keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)

		opts.desc = "Go to previous diagnostic"
		keymap.set("n", "<leader>pd", function()
			vim.diagnostic.jump({ count = -1 })
		end, opts)

		opts.desc = "Go to next diagnostics"
		keymap.set("n", "<leader>nd", function()
			vim.diagnostic.jump({ count = 1 })
		end, opts)

		opts.desc = "Show documentation"
		keymap.set("n", "<leader>dc", vim.lsp.buf.hover, opts)

		opts.desc = "Restart LSP"
		keymap.set("n", "<leader>rs", "<cmd>lsp restart<CR>", opts)
	end,
})

local capabilities = cmp_nvim_lsp.default_capabilities()

vim.lsp.config("*", {
	capabilities = capabilities,
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
			completion = {
				callSnippet = "Replace",
			},
		},
	},
})

-- Enable wgsl for a single file with no project
vim.lsp.config("wgsl_analyzer", {
	root_dir = function(bufnr, on_dir)
		local name = vim.api.nvim_buf_get_name(bufnr)
		local root = vim.fs.root(name, { ".git", "Cargo.toml" })
		on_dir(root or vim.fn.getcwd())
	end,
})

vim.lsp.enable({ "lua_ls", "wgsl_analyzer" })

require("lsp-file-operations").setup()
