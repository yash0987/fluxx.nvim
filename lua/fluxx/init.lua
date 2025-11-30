local fo = require("fluxx.fo")
local utils = require("fluxx.utils")

local M = {}


local create_floating_window = function(opts)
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

	return { win = win, buf = buf }
end


M.setup = function(opts)
	if not fo.file_exist(utils.cache_path) then
		print("fluxx-data.json not exist")
		if fo.write_file(utils.cache_path, {}) then
			print("fluxx-data.json created in config-data path")
		end
	end

	vim.keymap.set("n", "<leader>fx", function()
		local win_info = create_floating_window(opts)
		local json_content = fo.read_file(utils.cache_path)

		local lines = {}
		local curr_project_marks = json_content[vim.fn.getcwd()] or {}
		for key, value in ipairs(curr_project_marks) do
			table.insert(lines, string.format("%d %s", key, value.filepath))
		end

		vim.api.nvim_buf_set_lines(win_info.buf, 0, -1, true, lines)
	end, {})
end


return M
