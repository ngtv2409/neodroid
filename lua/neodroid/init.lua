-- Neodroid integration plugin
--
-- The app must have "Allow remote clipboard" enabled in its Integration settings.
-- When it is disabled, every clipboard operation fails with an error returned by the
-- app.

local M = {}

local OPTION_KEYS = {
    "neodroid_smooth_scroll",
    "neodroid_scroll_animation_length",
}

local function notify_option(key, value)
    -- keep the event arity stable when an option is unset. the app treats a
    -- nil value as "fall back to the app setting".
    if value == nil then
        value = vim.NIL
    end
    vim.fn.rpcnotify(0, "neodroid_option_set", key, value)
end

function __on_neodroid_variable_changed(_, key, value)
    notify_option(key, value.new)
end

function M.setup()
    vim.cmd([[
      function! NeodroidVariableChanged(dict, key, value)
        call luaeval('__on_neodroid_variable_changed(_A[1], _A[2], _A[3])', [a:dict, a:key, a:value])
      endfunction

      call dictwatcheradd(g:, 'neodroid_*', 'NeodroidVariableChanged')
    ]])

    -- send options set before setup
    for _, key in ipairs(OPTION_KEYS) do
        if vim.g[key] ~= nil then
            notify_option(key, vim.g[key])
        end
    end

    local clipboard = require("neodroid.clipboard")
    M.clipboard = clipboard

    local function clipboard_setup()
        vim.g.clipboard = {
            name = "neodroid",
            copy = {
                ["+"] = clipboard.set,
                ["*"] = clipboard.set,
            },
            paste = {
                ["+"] = clipboard.get,
                ["*"] = clipboard.get,
            },
            cache_enabled = 0,
        }
    end

    clipboard_setup()
    vim.api.nvim_create_user_command("NeodroidClipboardSetup", clipboard_setup, {})

    -- Re-run the clipboard provider setup so this works even when the provider
    -- was initialized before this file was sourced.
    vim.g.loaded_clipboard_provider = nil
    vim.cmd.runtime("autoload/provider/clipboard.vim")
end

return M
