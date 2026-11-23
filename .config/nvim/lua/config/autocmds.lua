-- Highlight yank
vim.api.nvim_create_autocmd("TextYankPost", {
	pattern = "*",
	callback = function()
		vim.highlight.on_yank({ higroup = "IncSearch" })
	end,
})

--Prolog compatibility
vim.api.nvim_create_autocmd({ "BufRead", "BufEnter" }, {
	pattern = "*.pl",
	command = "set filetype=prolog",
})

--Handlebars compatibility
vim.api.nvim_create_autocmd({ "BufRead", "BufEnter" }, {
	pattern = "*.handlebars",
	command = "set filetype=html",
})

-- Create directories when saving files
vim.api.nvim_create_autocmd("BufWritePre", {
	group = vim.api.nvim_create_augroup("auto_create_dir", { clear = true }),
	callback = function(event)
		-- Oil buffers are virtual (oil:///path/to/dir), not real files.
		-- Skip them so Oil doesn't create a directory named "oil:" in the cwd.
		if vim.bo[event.buf].filetype == "oil" or event.match:match("^%a[%w+.-]*://") then
			return
		end

		local file = vim.fn.fnamemodify(event.match, ":p")
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":h"), "p")
		local backup = vim.fn.fnamemodify(file, ":p:~:h")
		backup = backup:gsub("[/\\]", "%%")
		vim.go.backupext = backup
	end,
})

-- LSP-integrated file renaming for Oil
-- Yazi doesn't need a specific autocmd to configure the rename integration because it's already bult-in
vim.api.nvim_create_autocmd("User", {
	pattern = "OilActionsPost",
	callback = function(event)
		if event.data.actions[1].type == "move" then
			Snacks.rename.on_rename_file(event.data.actions[1].src_url, event.data.actions[1].dest_url)
		end
	end,
})

-- Reload kitty config on save
vim.api.nvim_create_autocmd("BufWritePost", {
	pattern = { "~/.config/kitty/kitty.conf" },
	callback = function()
		vim.fn.system("kitty @ set-config --from-file ~/.config/kitty/kitty.conf")
		-- If you have multiple Kitty windows and want to reload all of them, you can add --match=all to the command:
		--vim.fn.system("kitty @ set-config --from-file ~/.config/kitty/kitty.conf --match=all")
	end,
})
