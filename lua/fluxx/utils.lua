local utils = {}

local data_path = vim.fn.stdpath("data")
local cache_path = string.format("%s/fluxx-data.json", data_path)

utils.cache_path = cache_path

return utils
