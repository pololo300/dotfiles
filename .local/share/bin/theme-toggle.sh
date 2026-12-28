#!/usr/bin/env bash
# theme-toggle.sh - switch the whole desktop between light and dark mode.
#
#   theme-toggle.sh            toggle
#   theme-toggle.sh light      force light
#   theme-toggle.sh dark       force dark
#   theme-toggle.sh status     print the waybar icon for the current mode
#   theme-toggle.sh tint       re-tint the bar from the current wallpaper
#
# Applies, in one go:
#   kitty / tmux / nvim / zathura  -> via ~/.config/kitty/theme-switch.sh
#   waybar                         -> palette swapped, bar reloaded live
#   hyprpaper                      -> wallpaper, now and at next login
#   rofi, dunst                    -> palette
#   GTK 3 + GTK 4                  -> theme, icon theme, colour scheme, gtk.css
#   Qt (qt6ct)                     -> colour scheme, icon theme (apps opened afterwards)
#   yazi                           -> follows the terminal background by itself
#
# Theme assets live in ~/.config/theme/<mode>/{meta,waybar.css,gtk.css,qt.colors,rofi.rasi,dunst.conf}

set -uo pipefail

# waybar (or any launcher) may exec us with a minimal environment
: "${HOME:=$(getent passwd "$(id -u)" | cut -d: -f6)}"
export HOME

conf="${XDG_CONFIG_HOME:-$HOME/.config}"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
THEME_DIR="$conf/theme"
STATE="$state_dir/theme-mode"
WAYBAR_DIR="$conf/waybar"
GTK3="$conf/gtk-3.0"
GTK4="$conf/gtk-4.0"
QT_DIR="$conf/qt6ct"
KITTY_SCRIPT="$conf/kitty/theme-switch.sh"

# Moon when dark, sun when light (Nerd Font f0594 / f0599).
# Emitted as raw UTF-8 bytes so the result does not depend on the locale:
# bash's $'\uXXXX' degrades to literal text when LANG is unset (e.g. under
# a minimal exec environment).
ICON_DARK=$(printf '\363\260\226\224')
ICON_LIGHT=$(printf '\363\260\226\231')

current() { [ -r "$STATE" ] && cat "$STATE" || echo dark; }

set_ini() { # <file> <key> <value>
	local f=$1 k=$2 v=$3
	[ -f "$f" ] || return 0
	if grep -qE "^[[:space:]]*${k}[[:space:]]*=" "$f"; then
		sed -i -E "s|^[[:space:]]*${k}[[:space:]]*=.*|${k}=${v}|" "$f"
	else
		sed -i -e "/^\[Settings\]/a ${k}=${v}" "$f"
	fi
}

# --- wallpaper derived bar background ---------------------------------------
# The bar background is mixed from the current wallpaper colour so it follows
# the wallpaper instead of being a flat black/white. Kept as a subtle tint:
# "dark" mixes 20% wallpaper into a soft near-black, "light" mixes 12% into a
# warm off-white - so neither mode is pure black or pure white.
wallpaper_path() {
	local f="$conf/hypr/hyprpaper.conf" p=""
	[ -r "$f" ] || return 1
	p=$(sed -nE 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' "$f" | head -1)
	[ -z "$p" ] && return 1
	printf '%s\n' "$p"
}

wallpaper_tint() { # <mode> -> #rrggbb on stdout, nothing on failure
	local mode=$1 wall rgb r g b br bg bb pct
	command -v magick >/dev/null 2>&1 || return 0
	wall=$(wallpaper_path) || return 0
	[ -r "$wall" ] || return 0
	rgb=$(magick "$wall" -resize 1x1! \
		-format '%[fx:int(255*p{0,0}.r)],%[fx:int(255*p{0,0}.g)],%[fx:int(255*p{0,0}.b)]' info: 2>/dev/null) || return 0
	[ -n "$rgb" ] || return 0
	IFS=, read -r r g b <<<"$rgb"
	case "$r$g$b" in *[!0-9]*|"") return 0 ;; esac
	if [ "$mode" = dark ]; then
		br=27 bg=27 bb=27 pct=20
	else
		br=232 bg=230 bb=228 pct=12
	fi
	printf '#%02x%02x%02x\n' \
		$(((br * (100 - pct) + r * pct) / 100)) \
		$(((bg * (100 - pct) + g * pct) / 100)) \
		$(((bb * (100 - pct) + b * pct) / 100))
}

# --- wallpaper ---------------------------------------------------------------
# Switches the hyprpaper wallpaper live and rewrites hyprpaper.conf so the same
# wallpaper is used on next login (hyprpaper has no IPC for "reload config").
set_wallpaper() { # <path>
	local wall=$1 mons m c
	[ -n "$wall" ] && [ -r "$wall" ] || return 0
	command -v hyprctl >/dev/null 2>&1 || return 0

	# only real outputs - `hyprctl monitors -j` also contains workspace names
	mons=$(hyprctl monitors 2>/dev/null | awk '/^Monitor /{print $2}')
	[ -z "$mons" ] && return 0

	for m in $mons; do
		hyprctl hyprpaper wallpaper "${m},${wall}" >/dev/null 2>&1 || true
	done

	# persist for the next login (hyprpaper >= 0.8 format, empty monitor = all)
	c="$conf/hypr/hyprpaper.conf"
	if [ -w "$conf/hypr" ]; then
		{
			printf 'splash = false\n\n'
			printf 'wallpaper {\n    monitor =\n    path = %s\n    fit_mode = cover\n}\n' "$wall"
		} >"$c"
	fi
}

waybar_palette() { # <mode>
	local mode=$1 dir="$THEME_DIR/$1" tint
	[ -d "$WAYBAR_DIR" ] || return 0
	cp -f "$dir/waybar.css" "$WAYBAR_DIR/colors.css"
	tint=$(wallpaper_tint "$mode")
	if [ -n "$tint" ]; then
		sed -i -E "s|^@define-color wb_bg .*|@define-color wb_bg ${tint};|" "$WAYBAR_DIR/colors.css"
	fi
	# CSS reload, plus re-exec of the custom/theme module so the icon flips
	pkill -SIGUSR2 -x waybar 2>/dev/null || true
	pkill -SIGRTMIN+12 -x waybar 2>/dev/null || true
}

apply() {
	local mode=$1 dir="$THEME_DIR/$1"
	if [ ! -d "$dir" ]; then
		echo "theme-toggle: missing theme dir: $dir" >&2
		return 1
	fi

	# per-theme values (with safe defaults)
	local gtk_theme="" icon_theme="" prefer_dark=1 color_scheme=prefer-dark gtk4_css_symlink="" wallpaper=""
	# shellcheck disable=SC1090
	. "$dir/meta"

	# --- terminals / editors -------------------------------------------------
	if [ -x "$KITTY_SCRIPT" ]; then
		"$KITTY_SCRIPT" "$mode" >/dev/null 2>&1 || true
	fi

	# --- wallpaper -----------------------------------------------------------
	set_wallpaper "$wallpaper"

	# --- GTK -----------------------------------------------------------------
	local d
	for d in "$GTK3" "$GTK4"; do
		[ -d "$d" ] || continue
		# gtk.css may be a symlink into /usr/share/themes - never write through it.
		# For themes that ship it as a symlink (the current dark setup) restore the
		# link instead of copying, so dark mode stays byte-identical to before.
		rm -f "$d/gtk.css"
		if [ "$d" = "$GTK4" ] && [ -n "${gtk4_css_symlink:-}" ]; then
			ln -s "$gtk4_css_symlink" "$d/gtk.css"
		else
			cp -f "$dir/gtk.css" "$d/gtk.css"
		fi
		set_ini "$d/settings.ini" gtk-theme-name "$gtk_theme"
		set_ini "$d/settings.ini" gtk-icon-theme-name "$icon_theme"
		set_ini "$d/settings.ini" gtk-application-prefer-dark-theme "$prefer_dark"
	done
	gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" 2>/dev/null || true
	gsettings set org.gnome.desktop.interface icon-theme "$icon_theme" 2>/dev/null || true
	gsettings set org.gnome.desktop.interface color-scheme "$color_scheme" 2>/dev/null || true

	# --- Qt ------------------------------------------------------------------
	[ -d "$QT_DIR/colors" ] && cp -f "$dir/qt.colors" "$QT_DIR/colors/caelestia.colors"
	set_ini "$QT_DIR/qt6ct.conf" icon_theme "$icon_theme"

	# --- rofi / dunst --------------------------------------------------------
	[ -d "$conf/rofi/colors" ] && cp -f "$dir/rofi.rasi" "$conf/rofi/colors/current.rasi"
	if [ -d "$conf/dunst" ]; then
		mkdir -p "$conf/dunst/dunstrc.d"
		cp -f "$dir/dunst.conf" "$conf/dunst/dunstrc.d/50-theme.conf"
		dunstctl reload >/dev/null 2>&1 || true
	fi

	# Save state BEFORE touching waybar: reloading waybar can terminate this
	# process (see the detach note below), and the new custom/theme module reads
	# this file, so it must already be correct.
	mkdir -p "$state_dir"
	printf '%s\n' "$mode" >"$STATE"

	# --- waybar --------------------------------------------------------------
	# Must stay last: this reloads waybar, which may kill us.
	waybar_palette "$mode"
}

# When triggered from waybar's on-click we run as a CHILD of waybar. Applying a
# theme ends by reloading waybar, which tears down its children - that killed
# this script halfway through (palette changed, GTK/Qt/state never applied).
# Re-exec in our own session so the reload cannot take us down.
case "${1:-toggle}" in
toggle | light | dark | tint)
	if [ "${THEME_TOGGLE_DETACHED:-0}" != 1 ] && command -v setsid >/dev/null 2>&1; then
		export THEME_TOGGLE_DETACHED=1
		exec setsid -f "$0" "$@"
	fi
	;;
esac

case "${1:-toggle}" in
toggle)
	if [ "$(current)" = light ]; then apply dark; else apply light; fi
	;;
light | dark)
	apply "$1"
	;;
tint)
	# re-read the wallpaper and re-tint the bar without changing mode
	waybar_palette "$(current)"
	;;
status)
	if [ "$(current)" = light ]; then printf '%s\n' "$ICON_LIGHT"; else printf '%s\n' "$ICON_DARK"; fi
	;;
*)
	echo "usage: $(basename "$0") [toggle|light|dark|tint|status]" >&2
	exit 1
	;;
esac
