-- Pull in the wezterm API
local wezterm = require("wezterm")

local config = wezterm.config_builder()

local function scheme_for_appearance(appearance)
	return appearance:find("Dark") and "nightfox" or "dayfox"
end

config.color_scheme = wezterm.gui and scheme_for_appearance(wezterm.gui.get_appearance()) or "nightfox"

wezterm.on("window-config-reloaded", function(window)
	local overrides = window:get_config_overrides() or {}
	local scheme = scheme_for_appearance(window:get_appearance())
	if overrides.color_scheme ~= scheme then
		overrides.color_scheme = scheme
		window:set_config_overrides(overrides)
	end
end)

-- Some WezTerm builds don't answer Zellij's terminal appearance query.
-- Zellij titles start with "<session> | ". Only target the local foreground client.
local last_session, last_scheme
wezterm.on("update-status", function(window, pane)
	local session = pane:get_title():match("^([^|]+) | ")
	local scheme = scheme_for_appearance(window:get_appearance())
	if not session or not (pane:get_foreground_process_name() or ""):match("/zellij$") then
		last_session = nil
		return
	end
	if session == last_session and scheme == last_scheme then
		return
	end
	local action = scheme == "dayfox" and "set-light-theme" or "set-dark-theme"
	wezterm.background_child_process({ "zellij", "--session", session, "action", action })
	last_session, last_scheme = session, scheme
end)

config.font = wezterm.font("monospace")
config.font_size = 12
config.freetype_load_target = "Light"
config.freetype_render_target = "HorizontalLcd"

config.enable_tab_bar = false
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true

config.window_padding = {
	left = 24,
	right = 24,
	top = 16,
	bottom = 16,
}
config.window_decorations = "NONE"
config.window_background_opacity = os.getenv("NIRI_SOCKET") and 1.0 or 0.90
config.enable_kitty_keyboard = true

config.keys = {
	{
		key = "F",
		mods = "CTRL|SHIFT",
		action = wezterm.action.DisableDefaultAssignment,
	},
}

config.mouse_bindings = {
	{
		event = { Up = { streak = 1, button = "Left" } },
		mods = "CTRL",
		action = wezterm.action.OpenLinkAtMouseCursor,
	},
	{
		event = { Up = { streak = 1, button = "Left" } },
		mods = "CTRL",
		mouse_reporting = true,
		action = wezterm.action.OpenLinkAtMouseCursor,
	},
	{
		event = { Down = { streak = 1, button = "Left" } },
		mods = "CTRL",
		action = wezterm.action.Nop,
	},
	{
		event = { Down = { streak = 1, button = "Left" } },
		mods = "CTRL",
		mouse_reporting = true,
		action = wezterm.action.Nop,
	},
}

return config
