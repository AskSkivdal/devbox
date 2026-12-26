# Environment
You are running in a microsandbox as the unpriviliged user dev.

You are running on debian:bookworm.

## Installed as root
 - wget
 - jq
 - curl
 - git
 - nodejs

## Installed as user
 - rust
 - uv
 - pnpm


## Visual debugging with Xvfb

No desktop environment is required. The `xvfb`, `x11-utils`, `scrot`, `xdotool`, and Mesa software-rendering packages are installed.

If display `:99` is not already running, start Xvfb in the background:

```bash
Xvfb :99 -screen 0 1280x800x24 -nolisten tcp \
  >/tmp/opencode/xvfb.log 2>&1 &
```

Launch the app using X11 rather than Wayland:

```bash
env -u WAYLAND_DISPLAY DISPLAY=:99 <command>
```

Before capturing a screenshot, raise the app window; otherwise the capture may be black:

```bash
DISPLAY=:99 xdotool search --name '<Window name>' windowraise %@
DISPLAY=:99 scrot /workdir/screenshots/debug.png
```

Inspect the PNG with the file-reading tool. Use `xdotool` with `DISPLAY=:99` for mouse movement, clicks, and keyboard input. The native folder picker may additionally require an XDG desktop portal.