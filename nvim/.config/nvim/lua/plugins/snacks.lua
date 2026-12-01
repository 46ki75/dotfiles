local function set_cwd_title(opts)
  local cwd = opts.cwd or vim.fn.getcwd(0)
  local title = opts.title or Snacks.picker.util.title(opts.source or "search")
  local suffix = ": " .. vim.fn.fnamemodify(cwd, ":~")
  -- Snacks can run a source config callback more than once during option resolution.
  opts.title = vim.endswith(title, suffix) and title or title .. suffix
end

return {
  {
    "folke/snacks.nvim",
    init = function()
      local function set_path_highlights()
        -- NonText is too dim for filenames; copy only foregrounds to preserve picker backgrounds.
        for group, source in pairs({
          SnacksPickerPathHidden = "Normal",
          SnacksPickerPathIgnored = "Conceal",
        }) do
          local fg = vim.api.nvim_get_hl(0, { name = source, link = false }).fg
          vim.api.nvim_set_hl(0, group, { fg = fg })
        end
      end
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("snacks_path_highlights", { clear = true }),
        callback = set_path_highlights,
      })
      set_path_highlights()
    end,
    opts = {
      image = {
        enabled = not vim.g.neovide,
      },
      picker = {
        sources = {
          -- Stow deploys individual files as symlinks; rg otherwise skips them.
          explorer = { hidden = true, ignored = true, follow = true },
          files = { hidden = true, ignored = false, follow = true, config = set_cwd_title },
          grep = { hidden = true, ignored = false, follow = true, config = set_cwd_title },
        },
      },
      dashboard = {
        sections = {
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
        },
      },
    },
  },
}
