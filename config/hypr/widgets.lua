-- Load after hyprland-gui; does not change Waybar.
hl.layer_rule({ name = "ikaros-widgets-blur", match = { namespace = "^ikaros-.*$" }, blur = true })
hl.bind("SUPER + D", hl.dsp.exec_cmd("quickshell -p ~/.config/quickshell/ikaros ipc call dashboard toggle"))
hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("quickshell -p ~/.config/quickshell/ikaros ipc call dashboard desktop"))
