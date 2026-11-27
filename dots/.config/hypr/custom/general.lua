-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples
hl.config({
    input = {
        kb_layout = "us,ara",
        kb_options = "ctrl:nocaps,grp:shifts_toggle",
    }
})

local main = "DP-2"
local secondary = "HDMI-A-1"

hl.monitor({
    output = main,
    mode = "1920x1080@180",
    position = "0x0",
    scale = 1,
})

hl.monitor({
    output = secondary,
    mode = "1920x1080@60",
    position = "auto-right",
    scale = 1,
})


hl.workspace_rule({
    workspace = "1",
    monitor = main,
    default = true,
})

hl.workspace_rule({
    workspace = "2",
    monitor = main,
})

hl.workspace_rule({
    workspace = "3",
    monitor = main,
})

hl.workspace_rule({
    workspace = "4",
    monitor = main,
})

hl.workspace_rule({
    workspace = "5",
    monitor = main,
})

hl.workspace_rule({
    workspace = "6",
    monitor = secondary,
})

hl.workspace_rule({
    workspace = "7",
    monitor = secondary,
})

hl.workspace_rule({
    workspace = "8",
    monitor = secondary,
})

hl.workspace_rule({
    workspace = "9",
    monitor = secondary,
})

hl.workspace_rule({
    workspace = "10",
    monitor = secondary,
    default = true,
})

