# Peek Strip

A thin "show desktop" strip for the end of a KDE Plasma 6 panel, like the sliver at the
right of the Windows 10/11 taskbar. It replaces the 32 px *Peek at Desktop* button with an
8 px strip and a divider line.

- **Click** to show the desktop, click again to bring your windows back.
- **Peek on hover** (optional): rest the pointer on the strip to see the desktop, move away
  and the windows return. Click while peeking to keep the desktop shown.
- **Drag a file** onto the strip to reach the desktop.
- **Width presets**: Hairline (4 px), Windows (8 px, default), Slim (12 px), Wide (20 px), or
  any custom width from 2 to 64 px. The divider line can be turned off.
- Fills the full panel height and follows your Plasma theme colours.

It uses the same KWin call as Plasma's own Peek at Desktop widget, so it doesn't need any
extra service or root access.

## Install

You need KDE Plasma 6 (tested on 6.8, Wayland). Nothing needs compiling.

```bash
git clone https://github.com/Kal-thor/peekstrip.git
cd peekstrip
./install.sh
```

Then right-click your panel → **Add or Manage Widgets** → **Peek Strip**, and drag it to the
end of the panel. You can remove Plasma's *Peek at Desktop* widget if you had it.

To update later: `git pull && ./install.sh`, then log out and back in (or run
`systemctl --user restart plasma-plasmashell`).

To uninstall: `./install.sh --remove`.

You can also download a `.plasmoid` file from the Releases page and use
**Add Widgets → Get New → Install Widget From Local File…**.

## Settings

Right-click the strip → **Configure Peek Strip…**

| Setting | Default |
|---|---|
| Width | Windows (8 px) |
| Divider line on the inner edge | On |
| Peek at the desktop while the pointer rests on the strip | Off |
| Peek delay | 500 ms |

## License

GPL-2.0-or-later. See [LICENSES/GPL-2.0-or-later.txt](LICENSES/GPL-2.0-or-later.txt).
