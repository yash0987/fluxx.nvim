local fluxx = require("fluxx")
local utils = require("fluxx.utils")

local menu = {}
local state = {
	floats = {}
}

menu.create_floating_window = function(opts)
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

	local buf = state.floats.buf or vim.api.nvim_create_buf(false, true)
	local win = vim.api.nvim_open_win(buf, true, win_config)

	vim.api.nvim_set_option_value("cursorline", true, { win = win })
	vim.api.nvim_set_option_value("cursorlineopt", "screenline", { win = win })
	vim.api.nvim_set_option_value("number", true, { win = win })

	return { win = win, buf = buf }
end


menu.file = function(file_idx)
	local p_key = utils.project_key()
	local project_config = fluxx.get_project_config(p_key)

	local buf = vim.fn.bufadd(project_config.marks[file_idx].absolute_file_path)
	vim.api.nvim_set_option_value("buflisted", true, { buf = buf })
	vim.api.nvim_set_option_value("modifiable", true, { buf = buf })
	vim.api.nvim_set_current_buf(buf)
end


local current_mark_index = function(project_config)
	local idx = 1
	local curr_file = vim.fs.normalize(vim.api.nvim_buf_get_name(0))
	for i, mark in ipairs(project_config.marks) do
		local mark_file = mark.absolute_file_path
		if curr_file == mark_file then
			idx = i
			break
		end
	end

	return idx
end


menu.next = function()
	local p_key = utils.project_key()
	local project_config = fluxx.get_project_config(p_key)
	local curr_idx = current_mark_index(project_config)
	curr_idx = curr_idx + 1

	if curr_idx > #project_config.marks then
		curr_idx = 1
	end

	menu.file(curr_idx)
end


menu.prev = function()
	local p_key = utils.project_key()
	local project_config = fluxx.get_project_config(p_key)
	local curr_idx = current_mark_index(project_config)
	curr_idx = curr_idx - 1

	if curr_idx < 1 then
		curr_idx = #project_config.marks
	end

	menu.file(curr_idx)
end


menu.open_fluxx_win = function (opts)
	state.floats = 	menu.create_floating_window(opts)
	local lines = {}
	local curr_project_marks = fluxx.get_project_config(utils.project_key()) or { marks = {} }

	for _, value in ipairs(curr_project_marks.marks) do
		table.insert(lines, value.relative_file_path)
	end

	vim.api.nvim_buf_set_lines(state.floats.buf, 0, -1, true, lines)

	vim.keymap.set("n", "<CR>", function()
		local select_file_idx = vim.fn.line(".")
		vim.api.nvim_win_hide(state.floats.win)
		menu.file(select_file_idx)
	end, { buffer = state.floats.buf })

	vim.keymap.set("n", "q", function()
		local edited_marks = {}
		local edited_buf_paths = vim.api.nvim_buf_get_lines(state.floats.buf, 0, -1, true)

		local seen_marks = {}
		for idx, value in ipairs(curr_project_marks.marks) do
			seen_marks[value.relative_file_path] = idx
		end

		for _, path in ipairs(edited_buf_paths) do
			if path == "" then
				goto continue
			end
			local normalized_path = vim.fs.normalize(path)
			local abspath = vim.fs.abspath(normalized_path)
			local relpath = vim.fs.relpath(utils.project_key(), normalized_path) or normalized_path

			if seen_marks[path] ~= nil then
				table.insert(
					edited_marks,
					curr_project_marks.marks[seen_marks[path]]
				)
			else
				table.insert(
					edited_marks,
					{
						relative_file_path = relpath,
						absolute_file_path = vim.fs.normalize(abspath),
						cursor_pos = {0,0}
					}
				)
			end
		    ::continue::
		end

		fluxx.set_project_config(utils.project_key(), { marks = edited_marks })
		fluxx.save_changes()
		vim.api.nvim_win_hide(state.floats.win)
	end, { buffer = state.floats.buf })
end


return menu
