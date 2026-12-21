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
                type = "bool",
                var = "lg_crack_sound",
                label = "Play Crack Sound",
                default = 1,
                desc = "Play a glass-shatter sound once when Ghost is broken during gameplay (does not play when loading an already-detected save)."
            },
            {
                type = "bool",
                var = "lg_crack_preview",
                label = "Always Show (Preview)",
                default = 0,
                desc = "Always show the crack overlay even before detection so you can tune alignment."
            },

            { type = "header", label = "Alignment (cam_user.cfg)" },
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
            }
        }
    })
end
