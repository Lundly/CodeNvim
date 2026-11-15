-- 可选的配置
local profiles = {
  { key = "a", name = "codenvim", module = "core" },
  { key = "b", name = "minimal", module = "minimal" },
}

local choice_path = vim.fn.stdpath("state") .. "/codenvim"

local function get_profile(name)
  for _, profile in ipairs(profiles) do
    if profile.name == name then
      return profile
    end
  end
end

local default_profile = get_profile("minimal")

local function read_choice()
  local file = io.open(choice_path, "r")
  if not file then
    return nil
  end

  local name = file:read("*l")
  file:close()

  return get_profile(name)
end

local function save_choice(profile)
  vim.fn.mkdir(vim.fn.fnamemodify(choice_path, ":h"), "p")

  local file = io.open(choice_path, "w")
  if file then
    file:write(profile.name)
    file:close()
  end
end

-- 修改配置指令
vim.api.nvim_create_user_command("Codenvim", function(opts)
  local profile = get_profile(opts.args)

  if not profile then
    vim.notify("未知配置: " .. opts.args, vim.log.levels.ERROR)
    return
  end

  save_choice(profile)
  vim.notify("已切换到 " .. profile.name .. "，重启 nvim 后生效")
end, {
  nargs = 1,
  complete = function()
    local names = {}
    for _, profile in ipairs(profiles) do
      table.insert(names, profile.name)
    end
    return names
  end,
})

local function prompt_choice()
  local choices = {}
  local default_index = 1

  for index, profile in ipairs(profiles) do
    table.insert(choices, string.format("&%s: %s", profile.key, profile.name))
    if profile == default_profile then
      default_index = index
    end
  end

  local index = vim.fn.confirm("选择要加载的配置", table.concat(choices, "\n"), default_index)

  return profiles[index]
end

local profile = read_choice()

if not profile and #vim.api.nvim_list_uis() > 0 then
  profile = prompt_choice()
  if profile then
    save_choice(profile)
  end
end

profile = profile or default_profile or profiles[1]

require(profile.module)
