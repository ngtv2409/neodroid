-- Neodroid integration plugin
--
-- The app must have "Allow remote clipboard" enabled in its Integration settings.
-- When it is disabled, every clipboard operation fails with an error returned by the
-- app.

local M = {}

local utils = require("neodroid.utils")

local OPTION_KEYS = {
    "neodroid_smooth_scroll",
    "neodroid_scroll_animation_length",
    "neodroid_cursor_animation_length",
    "neodroid_cursor_animation_enable_in_insert",
    "neodroid_cursor_animation_enable_in_cmd",
}

local function notify_option(key, value)
    -- keep the event arity stable when an option is unset. the app treats a
    -- nil value as "fall back to the app setting".
    if value == nil then
        value = vim.NIL
    end

    local channel = utils.find_neodroid_channel()
    if not channel then
        return
    end
    vim.fn.rpcnotify(channel, "neodroid_option_set", key, value)
end

function __on_neodroid_variable_changed(_, key, value)
    notify_option(key, value.new)
end

local function send_current_options()
    for _, key in ipairs(OPTION_KEYS) do
        if vim.g[key] ~= nil then
            notify_option(key, vim.g[key])
        end
    end
end

function M.setup()
    vim.cmd([[
      function! NeodroidVariableChanged(dict, key, value)
        call luaeval('__on_neodroid_variable_changed(_A[1], _A[2], _A[3])', [a:dict, a:key, a:value])
      endfunction

      call dictwatcheradd(g:, 'neodroid_*', 'NeodroidVariableChanged')
    ]])

    -- Options can be set in the user's config before the app has attached and
    -- named its RPC channel. Send them now when possible, then again once the
    -- UI (and therefore the app channel) is available.
    send_current_options()
    local group = vim.api.nvim_create_augroup("neodroid_options", { clear = true })
    vim.api.nvim_create_autocmd("UIEnter", {
        group = group,
        callback = send_current_options,
    })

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

    local scripts = require("neodroid.optional_scripts")
    M.scripts = scripts
end

return M
