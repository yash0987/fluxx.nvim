local utils = {}

local data_path = vim.fn.stdpath("data")
local cache_path = string.format("%s/fluxx-data.json", data_path)

utils.cache_path = cache_path

utils.project_key = function()
	return vim.fn.getcwd()
end

utils.split = function(str, seperator)
    seperator = seperator or "%s"  -- default: split on whitespace
    local result = {}
    for piece in string.gmatch(str, "([^" .. seperator .. "]+)") do
        table.insert(result, piece)
    end
    return result
end


return utils
