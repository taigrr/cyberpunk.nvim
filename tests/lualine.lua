vim.opt.runtimepath:append(vim.fn.getcwd())

-- Lualine can load its theme before the colorscheme is configured.
local colors_name = vim.g.colors_name
local palette = require("cyberpunk.palette")
local original_palette = vim.deepcopy(palette)
local theme = require("lualine.themes.cyberpunk")
assert(vim.g.colors_name == colors_name, "loading lualine must not activate the colorscheme")
assert(package.loaded.cyberpunk == nil, "loading lualine must not configure cyberpunk")

local accents = {
  normal = palette.green,
  insert = palette.cyan,
  visual = palette.yellow,
  replace = palette.red,
  command = palette.blue,
  terminal = palette.special,
}

for mode, accent in pairs(accents) do
  local sections = theme[mode]
  assert(type(sections) == "table", mode .. " mode must be defined")
  assert(
    vim.deep_equal(sections.a, { fg = palette.black, bg = accent, gui = "bold" }),
    mode .. " section a must use a bold mode accent"
  )
  assert(
    vim.deep_equal(sections.b, { fg = accent, bg = palette.dark_bg }),
    mode .. " section b must use the matching accent"
  )
end

local neutral = { fg = palette.dark_fg, bg = palette.black }
assert(vim.deep_equal(theme.normal.c, neutral), "normal section c must use neutral colors")
assert(vim.deep_equal(theme.inactive.c, neutral), "inactive section c must use neutral colors")
for _, section in ipairs({ "a", "b" }) do
  assert(
    vim.deep_equal(theme.inactive[section], { fg = palette.dark_fg, bg = palette.dark_bg }),
    "inactive section " .. section .. " must not retain a mode accent or bold styling"
  )
end

-- User customization of one section must not bleed into other modes or the palette.
local original_theme = vim.deepcopy(theme)
theme.insert.a.bg = "#123456"
theme.insert.b.gui = "italic"
for mode, sections in pairs(original_theme) do
  if mode ~= "insert" then
    assert(vim.deep_equal(theme[mode], sections), "customizing insert must not change " .. mode)
  end
end
assert(vim.deep_equal(palette, original_palette), "customizing lualine must not mutate the palette")
