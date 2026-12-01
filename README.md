# dotfiles

![Sway Desktop](img/sc.png)

Minimal Debian Trixie Wayland configuration built around Sway and Waybar

## Stack

- **WM:** Sway
- **Bar & Launcher:** Waybar, `fuzzel`
- **Terminal:** `foot`
- **Utilities** `cliphist` + `wl-clipboard`, `grim` + `slurp`, `qimgv`, `swaybg`, `nmtui`
- **Display Manager:** SDDM with [`sddm-wired-theme`](https://github.com/faisalhsn/sddm-wired-theme/)

## Keybindings

| Shortcut | Action |
| :--- | :--- |
| `Super + Return` | Open terminal (`foot`) |
| `Super + d` | Application launcher (`fuzzel`) |
| `Super + c` | Clipboard history (`cliphist` + `fuzzel`) |
| `Print` | Fullscreen screenshot (saved to `~/Pictures` & copied to clipboard) |
| `Super + Shift + c` | Reload Sway config |
| `Super + Shift + e` | Exit Sway |

## Installation

Run this script:

```bash
git clone [https://github.com/faisalhsn/dotfiles.git](https://github.com/faisalhsn/dotfiles.git) ~/dotfiles
cd ~/dotfiles
./install.sh
```
