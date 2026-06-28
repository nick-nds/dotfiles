-- paste-load.lua
-- Load whatever is in the system clipboard: a URL, a local file path, or a
-- subtitle file/URL. Uses mpv's native clipboard support (0.41+), so no xclip.

local msg = require 'mp.msg'

local function clipboard()
    local text = mp.get_property("clipboard/text")
    if not text then return nil end
    return text:gsub("^%s+", ""):gsub("%s+$", "")
end

local function load(mode)
    local data = clipboard()
    if not data or data == "" then
        mp.osd_message("Clipboard is empty")
        return
    end
    msg.info(("loadfile (%s): %s"):format(mode, data))
    mp.commandv("loadfile", data, mode)
    local prefix = (mode == "replace") and "▶ Playing: " or "＋ Queued: "
    mp.osd_message(prefix .. data:sub(1, 70))
end

mp.add_key_binding(nil, "paste-play",   function() load("replace") end)
mp.add_key_binding(nil, "paste-append", function() load("append-play") end)

mp.add_key_binding(nil, "paste-subtitle", function()
    local data = clipboard()
    if not data or data == "" then
        mp.osd_message("Clipboard is empty")
        return
    end
    msg.info("sub-add: " .. data)
    mp.commandv("sub-add", data, "select")
    mp.osd_message("Subtitle added: " .. data:sub(1, 60))
end)
