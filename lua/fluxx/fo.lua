local utils = require("fluxx.utils")
local fo = {}


fo.file_exist = function(filepath)
	local file, err = io.open(filepath, "r")
	if file ~= nil then
		file:close()
		return true
	end
	print(err)
	return false
end


fo.write_file = function(filepath, content)
	local json_stringify = vim.json.encode(content)
	local file, err = io.open(filepath, "w")
	if file ~= nil then
		file:write(json_stringify)
		file:close()
		return true
	end
	print(err)
	return false
end


fo.read_file = function(filepath)
	local file, err = io.open(filepath, "r")
	if file ~= nil then
		local content = file:read("*all")
		return vim.json.decode(content)
	end
end


local to_linux_path = function(path)
	path = string.gsub(path, "\\", "/")
	while string.find(path, "//") do
		path = string.gsub(path, "//", "/")
	end
	return path
end


fo.normalize_path = function(file_path, dir_path)
	file_path = to_linux_path(file_path)
	dir_path = to_linux_path(dir_path)
	if string.find(file_path, dir_path) ~= 1 then
		return file_path
	end

	local split_seperator = "/"
	local file_parts = utils.split(file_path, split_seperator)
	local dir_parts = utils.split(dir_path, split_seperator)

	local common_idx = 1
	for i = 1, math.min(#file_parts, #dir_parts) do
		if file_parts[i] == dir_parts[i] then
			common_idx = i + 1
		else
			break
		end
	end

	local path_prefix = ""
	return path_prefix .. table.concat(file_parts, split_seperator, common_idx)
end


return fo
