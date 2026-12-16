-- Pull in the wezterm API
local wezterm = require("wezterm")

local config = wezterm.config_builder()

function on_dark_mode(overrides)
	overrides.colors = {
		tab_bar = {
			background = "#161616",
			active_tab = {
				bg_color = "#ff7eb6",
				fg_color = "#161616",
			},
			inactive_tab = {
				bg_color = "#262626",
				fg_color = "#dde1e6",
			},
			new_tab = {
				bg_color = "#262626",
				fg_color = "#dde1e6",
			},
		},
	}
end

function on_light_mode(overrides)
	overrides.colors = {
		tab_bar = {
			background = "#ffffff",
			active_tab = {
				bg_color = "#ee5396",
				fg_color = "#ffffff",
			},
			inactive_tab = {
				bg_color = "#f2f4f8",
				fg_color = "#37474f",
			},
			new_tab = {
				bg_color = "#f2f4f8",
				fg_color = "#37474f",
			},
		},
	}
end

function scheme_for_appearance(appearance, overrides)
	if appearance:find("Dark") then
		on_dark_mode(overrides)
		return "oxocarbon-dark"
	else
		on_light_mode(overrides)
		return "oxocarbon-light"
	end
end

wezterm.on("window-config-reloaded", function(window, pane)
	local overrides = window:get_config_overrides() or {}
	local appearance = window:get_appearance()
	local scheme = scheme_for_appearance(appearance, overrides)
	if overrides.color_scheme ~= scheme then
		overrides.color_scheme = scheme
		window:set_config_overrides(overrides)
	end
end)

config.color_schemes = {
	["oxocarbon-dark"] = {
		foreground = "#dde1e6",
		background = "#161616",
		cursor_bg = "#dde1e6",
		cursor_fg = "#161616",
		cursor_border = "#dde1e6",
		selection_fg = "#f2f4f8",
		selection_bg = "#393939",
		ansi = {
			"#262626",
			"#ee5396",
			"#42be65",
			"#ffe97b",
			"#33b1ff",
			"#ff7eb6",
			"#3ddbd9",
			"#dde1e6",
		},
		brights = {
			"#525252",
			"#ee5396",
			"#42be65",
			"#ffe97b",
			"#78a9ff",
			"#be95ff",
			"#82cfff",
			"#ffffff",
		},
	},
	["oxocarbon-light"] = {
		foreground = "#37474f",
		background = "#ffffff",
		cursor_bg = "#37474f",
		cursor_fg = "#ffffff",
		cursor_border = "#37474f",
		selection_fg = "#161616",
		selection_bg = "#dde1e6",
		ansi = {
			"#37474f",
			"#ee5396",
			"#42be65",
			"#ffab91",
			"#0f62fe",
			"#673ab7",
			"#08bdba",
			"#f2f4f8",
		},
		brights = {
			"#525252",
			"#ff7eb6",
			"#42be65",
			"#ff6f00",
			"#78a9ff",
			"#be95ff",
			"#3ddbd9",
			"#ffffff",
		},
	},
}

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
config.window_background_opacity = 0.90

config.keys = {
	{
		key = "F",
		mods = "CTRL|SHIFT",
		action = wezterm.action.DisableDefaultAssignment,
	},
}

return config
