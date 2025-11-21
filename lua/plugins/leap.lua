return {
  "ggandor/leap.nvim",
  enabled = true,
  keys = { { "s", mode = { "n", "x", "o" }, desc = "Leap Forward to" }, },
  config = function(_, opts)
    local leap = require('leap')
      leap.opts.safe_labels = {}
      leap.opts.preview_filter =
          function (ch0, ch1, ch2)
            return not (
              ch1:match('%s') or
              ch0:match('%a') and ch1:match('%a') and ch2:match('%a')
            )
          end
      vim.keymap.set({'n', 'x', 'o'}, 's', function()
      vim.api.nvim_set_hl(0, 'LeapBackdrop', { link = 'Comment' })
        leap.leap {
          target_windows = require('leap.user').get_focusable_windows(),
          bidirectional = true, -- Explicitly enable bidirectional search
        }
      end, { desc = "Leap bidirectionally across all windows" })
  end,
}
