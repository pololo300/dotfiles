# dotfiles-ish

Personal configs + little scripts. Kinda messy, but it's how I keep my setup
synced between machines. Most importantly, my nvim config.

- `.zshrc` is the Mac one, `.zshrc.linux` the Arch laptop one (copy it to `~/.zshrc`)
- `.config`, `.tmux*` and `.local/share/bin` go to the same place under `~`
- `scripts/` goes to `~/code/scripts`
- `theme-toggle.sh` (moon/sun in waybar) switches light/dark everywhere; the
  colours of each mode are in `.config/theme/{dark,light}`
- Hyprland uses the Lua config (`hyprland.lua` + `modules/`)
- `scripts/backup.sh` makes an encrypted backup of the important files
