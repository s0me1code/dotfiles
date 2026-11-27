function android-emulator
    set -x ANDROID_HOME "$HOME/Android/Sdk"
    set -x ANDROID_SDK_ROOT "$HOME/Android/Sdk"

    # tmux.service (continuum) hardcodes DISPLAY=:0 (SDDM/login Xorg). That socket
    # exists but is not authorized for this session, so Qt aborts with:
    #   Authorization required, but no authorization protocol specified
    # Hyprland's Xwayland is :1 — always prefer it when Wayland is up.
    set -l runtime $XDG_RUNTIME_DIR
    if test -z "$runtime"
        set runtime /run/user/(id -u)
    end
    if not set -q WAYLAND_DISPLAY
        for w in $runtime/wayland-*
            if test -S $w
                set -x WAYLAND_DISPLAY (basename $w)
                break
            end
        end
    end

    if test -n "$WAYLAND_DISPLAY"; and test -S /tmp/.X11-unix/X1
        set -x DISPLAY :1
    else if test -z "$DISPLAY"
        or not test -S /tmp/.X11-unix/X(string replace -r '^:' '' -- $DISPLAY)
        if test -S /tmp/.X11-unix/X1
            set -x DISPLAY :1
        else if test -S /tmp/.X11-unix/X0
            set -x DISPLAY :0
        end
    end

    # Emulator ships its own Qt; force xcb against Xwayland (not wayland plugin).
    set -x QT_QPA_PLATFORM xcb

    fish_add_path "$ANDROID_SDK_ROOT/emulator" "$ANDROID_SDK_ROOT/platform-tools"
    "$ANDROID_SDK_ROOT/emulator/emulator" -avd Medium_Phone_API_36.1 -no-snapshot-load $argv
end
