-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    (vim.hl or vim.highlight).on_yank()
  end,
})

-- close some filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
  pattern = {
    "PlenaryTestPopup",
    "checkhealth",
    "dap-float",
    "dbout",
    "gitsigns-blame",
    "grug-far",
    "help",
    "lspinfo",
    "neotest-output",
    "neotest-output-panel",
    "neotest-summary",
    "notify",
    "qf",
    "spectre_panel",
    "startuptime",
    "tsplayground",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set("n", "q", function()
        vim.cmd("close")
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buffer = event.buf,
        silent = true,
        desc = "Quit buffer",
      })
    end)
  end,
})

-- make it easier to close man-files when opened inline
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "man" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
  end,
})

-- Fix conceallevel for json files
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- disabled auto commented when press "enter" or "o" or "O" to add line
vim.api.nvim_create_autocmd({ "FileType" }, {
  command = "set formatoptions-=ro",
})

-- Auto detect indent width on file open
vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = "*",
  callback = function()
    if vim.bo.buftype ~= "" then
      return
    end
    local lines = vim.api.nvim_buf_get_lines(0, 0, math.min(200, vim.api.nvim_buf_line_count(0)), false)
    local indent_count = {}

    for _, line in ipairs(lines) do
      if line ~= "" then
        local leading = line:match("^( +)")
        if leading then
          local spaces = #leading
          indent_count[spaces] = (indent_count[spaces] or 0) + 1
        end
      end
    end
    local gaps = {}
    for a, _ in pairs(indent_count) do
      for b, _ in pairs(indent_count) do
        if b > a then
          local gap = b - a
          gaps[gap] = (gaps[gap] or 0) + 1
        end
      end
    end
    local detected = 0
    local max_count = 0
    for gap, count in pairs(gaps) do
      if count > max_count then
        max_count = count
        detected = gap
      end
    end
    if detected > 0 then
      vim.bo.shiftwidth = detected
      vim.bo.tabstop = detected
    end
  end,
})

