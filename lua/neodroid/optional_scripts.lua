-- Useful scripts to use with neodroid
-- They might change user config and should be used explicitly by users
-- to avoid unexlected behaviors

local M = {}

function M.turn_off_cursorline_when_mouse_scroll()
  local delay_ms = 150

  local timer = vim.uv.new_timer()
  local scroll_keys = {
    "<ScrollWheelUp>",
    "<ScrollWheelDown>",
    "<ScrollWheelLeft>",
    "<ScrollWheelRight>",
  }

  local function schedule_restore()
    if not timer then
      return
    end
    timer:stop()
    timer:start(
      delay_ms,
      0,
      vim.schedule_wrap(function()
        vim.opt.cursorline = true
      end)
    )
  end

  local function on_mouse_scroll(key)
    return function()
      vim.opt.cursorline = false
      local feed_key = vim.api.nvim_replace_termcodes(key, true, false, true)
      vim.api.nvim_feedkeys(feed_key, "n", false)
      schedule_restore()
    end
  end

  for _, key in ipairs(scroll_keys) do
    vim.keymap.set({ "n", "v", "i" }, key, on_mouse_scroll(key), {
      silent = true,
      desc = "Disable cursorline while scrolling and restore after",
    })
  end
end

return M
