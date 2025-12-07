local ui = {}

ui.create_floating_window = function(opts)
	local width = opts.width or math.floor(vim.o.columns * 0.4)
	local height = opts.height or math.floor(vim.o.lines * 0.3)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local win_config = {
		relative = "editor",
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
		title = "Fluxx Navigator",
		title_pos = "center",
		width = width,
		height = height
	}
	local buf = vim.api.nvim_create_buf(false, true)
	local win = vim.api.nvim_open_win(buf, true, win_config)

	vim.api.nvim_set_option_value("cursorline", true, { win = win })
	vim.api.nvim_set_option_value("cursorlineopt", "screenline", { win = win })
	vim.api.nvim_set_option_value("number", true, { win = win })

	return { win = win, buf = buf }
end

return ui
