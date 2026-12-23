#!/bin/sh
# hypr-dotfiles: install these Hyprland dotfiles.
#
#   curl -fsSL https://raw.githubusercontent.com/tnuproject/hypr-dotfiles/main/install.sh | sh
#
# Options (after `| sh -s --` when piped):
#   --no-packages   only the configuration
#   --shell         zsh with the .zshrc of this repository, as the login shell
#   --keyboard L    keyboard layout, such as it or us,ara (default: the system's)
#   --update        fetch the newest version and install it again
#   --uninstall     put back what was there before
#   -y              do not ask
#
# What it replaces in ~/.config is kept in ~/.local/share/hypr-dotfiles-backup.
set -eu

REPO=${HYPR_DOTFILES_REPO:-https://github.com/tnuproject/hypr-dotfiles.git}
SRC=${HYPR_DOTFILES:-$HOME/.local/share/hypr-dotfiles}
BACKUP=$HOME/.local/share/hypr-dotfiles-backup
CONF=${XDG_CONFIG_HOME:-$HOME/.config}
PARTS="hypr waybar rofi kitty eww fastfetch"
packages=yes shell=no ask=yes action=install layout=

say() { printf '\033[1;35m::\033[0m %s\n' "$*"; }
die() { printf 'hypr-dotfiles: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

while [ $# -gt 0 ]; do
    case $1 in
        --no-packages) packages=no ;;
        --shell) shell=yes ;;
        --keyboard) [ $# -gt 1 ] || die "--keyboard needs a layout"; layout=$2; shift ;;
        --update) ask=no; packages=no ;;
        --uninstall) action=uninstall ;;
        -y|--yes) ask=no ;;
        -h|--help) sed -n '2,16s/^# \{0,1\}//p' "$0" 2>/dev/null || echo "see $REPO"; exit 0 ;;
        *) die "unknown option $1" ;;
    esac
    shift
done
[ "$(id -u)" != 0 ] || die "run this as your own user, not as root: it asks for sudo when it needs it"

if [ $action = uninstall ]; then
    for p in $PARTS; do
        [ -e "$BACKUP/.installed/$p" ] || continue
        rm -rf "${CONF:?}/$p"
        [ ! -e "$BACKUP/$p" ] || mv "$BACKUP/$p" "$CONF/$p"
        rm -f "$BACKUP/.installed/$p"
    done
    if [ -e "$BACKUP/.installed/zshrc" ]; then
        rm -f "$HOME/.zshrc" "$BACKUP/.installed/zshrc"
        [ ! -e "$BACKUP/.zshrc" ] || mv "$BACKUP/.zshrc" "$HOME/.zshrc"
    fi
    say "Removed. The packages stay; the copy of the repository is $SRC"
    exit 0
fi

# standard input is the script itself when it is piped: ask on the terminal
if [ $ask = yes ] && [ -r /dev/tty ] && (: < /dev/tty) 2>/dev/null; then
    echo "This installs Hyprland dotfiles for $(id -un): $PARTS in $CONF"
    [ $packages = no ] || echo "and the packages they use (with sudo)."
    printf 'Go on? [Y/n] '
    read -r a < /dev/tty
    case $a in n*|N*) exit 1 ;; esac
fi

# ------------------------------------------------------------------ packages
root() { if have sudo; then sudo "$@"; elif have doas; then doas "$@"; else die "sudo is needed to install packages"; fi; }
# install what exists of a list: names differ between releases
pick() {
    test_cmd=$1; shift; found=
    for p in "$@"; do if $test_cmd "$p" >/dev/null 2>&1; then found="$found $p"; else echo "   not available here, left out: $p"; fi; done
}
if [ $packages = yes ]; then
    if have tpkg; then
        say "Packages (tpkg)"
        root tpkg update
        have desktop-install || root tpkg install -y desktop-install
        # the session, the login screen and Hyprland itself
        [ -e /usr/share/wayland-sessions/plasma.desktop ] || root desktop-install install hyprland -y
        pick "tpkg show" bash gawk git hyprland waybar rofi kitty swww swaync grim slurp wl-clipboard playerctl brightnessctl jq fastfetch starship \
            wireplumber libnotify polkit-gnome blueman network-manager-applet thunar pavucontrol swaylock firefox font-jetbrains-mono-nerd font-awesome \
            papirus-icon-theme xdg-desktop-portal-wlr xdg-desktop-portal-gtk zsh fzf eza neovim
        # shellcheck disable=SC2086
        root tpkg install -y $found
    elif have pacman; then
        say "Packages (pacman)"
        pick "pacman -Si" bash gawk git hyprland waybar rofi-wayland kitty swww swaync grim slurp wl-clipboard cliphist playerctl brightnessctl jq fastfetch \
            starship wireplumber libnotify polkit-gnome blueman network-manager-applet thunar pavucontrol hyprlock hypridle hyprpicker firefox \
            ttf-jetbrains-mono-nerd otf-font-awesome papirus-icon-theme xdg-desktop-portal-hyprland zsh fzf eza neovim
        # shellcheck disable=SC2086
        root pacman -S --needed --noconfirm $found
        have eww || echo "   the widgets on the desktop need eww (AUR)"
    elif have dnf; then
        say "Packages (dnf)"
        root dnf install -y --skip-unavailable hyprland waybar rofi kitty swww SwayNotificationCenter grim slurp wl-clipboard cliphist playerctl brightnessctl \
            jq fastfetch wireplumber libnotify blueman network-manager-applet thunar pavucontrol hyprlock hypridle fontawesome-fonts papirus-icon-theme zsh fzf neovim gawk git
    else
        echo "   no package manager known here: install Hyprland, waybar, rofi, kitty, swww, swaync, grim, slurp, jq yourself"
    fi
fi
have git || die "git is needed"

# ------------------------------------------------------------------ files
if [ -d "$SRC/.git" ]; then say "Updating $SRC"; git -C "$SRC" pull -q --ff-only
else say "Cloning into $SRC"; mkdir -p "$(dirname "$SRC")"; git clone -q --depth 1 "$REPO" "$SRC"; fi

say "Configuration"
mkdir -p "$BACKUP/.installed" "$CONF"
if [ -f "$CONF/hypr/local.conf" ]; then cp "$CONF/hypr/local.conf" "$BACKUP/.local.conf"; fi
for p in $PARTS; do
    [ -d "$SRC/.config/$p" ] || continue
    # the first time only: later, what is there is ours
    if [ -e "$CONF/$p" ] && [ ! -e "$BACKUP/.installed/$p" ]; then rm -rf "${BACKUP:?}/$p"; mv "$CONF/$p" "$BACKUP/$p"; echo "   your $p is now $BACKUP/$p"; fi
    # ready next to it, then swapped: a running Hyprland writes a default
    # hyprland.conf the moment it finds none, so copy over that as well
    rm -rf "${CONF:?}/.$p.new"; cp -R "$SRC/.config/$p" "$CONF/.$p.new"
    rm -rf "${CONF:?}/$p"
    mkdir -p "$CONF/$p"; cp -R "$CONF/.$p.new/." "$CONF/$p/"; rm -rf "${CONF:?}/.$p.new"
    : > "$BACKUP/.installed/$p"
done
chmod +x "$CONF"/hypr/scripts/* "$CONF"/eww/scripts/* 2>/dev/null || true

if [ -z "$layout" ]; then
    # vconsole.conf: XKBLAYOUT=it, or KEYMAP=it
    layout=$(sed -n 's/^XKBLAYOUT=//p' /etc/vconsole.conf 2>/dev/null | tr -d '"' | head -n 1)
    [ -n "$layout" ] || layout=$(sed -n 's/^KEYMAP=//p' /etc/vconsole.conf 2>/dev/null | tr -d '"' | cut -c1-2 | head -n 1)
    [ -n "$layout" ] || layout=us
fi
if [ -f "$BACKUP/.local.conf" ]; then mv "$BACKUP/.local.conf" "$CONF/hypr/local.conf"
else cat > "$CONF/hypr/local.conf" <<END
# Your own settings: read last, never changed by the installer
input {
    kb_layout = $layout
}
# monitor = ,preferred,auto,1.25
END
fi

if [ $shell = yes ] && have zsh; then
    if [ -e "$HOME/.zshrc" ] && [ ! -e "$BACKUP/.installed/zshrc" ]; then mv "$HOME/.zshrc" "$BACKUP/.zshrc"; fi
    cp "$SRC/.zshrc" "$HOME/.zshrc"; : > "$BACKUP/.installed/zshrc"
    have chsh && { chsh -s "$(command -v zsh)" || echo "   the login shell stays as it is"; }
fi

say "Done. Log out and choose Hyprland on the login screen."
echo "   Super+Return terminal, Super+D applications, Super+B browser, Super+Q close, Super+W session menu"
