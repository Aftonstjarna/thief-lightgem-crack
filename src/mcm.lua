if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "lightgem_crack",
        title = "Lightgem Crack",
        subtitle = "Cracked lightgem overlay when Ghost is broken",
        items = {
            { type = "header", label = "Overlay Behavior (cam_user.cfg)" },
            {
                type = "bool",
                var = "lg_crack_enabled",
                label = "Enable Lightgem Crack",
                default = 1,
                desc = "Overlay a crack over the lightgem whenever Ghost is broken (DrAchDetected)."
            },
            {
                type = "int",
                var = "lg_crack_alpha",
                label = "Crack Opacity",
                default = 220,
                min = 25,
                max = 255,
                step = 5,
                desc = "Transparency of the crack overlay (25 = faint, 255 = fully opaque)."
            },
            {
                type = "bool",
                var = "lg_crack_preview",
                label = "Always Show (Preview)",
                default = 0,
                desc = "Always show the crack overlay even before detection so you can tune alignment and scale."
            },

            { type = "header", label = "Alignment & Scale (cam_user.cfg)" },
            {
                type = "int",
                var = "lg_crack_offset_x",
                label = "Horizontal Offset",
                default = 0,
                min = -100,
                max = 100,
                step = 1,
                suffix = " px",
                desc = "Horizontal adjustment in pixels from the default lightgem center."
            },
            {
                type = "int",
                var = "lg_crack_offset_y",
                label = "Vertical Offset",
                default = 0,
                min = -100,
                max = 100,
                step = 1,
                suffix = " px",
                desc = "Vertical adjustment in pixels from the default lightgem center."
            },
            {
                type = "int",
                var = "lg_crack_scale_x",
                label = "Horizontal Scale",
                default = 100,
                min = 25,
                max = 250,
                step = 5,
                suffix = "%",
                desc = "Width scale percentage relative to the lightgem HUD rect."
            },
            {
                type = "int",
                var = "lg_crack_scale_y",
                label = "Vertical Scale",
                default = 100,
                min = 25,
                max = 250,
                step = 5,
                suffix = "%",
                desc = "Height scale percentage relative to the lightgem HUD rect."
            }
        }
    })
end
