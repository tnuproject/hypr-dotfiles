# hypr-dotfiles

![Hyprland on FreeTNU with these dotfiles](docs/freetnu.png)

Hyprland dotfiles for [FreeTNU](https://github.com/tnuproject/freetnu), with an
installer that also works on Arch and Fedora.

```sh
curl -fsSL https://raw.githubusercontent.com/tnuproject/hypr-dotfiles/main/install.sh | sh
```

It installs the packages (with sudo), clones this repository into
`~/.local/share/hypr-dotfiles` and copies the configuration to `~/.config`.
What was there moves to `~/.local/share/hypr-dotfiles-backup`. Options go after
`| sh -s --`:

| Option | |
|---|---|
| `--no-packages` | only the configuration |
| `--shell` | zsh with this repository's `.zshrc` as the login shell |
| `--keyboard it` | keyboard layout; otherwise the system's |
| `--update` | fetch the newest version and install it again |
| `--uninstall` | put back what was there before |

Your own settings go in `~/.config/hypr/local.conf`, which is read last and
which updates leave alone.

## Keys

| | |
|---|---|
| Super+Return | terminal (kitty) |
| Super+D, Super+R | applications, commands (rofi) |
| Super+B, Super+E | browser, files |
| Super+Q, Super+F, Super+T | close, full screen, float |
| Super+H J K L | move the focus |
| Super+1…0, with Shift | go to a workspace, send the window there |
| Print, Super+Print, Super+Shift+Print | screenshot of the screen, the window, a region |
| Super+I | next wallpaper |
| Super+N | notifications |
| Super+W | lock, log out, restart, shut down |
| Super+Shift+M | leave Hyprland |

## Credits

This is a fork of **[Mojtaba-abd/dotfiles](https://github.com/Mojtaba-abd/dotfiles)**
by [Mojtaba-abd](https://github.com/Mojtaba-abd): the look and the configuration
are theirs. They build on the Hyprland, waybar and eww configuration of
[BinaryHarbinger](https://github.com/BinaryHarbinger) and the rofi themes of
[adi1090x](https://github.com/adi1090x/rofi), as the headers of the files say.

Changed here: the installer, the helper scripts in `.config/hypr/scripts`
(wallpaper, volume, screenshots, session menu, updates), paths that named one
user's home, and autostart entries for programs of the author's own computer.

The original repository has no licence file, so all rights to its files stay
with their authors. `install.sh` and the scripts added here are BSD-2-Clause.
If you are one of the authors and want something changed or removed, open an
issue.
