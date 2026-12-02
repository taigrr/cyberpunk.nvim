vim.opt.runtimepath:append(vim.fn.getcwd())

local cyberpunk = require("cyberpunk")
local palette = require("cyberpunk.palette")
local backgrounds = {
  Normal = palette.black,
  NormalNC = palette.black,
  NormalFloat = palette.dark_bg,
  FloatBorder = palette.dark_bg,
  TelescopeNormal = palette.dark_bg,
  TelescopeBorder = palette.dark_bg,
  TelescopePromptNormal = palette.dark_bg,
  TelescopePromptBorder = palette.dark_bg,
  NvimTreeNormal = palette.dark_bg,
  NoiceCmdline = palette.black,
  NoiceCmdlinePopup = palette.dark_bg,
  NoiceCmdlinePopupBorder = palette.dark_bg,
  NoiceCmdlinePopupBorderSearch = palette.dark_bg,
  NoiceConfirm = palette.dark_bg,
  NoiceConfirmBorder = palette.dark_bg,
  NoiceMini = palette.dark_bg,
  NoicePopup = palette.dark_bg,
  NoicePopupBorder = palette.dark_bg,
  NoicePopupmenuBorder = palette.dark_bg,
  NoiceSplit = palette.dark_bg,
  NoiceSplitBorder = palette.dark_bg,
}

-- Reconfiguration must remove backgrounds and restore them, including plugin UI.
for _, transparent in ipairs({ false, true, false }) do
  cyberpunk.setup({ transparent = transparent })
  vim.cmd.colorscheme("cyberpunk")
  for group, color in pairs(backgrounds) do
    local highlight = vim.api.nvim_get_hl_by_name(group, true)
    local expected = not transparent and tonumber(color:sub(2), 16) or nil
    assert(highlight.background == expected, group .. " must honor transparency after reload")
  end
end

-- Overrides replace links and take precedence over style and transparency options.
cyberpunk.setup({
  transparent = true,
  italic_comments = true,
  overrides = {
    NormalFloat = { bg = "#123456" },
    String = { fg = "#abcdef", bold = true },
    Comment = { link = "String" },
  },
})
vim.cmd.colorscheme("cyberpunk")
assert(vim.api.nvim_get_hl_by_name("NormalFloat", true).background == 0x123456, "override must beat transparency")
local comment = vim.api.nvim_get_hl_by_name("Comment", true)
assert(comment.foreground == 0xabcdef and comment.bold == true, "link override must resolve to custom String")
assert(not comment.italic, "link override must replace the configured comment style")

-- Resetting options must restore original links, colors and styles.
cyberpunk.setup()
vim.cmd.colorscheme("cyberpunk")
local string_highlight = vim.api.nvim_get_hl_by_name("String", true)
assert(string_highlight.foreground == tonumber(palette.blue:sub(2), 16), "reset must restore String's default link")
assert(not string_highlight.bold, "reset must remove override styles")
comment = vim.api.nvim_get_hl_by_name("Comment", true)
assert(comment.foreground == tonumber(palette.cyan:sub(2), 16), "reset must remove the Comment link override")
assert(not comment.italic, "reset must remove the configured comment style")
assert(vim.api.nvim_get_hl_by_name("NormalFloat", true).background == 0x1a1a1a, "reset must restore float background")
