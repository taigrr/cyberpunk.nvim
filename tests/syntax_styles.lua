vim.opt.runtimepath:append(vim.fn.getcwd())

local cyberpunk = require("cyberpunk")
local cases = {
  { italic_comments = false, bold_functions = false },
  { italic_comments = true, bold_functions = false },
  { italic_comments = false, bold_functions = true },
  { italic_comments = true, bold_functions = true },
  { italic_comments = false, bold_functions = false },
}

for _, opts in ipairs(cases) do
  cyberpunk.setup(opts)

  for _, group in ipairs({ "Comment", "@comment" }) do
    local highlight = vim.api.nvim_get_hl_by_name(group, true)
    assert(highlight.foreground == 0x0eeafa, group .. " must retain its comment color")
    assert((highlight.italic == true) == opts.italic_comments, group .. " must honor italic_comments")
    assert(highlight.bold ~= true, group .. " must not inherit bold_functions")
  end

  for _, group in ipairs({ "Function", "@function", "@lsp.type.function" }) do
    local highlight = vim.api.nvim_get_hl_by_name(group, true)
    assert(highlight.foreground == 0x408000, group .. " must retain its function color")
    assert((highlight.bold == true) == opts.bold_functions, group .. " must honor bold_functions")
    assert(highlight.italic ~= true, group .. " must not inherit italic_comments")
  end

  local builtin = vim.api.nvim_get_hl_by_name("@function.builtin", true)
  assert(builtin.bold == true, "builtin functions must remain bold regardless of bold_functions")
  local parameter = vim.api.nvim_get_hl_by_name("@parameter", true)
  assert(parameter.italic == true, "parameters must remain italic regardless of italic_comments")
  local keyword = vim.api.nvim_get_hl_by_name("Keyword", true)
  assert(keyword.bold == true and keyword.italic ~= true, "unrelated keyword defaults must remain unchanged")
end

cyberpunk.setup({ italic_comments = true, bold_functions = true })
cyberpunk.setup()
for _, group in ipairs({ "Comment", "@comment", "Function", "@function", "@lsp.type.function" }) do
  local highlight = vim.api.nvim_get_hl_by_name(group, true)
  assert(highlight.bold ~= true and highlight.italic ~= true, group .. " must restore default styles")
end
