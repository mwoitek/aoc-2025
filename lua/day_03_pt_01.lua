---@param input_path string
---@return string[]
local function get_banks(input_path)
  local banks = {} ---@type string[]
  for line in io.lines(input_path, "l") do
    banks[#banks + 1] = line
  end
  return banks
end

---@param bank string
---@param first integer?
---@param last integer?
---@return string
---@return integer
local function optimal_battery(bank, first, last)
  first = first or 1
  last = last or string.len(bank)

  local max_char = "0"
  local max_idx = 0

  for idx = first, last do
    local char = string.sub(bank, idx, idx)
    if char > max_char then
      max_char = char
      max_idx = idx
    end
  end

  return max_char, max_idx
end

---@param bank string
---@return number
local function max_joltage(bank)
  local char, idx = optimal_battery(bank)

  local digit_1 ---@type string
  local digit_2 ---@type string

  if idx < string.len(bank) then
    digit_1 = char
    digit_2 = optimal_battery(bank, idx + 1)
  else
    digit_2 = char
    digit_1 = optimal_battery(bank, nil, idx - 1)
  end

  local joltage = tonumber(digit_1 .. digit_2) ---@cast joltage -?
  return joltage
end

---@param banks string[]
---@return number
local function total_joltage(banks)
  local total = 0
  for _, bank in ipairs(banks) do
    total = total + max_joltage(bank)
  end
  return total
end

local banks = get_banks(arg[1])
print(string.format("Total joltage: %d", total_joltage(banks)))
