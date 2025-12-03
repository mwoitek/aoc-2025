-- This script also yields the correct answer to part 1.

---@param input_path string
---@return string[]
local function get_banks(input_path)
  local banks = {} ---@type string[]
  for line in io.lines(input_path, "l") do
    banks[#banks + 1] = line
  end
  return banks
end

---@param s string
---@param indices integer[]
---@return string
local function substring_from_indices(s, indices)
  local sub = ""
  for _, idx in ipairs(indices) do
    sub = sub .. string.sub(s, idx, idx)
  end
  return sub
end

---@param bank string
---@param batteries integer?
---@return number
local function max_joltage(bank, batteries)
  local bank_len = string.len(bank)
  batteries = batteries or 12

  local idxs = {} ---@type integer[]
  local idx_start = 1
  local target = 57 -- ASCII code for 9

  while #idxs < batteries do
    local idx_match = string.find(bank, string.char(target), idx_start, true)
    if idx_match and bank_len - idx_match >= batteries - #idxs - 1 then
      idxs[#idxs + 1] = idx_match
      idx_start = idx_match + 1
      target = 57
    else
      target = target - 1
    end
  end

  local joltage = tonumber(substring_from_indices(bank, idxs)) ---@cast joltage -?
  return joltage
end

---@param banks string[]
---@param batteries integer?
---@return number
local function total_joltage(banks, batteries)
  local total = 0
  for _, bank in ipairs(banks) do
    total = total + max_joltage(bank, batteries)
  end
  return total
end

local banks = get_banks(arg[1])
local batteries = arg[2] and tonumber(arg[2]) or nil
print(string.format("Total joltage: %d", total_joltage(banks, batteries)))
