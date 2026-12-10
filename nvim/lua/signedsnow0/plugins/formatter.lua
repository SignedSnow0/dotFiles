local conform = require("conform")

conform.setup({
	formatters_by_ft = {
		lua = { "stylua" },
	},
	format_on_save = {
		lsp_format = "fallback",
		timeout_ms = 1000,
	},
})

vim.keymap.set({ "n", "v" }, "<leader>ft", function()
	conform.format({
		lsp_format = "fallback",
		async = false,
		timeout_ms = 1000,
	})
end, { desc = "Format file or visual block" })
