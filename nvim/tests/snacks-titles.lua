-- Run from the repository root: nvim --headless -u NONE -i NONE -l nvim/tests/snacks-titles.lua
-- Requires snacks.nvim installed in lazy.nvim's standard data directory.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.rtp:append(vim.fn.stdpath("data") .. "/lazy/snacks.nvim")
local snacks = require("snacks")
snacks.config.picker = dofile(root .. "/.config/nvim/lua/plugins/snacks.lua")[1].opts.picker

local cwd = vim.fn.stdpath("config")
local path = vim.fn.fnamemodify(cwd, ":~")
local function check(opts, expected)
  local title = snacks.picker.config.get(opts).title
  assert(title == expected, ("expected %q, got %q"):format(expected, title))
end

check({ source = "files", cwd = cwd }, "Files: " .. path)
check({ source = "grep", cwd = cwd }, "Grep: " .. path)
check({ source = "live_grep", cwd = cwd }, "Grep: " .. path)
check({ source = "files", cwd = cwd, title = "Config" }, "Config: " .. path)
check({ source = "grep" }, "Grep: " .. vim.fn.fnamemodify(vim.fn.getcwd(0), ":~"))

print("Snacks picker titles: OK")
