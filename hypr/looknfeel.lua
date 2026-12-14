-- Modern, visually appealing, glassmorphic, and snappy Omarchy look'n'feel.
-- Theme colors (borders, groupbars, and theme-defined shadow colors) are
-- intentionally left untouched so the active system-wide Omarchy theme
-- continues to apply seamlessly.

-- =============================================================================
-- General, Gaps, Groupbars & Snapping
-- =============================================================================
hl.config({
  general = {
    gaps_in = 1,
    gaps_out = 2,
    border_size = 1,
    layout = "scrolling",
    resize_on_border = true,
    extend_border_grab_area = 12,
    hover_icon_on_border = true,
    no_focus_fallback = true,

    -- Magnetic snapping when dragging floating windows.
    snap = {
      enabled = true,
      window_gap = 10,
      monitor_gap = 10,
      respect_gaps = true,
    },
  },

  dwindle = {
    preserve_split = true,
    smart_resizing = true,
  },

  scrolling = {
    column_width = 0.65,
  },

  layout = {
    single_window_aspect_ratio = { 16, 10 },
  },

  cursor = {
    inactive_timeout = 5,
  },

  group = {
    groupbar = {
      indicator_height = 2,
      gaps_in = 6,
      gradient_rounding = 8,
    },
  },

  binds = {
    scroll_event_delay = 0,
  },

  misc = {
    -- Smooth animations when resizing or dragging windows with the mouse.
    animate_manual_resizes = true,
    animate_mouse_windowdragging = true,
  },
})

-- =============================================================================
-- Cursor Theme: Bibata Modern Ice
-- =============================================================================
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "24")
o.exec_on_start("hyprctl setcursor Bibata-Modern-Ice 24")

-- =============================================================================
-- Decoration: Clean Glassmorphism, Deep Shadows & Squircle Corners
-- =============================================================================
hl.config({
  decoration = {
    -- Smooth squircle-style corners.
    -- rounding = 12,
    -- rounding_power = 3.0,

    -- Keep inactive windows clean rather than muddy; focus is conveyed via
    -- border highlight + subtle inactive translucency.
    dim_inactive = false,

    shadow = {
      enabled = true,
      range = 24,
      render_power = 3,
      offset = { 0, 6 },
      scale = 0.98,
      -- Shadow colors are omitted so theme-defined shadow colors still apply.
    },

    blur = {
      enabled = true,
      size = 7,
      passes = 4,
      new_optimizations = true,
      xray = false,
      ignore_opacity = true,
      noise = 0.012,
      contrast = 1.0,
      brightness = 0.82,
      vibrancy = 0.35,
      vibrancy_darkness = 0.35,
      popups = true,
      popups_ignorealpha = 0.2,
      special = false,
    },
  },
})

-- Keep active normal apps 100% crisp and readable while gently frosting
-- inactive windows; keep browsers/media opaque; give terminals true glass.
o.window(".*", { opacity = "1.0 0.92" })
o.window(o.chromium_browsers, { opacity = "1.0 1.0" })
o.window("(firefox|zen|mpv|vlc|imv|omaview)", { opacity = "1.0 1.0" })
o.transparent_window({ tag = "terminal" }, "0.86 0.78")
-- Kitty handles its own 0.86 background_opacity so text/cursor stay 100% crisp.
o.window("kitty", { opacity = "0.92" })
o.transparent_window({ tag = "transparent-window" }, "0.88 0.80")
o.window({ fullscreen = true }, { opacity = "1.0 1.0" })

-- Frosted glass blur for Omarchy shell layers (bar, menus, notifications, OSD).
hl.layer_rule({
  match = {
    namespace = "^(omarchy-bar|omarchy-menu|omarchy-notifications|omarchy-osd|omarchy-polkit|omarchy-reminders|omarchy-clipboard|omarchy-emojis|omarchy-image-selector|omarchy-keyboard-panel|omarchy-network-qr)$",
  },
  blur = true,
  ignore_alpha = 0.3,
})

-- =============================================================================
-- Snappy, Jitter-Free Animations
-- =============================================================================
hl.config({
  animations = {
    enabled = true,
  },
})

-- Smooth exponential ease-out curves: instant launch, silky settle, no bounce jitter.
hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("snappy", { type = "bezier", points = { { 0.08, 0.95 }, { 0.15, 1.0 } } })

hl.animation({ leaf = "global", enabled = true, speed = 3.0, bezier = "easeOutExpo" })
hl.animation({ leaf = "windows", enabled = true, speed = 1.9, bezier = "easeOutExpo", style = "popin 88%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.0, bezier = "easeOutExpo", style = "popin 88%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.4, bezier = "snappy", style = "popin 86%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 1.8, bezier = "easeOutExpo" })

hl.animation({ leaf = "border", enabled = true, speed = 2.2, bezier = "easeOutExpo" })
hl.animation({ leaf = "fade", enabled = true, speed = 1.6, bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.4, bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.1, bezier = "easeOutQuint" })

hl.animation({ leaf = "layers", enabled = true, speed = 1.5, bezier = "easeOutQuint", style = "popin 95%" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 1.5, bezier = "easeOutQuint", style = "popin 95%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.1, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.2, bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.0, bezier = "easeOutQuint" })

hl.animation({ leaf = "workspaces", enabled = true, speed = 2.2, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.2, bezier = "easeOutExpo", style = "slidevert" })

-- Keep monitorAdded disabled so hotplug/startup doesn't zoom over the boot splash.
hl.animation({ leaf = "monitorAdded", enabled = false })
