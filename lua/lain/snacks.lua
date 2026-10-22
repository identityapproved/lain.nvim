-- snacks.nvim's lazygit theme: the entries whose defaults lain's groups break.
local M = {}

-- lazygit paints the selected line's bg under each row's own fg, and a
-- cherry-picked commit's fg over its bg. snacks feeds them Visual's bg and
-- Identifier/Function's fg, all cream or peach under cream or peach text.
local theme = {
  selectedLineBgColor = { bg = "LainLazygitSelectedLine" },
  cherryPickedCommitBgColor = { bg = "LainLazygitCherryPicked" },
  cherryPickedCommitFgColor = { fg = "LainLazygitCherryPicked" },
}

local function same(a, b)
  return type(a) == "table" and a.fg == b.fg and a.bg == b.bg and a.bold == b.bold
end

-- Snacks.config.lazygit is the user's table, read when lazygit opens. Fill only
-- the keys left unset, so an explicit choice in the snacks opts still wins;
-- before Snacks.setup this lands in the defaults the opts are merged over.
local function patch(snacks, on)
  local cfg = snacks.config.lazygit
  cfg.theme = cfg.theme or {}
  for key, entry in pairs(theme) do
    if on and cfg.theme[key] == nil then
      cfg.theme[key] = vim.deepcopy(entry)
    elseif not on and same(cfg.theme[key], entry) then
      cfg.theme[key] = nil
    end
  end
end

function M.apply()
  local group = vim.api.nvim_create_augroup("lain_snacks", { clear = true })
  -- Another colorscheme has no Lain* groups; hand the entries back to snacks.
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      if vim.g.colors_name ~= "lain" and package.loaded.snacks then
        patch(package.loaded.snacks, false)
        vim.api.nvim_del_augroup_by_id(group)
      end
    end,
  })
  if package.loaded.snacks then
    patch(package.loaded.snacks, true)
    return
  end
  -- The colorscheme often loads before snacks; catch it when it arrives.
  local function late()
    if package.loaded.snacks and vim.g.colors_name == "lain" then
      patch(package.loaded.snacks, true)
      return true
    end
  end
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "LazyLoad",
    callback = function(ev)
      return ev.data == "snacks.nvim" and late()
    end,
  })
  vim.api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = late })
end

return M
