vim.pack.add({
  'https://github.com/sainnhe/everforest',
  'https://github.com/windwp/nvim-autopairs',
  'https://github.com/folke/flash.nvim'
})

require('nvim-autopairs').setup({
  chech_ts = true,
  disabled_filetype = { 'TelescopePrompt', 'spectre_panel' },
  fast_wrap = {
    map = '<M-E>',
    chars = { '{', '[', '(', '"', "'" }
  }
})

-- require('flash')
vim.keymap.set({ 'n', 'x', 'o' }, 's', function() require("flash").jump() end, { desc = "Flash" })
vim.keymap.set({ 'n', 'x', 'o' }, 'S', function() require("flash").treesitter() end, { desc = "Flash Treesitter" })
vim.keymap.set({ 'x', 'o' }, 'R', function() require("flash").treesitter_search() end, { desc = "Treesitter Search" })
vim.keymap.set('o', 'r', function() require("flash").remote() end, { desc = "Remote Flash" })

-- configurations with everforest below
vim.g.everforest_background = "medium"
vim.g.everforest_diagnostic_virtual_text = 'colored'
-- vim.g.everforest_transparent_background = 2
vim.g.everforest_diagnostic_text_highlight = 1
vim.g.everforest_current_word = "high contrast background"
vim.g.everforest_enable_italic = 1
-- 当切换到 everforest 主题时，自动设置当前行号颜色
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "everforest",
  callback = function()
    vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#E69875", bold = true })
  end,
})

-- load color theme
vim.cmd.colorscheme('everforest')