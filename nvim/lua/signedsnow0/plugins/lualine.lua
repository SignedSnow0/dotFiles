local lualine = require("lualine")

local marathon = {
	normal = {
		a = { fg = "#0b0b0b", bg = "#8aff9e", gui = "bold" },
		b = { fg = "#e8e8e8", bg = "#1e1e1e" },
		c = { fg = "#8c8c8c", bg = "#141414" },
	},
	insert = {
		a = { fg = "#0b0b0b", bg = "#c9c9c9", gui = "bold" },
		b = { fg = "#e8e8e8", bg = "#1e1e1e" },
		c = { fg = "#8c8c8c", bg = "#141414" },
	},
	visual = {
		a = { fg = "#0b0b0b", bg = "#e8e8e8", gui = "bold" },
		b = { fg = "#e8e8e8", bg = "#1e1e1e" },
		c = { fg = "#8c8c8c", bg = "#141414" },
	},
	replace = {
		a = { fg = "#0b0b0b", bg = "#ff5f5f", gui = "bold" },
		b = { fg = "#e8e8e8", bg = "#1e1e1e" },
		c = { fg = "#8c8c8c", bg = "#141414" },
	},
	command = {
		a = { fg = "#0b0b0b", bg = "#8aff9e", gui = "bold" },
		b = { fg = "#e8e8e8", bg = "#1e1e1e" },
		c = { fg = "#8c8c8c", bg = "#141414" },
	},
	inactive = {
		a = { fg = "#555555", bg = "#141414" },
		b = { fg = "#555555", bg = "#141414" },
		c = { fg = "#555555", bg = "#141414" },
	},
}

lualine.setup({
	options = {
		theme = marathon,
	},
	sections = {
		lualine_x = {
			{ "encoding" },
			{ "fileformat" },
			{ "filetype" },
		},
	},
})
