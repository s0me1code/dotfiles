-- Neovim 0.12+ requires nvim-treesitter `main` (not legacy configs API).
local languages = {
  'go', 'lua', 'python', 'rust', 'typescript', 'regex',
  'bash', 'markdown', 'markdown_inline', 'kdl', 'sql', 'terraform',
  'html', 'css', 'javascript', 'yaml', 'json', 'toml', 'vim', 'vimdoc',
}

require('nvim-treesitter').setup({})

local installed = require('nvim-treesitter').get_installed('parsers')
local to_install = vim.tbl_filter(function(lang)
  return not vim.tbl_contains(installed, lang)
end, languages)

if #to_install > 0 then
  require('nvim-treesitter').install(to_install)
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = languages,
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

require('nvim-treesitter-textobjects').setup({
  select = {
    lookahead = true,
    selection_modes = {
      ['@parameter.outer'] = 'v',
      ['@function.outer'] = 'V',
    },
  },
  move = {
    set_jumps = true,
  },
})

local select = require('nvim-treesitter-textobjects.select')
local move = require('nvim-treesitter-textobjects.move')
local swap = require('nvim-treesitter-textobjects.swap')

local select_keymaps = {
  ['aa'] = '@parameter.outer',
  ['ia'] = '@parameter.inner',
  ['af'] = '@function.outer',
  ['if'] = '@function.inner',
  ['ac'] = '@class.outer',
  ['ic'] = '@class.inner',
  ['ai'] = '@conditional.outer',
  ['ii'] = '@conditional.inner',
  ['al'] = '@loop.outer',
  ['il'] = '@loop.inner',
  ['at'] = '@comment.outer',
}

for keys, query in pairs(select_keymaps) do
  vim.keymap.set({ 'x', 'o' }, keys, function()
    select.select_textobject(query, 'textobjects')
  end)
end

local move_next_start = {
  [']f'] = '@function.outer',
  [']]'] = '@class.outer',
}
local move_next_end = {
  [']F'] = '@function.outer',
  [']['] = '@class.outer',
}
local move_prev_start = {
  ['[f'] = '@function.outer',
  ['[['] = '@class.outer',
}
local move_prev_end = {
  ['[F'] = '@function.outer',
  ['[]'] = '@class.outer',
}

for keys, query in pairs(move_next_start) do
  vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
    move.goto_next_start(query, 'textobjects')
  end)
end
for keys, query in pairs(move_next_end) do
  vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
    move.goto_next_end(query, 'textobjects')
  end)
end
for keys, query in pairs(move_prev_start) do
  vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
    move.goto_previous_start(query, 'textobjects')
  end)
end
for keys, query in pairs(move_prev_end) do
  vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
    move.goto_previous_end(query, 'textobjects')
  end)
end

vim.keymap.set('n', '<leader>a', function()
  swap.swap_next('@parameter.inner')
end)
vim.keymap.set('n', '<leader>A', function()
  swap.swap_previous('@parameter.inner')
end)
