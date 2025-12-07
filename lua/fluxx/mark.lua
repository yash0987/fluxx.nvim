local fluxx = require("fluxx")
local fo = require("fluxx.fo")
local utils = require("fluxx.utils")

local mark = {}


local get_buf_name = function(id)
	if id == nil then
		return fo.normalize_path(vim.api.nvim_buf_get_name(0), utils.project_key())
	elseif type(id) == "string" then
		return fo.normalize_path(id, utils.project_key())
	end
end


local get_cursor_and_file_info = function(filepath)
	local cursor_pos = vim.api.nvim_win_get_cursor(0)
	filepath = filepath or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")

	return {
		filepath = filepath,
		cursor_pos = cursor_pos
	}
end


mark.mark_file = function(file_or_buf_name)
	local buf_name = get_buf_name(file_or_buf_name)
	local p_key = utils.project_key()
	local project_config = fluxx.get_project_config(p_key)

	table.insert(project_config.marks, get_cursor_and_file_info(buf_name))
	fluxx.save_changes()
end


return mark
