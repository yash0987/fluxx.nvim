local fo = require("fluxx.fo")
local utils = require("fluxx.utils")

local M = {}

FluxxConfig = FluxxConfig or {}


M.save_changes = function()
	fo.write_file(utils.cache_path, FluxxConfig)
end


local function load_fluxx_config()
	local success, config = pcall(fo.read_file, utils.cache_path)
	local error_msg_empty_file = 'Expected value but found T_END at character 1'
	if not success and config == error_msg_empty_file then
		print(config)
		config = nil
	end

	local p_key = utils.project_key()
	if config == nil or config.projects == nil then
		config = {
			projects = {
				[p_key] = { marks = {} }
			}
		}
	end

	local proj = config.projects[p_key]
	if proj == nil then
		proj = { marks = {} }
	end

	local marks = proj.marks
	for i, mark in pairs(marks) do
		if type(mark) == string then
			marks[i] = {
				absolute_file_path = mark,
				relative_file_path = vim.fs.relpath(p_key, mark) or mark
			}
		end

		marks[i].absolute_file_path = mark.absolute_file_path
		marks[i].relative_file_path = vim.fs.relpath(p_key, mark.absolute_file_path) or mark.absolute_file_path
	end

	return config
end


M.setup = function(opts)
	if not fo.file_exist(utils.cache_path) then
		print("fluxx-data.json not exist")
		if fo.write_file(utils.cache_path, { projects = {} }) then
			print("fluxx-data.json created in config-data path")
		end
	end

	FluxxConfig = load_fluxx_config()
end


M.get_project_config = function(project_key)
	if FluxxConfig.projects[project_key] == nil then
		FluxxConfig.projects[project_key] = { marks = {} }
	end
	return FluxxConfig.projects[project_key]
end


M.set_project_config = function(project_key, marks)
	if FluxxConfig.projects[project_key] == nil then
		FluxxConfig.projects[project_key] = { marks = {} }
	end
	FluxxConfig.projects[project_key] = marks
end


return M
