local fo = require("fluxx.fo")
local ui = require("fluxx.ui")
local utils = require("fluxx.utils")

local M = {}

FluxxConfig = FluxxConfig or {}


M.save_changes = function()
	fo.write_file(utils.cache_path, FluxxConfig)
end


local state = {
	floats = {}
}


M.setup = function(opts)
	if not fo.file_exist(utils.cache_path) then
		print("fluxx-data.json not exist")
		if fo.write_file(utils.cache_path, { projects = {} }) then
			print("fluxx-data.json created in config-data path")
		end
	end

	FluxxConfig = fo.read_file(utils.cache_path)

	vim.keymap.set("n", "<leader>fx", function()
		state.floats = 	ui.create_floating_window(opts)
		local lines = {}
		local curr_project_marks = M.get_project_config(utils.project_key()) or { marks = {} }

		for key, value in ipairs(curr_project_marks.marks) do
			table.insert(lines, value.filepath)
		end

		vim.api.nvim_buf_set_lines(state.floats.buf, 0, -1, true, lines)
	end, {})
end


M.get_project_config = function(project_key)
	if FluxxConfig.projects[project_key] == nil then
		FluxxConfig.projects[project_key] = { marks = {} }
	end
	return FluxxConfig.projects[project_key]
end


return M
