# BeverlyLIB · Fluffy Hub UI

The default Fluffy Hub appearance is **Graphite Silver**, with a landscape window (900×460 before viewport clamping), charcoal surfaces, and centered search (`Left Ctrl+K`). On a wide desktop window, hovering the icon rail reveals module labels and pushes the content aside; the header and footer stay still. Set `ExpandIconRail = false` for a fixed rail.

Dropdown options now expand inside their own row and push later controls down. This keeps searchable, multi-select and virtualized lists on the same data path. Use `Presentation = "Popover"` to restore a floating dropdown. Wide rows align the field on the right; narrow rows put it below the label. Explicit `AddCheckbox` controls are unchanged; user clicks and synced keybinds on an `AddToggle` switch show a corner notification via `Library:Notify` (respecting `NotifySide`). Use `NotifyOnChange = false` to silence an individual switch.

Existing callers can still use `TabLayout = "Side"`. In top layout, `IconRail = false` restores the horizontal list of main tabs. Tabs with content on one side use the full width; tabs with both sides populated keep two columns. Pass `AdaptiveColumns = false` to preserve two columns even when one side is empty. Saved themes are not overwritten; choose **Graphite Silver** in ThemeManager to switch back to it. **Moss + Lime** and **Legacy Mono** are still available.

## Contextual navigation

With the icon rail enabled, `Window:AddTab` creates a module on the left. Use `module:AddSubTab` for its sections. The top strip shows only the active module's sections and is hidden when fewer than two sections are visible. Switching modules preserves each module's last visible section for the life of that window instance. If a selected section is hidden or removed, the module falls back to its first visible section or its own page.

Graphite keeps the same panel colors across modules. The rail marker, tab underline, switch, slider and inline menu edge pick up the active module's muted accent. Pass `AccentColor = Color3.fromRGB(...)` on a root tab to override it, or `ModuleAccents = false` on the window to keep the theme's accent everywhere.

```luau
local Home = Window:AddTab("Home", "house")
local Presets = Window:AddTab("Presets", "layers")
local Settings = Window:AddTab("Settings", "settings")

local Saved = Presets:AddSubTab("Saved")
local Transfer = Presets:AddSubTab("Import / Export")
local Appearance = Settings:AddSubTab("Appearance")
local Input = Settings:AddSubTab("Input")
local About = Settings:AddSubTab("About")

-- Add components directly to Home, and to each sub-tab for grouped modules.
```

## Fluffy Pulse

The status strip starts at **Idle** and the waveform flashes only when the owning script reports real work. Call the matching function from your script's callbacks instead of sending heartbeats from a UI timer.

```luau
local Window = Library:CreateWindow({
    Title = "Fluffy Hub",
    ScriptHeartbeatTimeout = 8, -- seconds; default 6, clamped to 1–120
})

local function onStartOrResume()
    Window:SetScriptStatus("Running")
end

local function onWorkCheckpoint(tasksDone: number)
    Window:ReportScriptHeartbeat(("%d tasks done"):format(tasksDone))
end

local function onPause()
    Window:SetScriptStatus("Paused", "Waiting for input")
end

local function onStop()
    Window:SetScriptStatus("Stopped")
end

local function onError(message: string)
    Window:SetScriptStatus("Error", message)
end
```

If a running script stops reporting, the strip changes to **Stale · No heartbeat**; the next report brings it back to **Running**. Reports cannot override a deliberate pause, stop, or error. `Window:GetScriptStatus()` returns a snapshot with `State`, optional `Detail`, `Heartbeats`, and `LastHeartbeatAge` in seconds (absent before the first report). Starting or explicitly resuming a run resets the counter; automatic recovery from Stale does not.

Set `ScriptStatus = false` to hide the strip and minimized status text without disabling tracking. Set `Animations = { ScriptPulse = false }` for a static trace. The library displays reports from its caller; it does not inspect or guess whether unrelated scripts are running.

Upstream component documentation: https://docs.mspaint.cc/obsidian
