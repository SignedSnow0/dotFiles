local treesitter = require("nvim-treesitter")

local parsers = { "lua", "vim", "vimdoc", "wgsl" }

treesitter.setup({})
treesitter.install(parsers)

require("nvim-ts-autotag").setup({})

vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		if pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})
