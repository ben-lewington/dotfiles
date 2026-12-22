-- Hyprland configuration -- ported from the supplied Hyprlang config.
-- For Hyprland 0.55+ (native Lua configuration).
-- Install as ~/.config/hypr/hyprland.lua.

-- Monitor configuration ------------------------------------------------------
-- Use hyprctl monitors all to discover output descriptions.

-- Home setup
hl.monitor({
    output = "desc:Samsung Electric Company LF24T35 HK2R301835",
    mode = "1920x1080",
    position = "0x0",
    scale = 1,
})

hl.monitor({
    output = "desc:AOC 24G15N AP15423Z01096",
    mode = "1920x1080",
    position = "1921x0",
    scale = 1,
    -- transform = 1, -- Uncomment for 90-degree portrait; use 3 for 270 degrees.
})

hl.monitor({
    output = "desc:Chimei Innolux Corporation 0x14C0",
    mode = "1920x1080",
    position = "0x1080",
    scale = 1,
})

-- France setup
hl.monitor({
    output = "desc:Acer Technologies G277HU T1UEE0018500",
    mode = "2560x1440",
    position = "1080x0",
    scale = 1,
})

hl.monitor({
    output = "desc:Acer Technologies K242HYL TBNEE0038551",
    mode = "1920x1080",
    position = "0x0",
    scale = 1,
    -- transform = 1, -- Uncomment if mounted in portrait (use 3 for opposite rotation).
    -- Without rotation, this output overlaps the G277HU at the supplied coordinates.
})

-- Fallback for any other monitor
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

-- Variables ------------------------------------------------------------------
local mod = "SUPER"
local term = "ghostty"
local menu = [[wofi --show=drun --lines=6 --prompt=""]]

-- Autostart ------------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("swww-daemon")
    hl.exec_cmd("waypaper --restore")
    hl.exec_cmd("nm-applet")
end)

-- General, decoration, input, layout and misc --------------------------------
hl.config({
    general = {
        border_size = 2,
        gaps_in = 4,
        gaps_out = 8,
        layout = "dwindle",
        col = {
            active_border = "rgb(8fd4ff)",
            inactive_border = "rgba(595959aa)",
        },
    },

    decoration = {
        rounding = 7,
        blur = {
            enabled = true,
            size = 2,
            passes = 2,
            noise = 0.02,
            brightness = 1.0,
            contrast = 1.0,
        },
        shadow = {
            enabled = true,
            range = 5,
            color = "rgb(8fd4ff)",
            offset = { 0, 0 },
        },
    },

    input = {
        follow_mouse = 1,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})

-- Key bindings: General ------------------------------------------------------
local dsp = hl.dsp

hl.bind(mod .. " + Return", dsp.exec_cmd(term))
hl.bind(mod .. " + SHIFT + Q", dsp.window.close())
hl.bind(mod .. " + Z", dsp.exec_cmd("woomer"))
hl.bind(mod .. " + D", dsp.exec_cmd(menu))

-- Drag/resize with mod + mouse
hl.bind(mod .. " + mouse:272", dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", dsp.window.resize(), { mouse = true })

-- Reload and exit
hl.bind(mod .. " + C", dsp.exec_cmd("hyprctl reload"))
hl.bind(mod .. " + E", dsp.exit())

-- Lock screen and screenshot
hl.bind(mod .. " + V", dsp.exec_cmd("swaylock"))
hl.bind(mod .. " + Y", dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]]))

-- Key bindings: Navigation ---------------------------------------------------
local directions = {
    H = "l",
    J = "d",
    K = "u",
    L = "r",
    Left = "l",
    Down = "d",
    Up = "u",
    Right = "r",
}

for key, direction in pairs(directions) do
    hl.bind(mod .. " + " .. key, dsp.focus({ direction = direction }))
    hl.bind(mod .. " + SHIFT + " .. key, dsp.window.move({ direction = direction }))
end

-- Key bindings: Workspaces ---------------------------------------------------
-- 1..9 switch to workspaces 1..9; 0 switches to workspace 10.
for workspace = 1, 10 do
    local key = tostring(workspace % 10)

    hl.bind(mod .. " + " .. key, dsp.focus({ workspace = workspace }))
    hl.bind(mod .. " + SHIFT + " .. key, dsp.window.move({
        workspace = workspace,
        follow = true,
    }))
end

-- Key bindings: Layout -------------------------------------------------------
hl.bind(mod .. " + B", dsp.layout("preselect l"))

-- Super+V was also assigned to swaylock in the original config.
-- Use Super+Shift+V for the vertical split instead.
hl.bind(mod .. " + SHIFT + V", dsp.layout("preselect d"))

hl.bind(mod .. " + F", dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod .. " + SHIFT + Space", dsp.window.float({ action = "toggle" }))

-- Preserve the two original Super+Space actions in the same order.
hl.bind(mod .. " + Space", function()
    hl.dispatch(dsp.window.cycle_next({ next = true }))
    hl.dispatch(dsp.window.move({ x = 0, y = 0, relative = true }))
end)

-- Scratchpad -----------------------------------------------------------------
hl.bind(mod .. " + SHIFT + Minus", dsp.window.move({
    workspace = "special:scratchpad",
    follow = true,
}))
hl.bind(mod .. " + Minus", dsp.workspace.toggle_special("scratchpad"))

-- Resize submap --------------------------------------------------------------
hl.bind(mod .. " + R", dsp.submap("resize"))

hl.define_submap("resize", function()
    local resize_steps = {
        H = { -10, 0 },
        J = { 0, 10 },
        K = { 0, -10 },
        L = { 10, 0 },
        Left = { -10, 0 },
        Down = { 0, 10 },
        Up = { 0, -10 },
        Right = { 10, 0 },
    }

    for key, step in pairs(resize_steps) do
        hl.bind(key, dsp.window.resize({
            x = step[1],
            y = step[2],
            relative = true,
        }), { repeating = true })
    end

    hl.bind("Return", dsp.submap("reset"))
    hl.bind("Escape", dsp.submap("reset"))
end)
