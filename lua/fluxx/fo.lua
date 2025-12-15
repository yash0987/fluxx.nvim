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


return fo
