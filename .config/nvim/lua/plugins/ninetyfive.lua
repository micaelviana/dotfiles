return {
	"numerataz/ninetyfive.nvim",
	enabled = vim.env.NINETYFIVE_ENABLED == "true",
	version = "*",
	opts = {
		mappings = {
			-- Não sequestrar atalhos padrão do Neovim:
			-- <C-w> apaga a palavra anterior no insert e é o prefixo de janelas no normal
			-- <C-h> é usado no insert para apagar a palavra anterior
			-- <C-j> é Enter no insert e movimento para baixo no normal
			accept_word = false,
			accept_line = false,
			reject = false,
		},
	},
}
