local fo = require("fluxx.fo")
local utils = require("fluxx.utils")

local mark = {}


local project_key = function()
	return vim.fn.getcwd()
end


local get_cursor_and_file_info = function()
	local filepath = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
	local cursor_pos = vim.api.nvim_win_get_cursor(0)

	return {
		filepath = filepath,
		cursor_pos = cursor_pos
	}
end


mark.mark_file = function()
	local key = project_key()
	local content = fo.read_file(utils.cache_path)
	if content[key] == nil then
		content[key] = {}
	end

	table.insert(content[key], get_cursor_and_file_info())
	fo.write_file(utils.cache_path, content)
end


return mark
