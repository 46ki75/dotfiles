return {
  {
    "akinsho/bufferline.nvim",
    keys = {
      {
        "<leader>bP",
        function()
          -- BufferLineGroupClose force-deletes buffers even when they are shown in splits.
          require("bufferline").groups.action("ungrouped", function(buf)
            Snacks.bufdelete(buf.id)
          end)
        end,
        desc = "Delete Non-Pinned Buffers",
      },
    },
    opts = {
      options = {
        always_show_bufferline = true,
      },
    },
  },
}
