-- Run from the repository root: nvim --headless -u NONE -i NONE -l nvim/tests/bufferline-close.lua
-- Requires LazyVim, bufferline.nvim, and snacks.nvim installed by lazy.nvim.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
local lazy = vim.fn.stdpath("data") .. "/lazy"
vim.opt.rtp:append({ lazy .. "/bufferline.nvim", lazy .. "/snacks.nvim" })
require("snacks")

-- Read the default mapping without starting LazyVim.
local load_ui = assert(loadfile(lazy .. "/LazyVim/lua/lazyvim/plugins/ui.lua"))
setfenv(load_ui, setmetatable({ LazyVim = {} }, { __index = _G }))
local defaults = load_ui()[1]
local override = dofile(root .. "/.config/nvim/lua/plugins/bufferline.lua")[1]
require("bufferline").setup(override.opts)
vim.g.mapleader = " "
for _, spec in ipairs({ defaults, override }) do
  for _, key in ipairs(spec.keys or {}) do
    if key[1] == "<leader>bP" then
      vim.keymap.set("n", key[1], key[2])
    end
  end
end

vim.cmd.file("pinned.txt")
local pinned = vim.api.nvim_get_current_buf()
nvim_bufferline()
vim.cmd.BufferLineTogglePin()
vim.cmd.vnew("visible.txt")
local visible = vim.api.nvim_get_current_buf()
vim.cmd.badd("hidden.txt")
local hidden = vim.fn.bufnr("hidden.txt")
vim.cmd("tab split")
local wins = vim.api.nvim_list_wins()

local function close_unpinned()
  nvim_bufferline()
  vim.cmd.normal(" bP")
  assert(vim.deep_equal(vim.api.nvim_list_wins(), wins), "closing unpinned buffers must preserve all windows")
end

close_unpinned()
assert(vim.fn.buflisted(visible) == 0 and vim.fn.buflisted(hidden) == 0, "unpinned buffers must be deleted")
assert(vim.fn.buflisted(pinned) == 1, "the pinned buffer must stay listed")
for _, win in ipairs(wins) do
  assert(vim.api.nvim_win_get_buf(win) == pinned, "windows must show the surviving buffer")
end

nvim_bufferline()
vim.cmd.BufferLineTogglePin()
close_unpinned()
assert(vim.fn.buflisted(pinned) == 0, "the last unpinned buffer must be deleted")
assert(vim.api.nvim_buf_get_name(0) == "", "with no survivors, windows must show an empty buffer")
print("Bufferline unpinned buffer deletion: OK")
