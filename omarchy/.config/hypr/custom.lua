-- Personal Hyprland overrides, kept in one file so the stock Omarchy files
-- (monitors, input, bindings, looknfeel, autostart) stay untouched.
-- Loaded from hyprland.lua with require("hypr.custom"), before the toggles so
-- `omarchy toggle` flags still win. `omarchy refresh hyprland` does not touch
-- this file, but it resets hyprland.lua: re-add the require line afterwards.

-- Monitor: fixed scale 1 on any display (Quattro default is "auto").
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Plain look (base): minimal gaps, thin border, barely rounded corners.
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 0,
		border_size = 1,
	},
	decoration = {
		rounding = 2,
	},
})

-- Subtle look, on top of the plain one: roomier gaps, rounder corners,
-- focused-window glow, dimmed unfocused windows and an animated workspace
-- switch. SUPER+CTRL+G turns it off and on: off creates the `evil-plain-look`
-- flag (`omarchy toggle evil-plain-look`) and reloads Hyprland, so only the
-- plain look above and Omarchy's defaults apply. No flag = subtle look on.
local plain_look_flag = io.open(os.getenv("HOME") .. "/.local/state/omarchy/toggles/evil-plain-look")
local plain_look = plain_look_flag ~= nil
if plain_look_flag then
	plain_look_flag:close()
end

local glow_alpha = "55" -- 00-ff: glow opacity (the browser glow below uses it too)
local glow -- the theme glow; set below only when the subtle look is on

if not plain_look then
	-- The glow reuses the theme's active border (gradients included) at lower
	-- opacity, so it follows `omarchy theme set`, which reloads Hyprland.
	-- Border colors come back as "0xAARRGGBB" strings.
	local border = hl.get_config("general.col.active_border")
	glow = { angle = border.angle, colors = {} }
	for i, c in ipairs(border.colors) do
		glow.colors[i] = c:gsub("^0x%x%x", "0x" .. glow_alpha)
	end

	hl.config({
		general = {
			gaps_in = 4,
			gaps_out = 4,
		},
		decoration = {
			rounding = 8,
			-- Corner curve shape. 2 = plain circular arc, 4 = "squircle" (macOS-like)
			-- where the straight edge eases into the curve; 3 sits in between.
			-- 1 = cut (triangular) corner. Range 1-10, higher = smoother.
			rounding_power = 3,
			-- Slightly darken unfocused windows so the focused one stands out without
			-- extra glow. 0.0 = no dim, 1.0 = black; 0.05-0.15 stays subtle, above
			-- 0.2 gets tiring. Set dim_inactive = false to turn it off.
			dim_inactive = true,
			dim_strength = 0.05,
			shadow = {
				enabled = true,
				range = 7, -- glow size in px
				render_power = 3, -- 1-4: lower = softer, wider falloff
				color = glow,
				color_inactive = "rgba(00000000)", -- no glow on unfocused windows
			},
		},
	})

	-- Workspace switch transition (Omarchy ships it disabled, so switching is instant).
	-- speed: animation length in tenths of a second, higher = slower (3 = 300ms).
	-- style: "slidefade N%" slides N% of the screen while fading; raise N for more
	-- motion, use "fade" for the calmest option, "slide" for a full-width slide, or
	-- "slidevert"/"slidefadevert N%" to move vertically. enabled = false restores
	-- instant switching. `omarchy toggle` for animations still overrides this.
	hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "easeOutQuint", style = "slidefade 15%" })
end

-- The reload re-registers this bind, so the message always names the next state.
o.bind(
	"SUPER + CTRL + G",
	"Toggle subtle look",
	"omarchy-toggle evil-plain-look && hyprctl reload && "
		.. o.notify(plain_look and "Subtle look on" or "Subtle look off")
)

-- Every window fully opaque, active and inactive.
o.window(".*", { opacity = "1 1" })

-- Browser identity: each browser gets its own border color so they are easy to
-- tell apart side by side. Focused = full color, unfocused = same color muted.
-- Colors are Catppuccin Mocha (the theme's own blue is left to every other
-- window). The glow keeps the theme color: Hyprland has no per-window shadow
-- color. The class must match the whole window class (see `hyprctl clients`),
-- so web apps and other windows of these browsers keep the normal border.
local browser_borders = {
	["brave-browser"] = "a6e3a1", -- Brave: green
	["brave-origin"] = "cba6f7", -- Brave Origin: mauve
	["chromium"] = "fab387", -- Chromium: peach
}
local browser_border_size = 2 -- px; the global border is 1, too thin to notice a color
local browser_inactive_alpha = "66" -- 00-ff: how visible the unfocused color is
for class, color in pairs(browser_borders) do
	o.window({ class = class, focus = true }, {
		border_size = browser_border_size,
		border_color = "rgb(" .. color .. ")",
	})
	o.window({ class = class, focus = false }, {
		border_size = browser_border_size,
		border_color = "rgba(" .. color .. browser_inactive_alpha .. ")",
	})
end

-- Browser glow: Hyprland has no per-window shadow color, but only the focused
-- window glows (color_inactive is transparent), so the one global glow color is
-- switched to the browser's color on every focus change. hl.config only runs
-- when the color actually changes, so moving between other windows costs
-- nothing. Delete this block to go back to the theme glow on every window.
-- ponytail: after a reload with a browser focused, the glow stays the theme
-- color until focus moves once.
if not plain_look then
	local applied = nil -- browser color in use; nil = theme glow
	hl.on("window.active", function(window)
		local color = window and browser_borders[window.class]
		if color == applied then
			return
		end
		applied = color
		hl.config({
			decoration = {
				shadow = { color = color and ("rgba(" .. color .. glow_alpha .. ")") or glow },
			},
		})
	end)
end

-- Apps.
o.bind("SUPER + N", "Brave Origin (incognito)", { launch = "brave-origin --incognito --ozone-platform-hint=auto" })
o.bind("SUPER + ALT + N", "Brave Origin", { launch = "brave-origin --ozone-platform-hint=auto" })
o.bind("SUPER + E", "File manager (cwd)", { omarchy = "nautilus-cwd" })

-- Nightlight with personal temperatures (5000K on / 6000K off).
hl.unbind("SUPER + CTRL + N")
o.bind("SUPER + CTRL + N", "Toggle nightlight", "~/.config/hypr/evil-toggle-nightlight")

-- Power panel from the evil.power clone (the stock widget hides without a battery).
hl.unbind("SUPER + CTRL + P")
o.bind("SUPER + CTRL + P", "Power", "omarchy-shell shell toggle evil.power")

-- Dictation push-to-talk on Pause instead of F9, so F9 reaches apps.
-- Only active once voxtype is installed (omarchy voxtype install).
if o.cmd_present("voxtype") then
	hl.unbind("F9")
	o.bind("Pause", "Start dictation (push-to-talk)", "voxtype record start")
	o.bind("Pause", "Stop dictation (push-to-talk)", "voxtype record stop", { release = true })
end

-- Vim-style tiling navigation (mirrors SUPER+arrows). Displaced defaults move to SUPER+ALT.
hl.unbind("SUPER + J")
hl.unbind("SUPER + K")
hl.unbind("SUPER + L")
hl.unbind("SUPER + ALT + K")

o.bind("SUPER + H", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.bind("SUPER + J", "Focus on below window", hl.dsp.focus({ direction = "d" }))
o.bind("SUPER + K", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.bind("SUPER + L", "Focus on right window", hl.dsp.focus({ direction = "r" }))

o.bind("SUPER + SHIFT + H", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SUPER + SHIFT + J", "Swap window down", hl.dsp.window.swap({ direction = "d" }))
o.bind("SUPER + SHIFT + K", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SUPER + SHIFT + L", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))

o.bind("SUPER + ALT + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + ALT + K", "Keybindings", "omarchy-menu-keybindings")
o.bind("SUPER + ALT + L", "Toggle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.bind("SUPER + SHIFT + ALT + K", "Tmux keybindings", "omarchy-menu-tmux-keybindings")
