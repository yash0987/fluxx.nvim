local fluxx = require("fluxx")
local utils = require("fluxx.utils")

local nav = {}


nav.file = function(file_idx)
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


nav.next = function()
	local p_key = utils.project_key()
	local project_config = fluxx.get_project_config(p_key)
	local curr_idx = current_mark_index(project_config)
	curr_idx = curr_idx + 1

	if curr_idx > #project_config.marks then
		curr_idx = 1
	end

	nav.file(curr_idx)
end


nav.prev = function()
	local p_key = utils.project_key()
	local project_config = fluxx.get_project_config(p_key)
	local curr_idx = current_mark_index(project_config)
	curr_idx = curr_idx - 1

	if curr_idx < 1 then
		curr_idx = #project_config.marks
	end

	nav.file(curr_idx)
end


return nav
