# Screenshotter

A macOS menu bar app. One click, or one shortcut, puts a screenshot of the display
the mouse is on into the clipboard, with the camera sound.

## Install

Download [Screenshotter.zip](https://downloads-myshiptown-com.hel1.your-objectstorage.com/Screenshotter/Screenshotter.zip),
unzip it and drag Screenshotter.app into Applications. It is signed ad hoc, not notarised, so
the first time macOS refuses to open it: right-click the app, choose Open, then Open again. Or
from Terminal:

```bash
xattr -dr com.apple.quarantine /Applications/Screenshotter.app
```

Or build it yourself from source:

```bash
git clone https://github.com/CodingCab/screenshotter.git && cd screenshotter && ./install.sh
```

Needs macOS 13 or newer and the Xcode command line tools. The script offers to install
them if they are missing. On first run macOS asks for Screen Recording permission.

## Use

| Action | Result |
|---|---|
| Click the camera icon | Screenshot of the display under the mouse, copied to the clipboard |
| Press the shortcut (default ⌃⌥⌘S) | Same |
| Right-click the camera icon | Menu: Take Screenshot, Set Shortcut…, Start at Login, Quit |

Set Shortcut… opens a small window: press the keys you want, then Save. A shortcut
macOS or another app already owns is refused with a red message. Clear removes the
shortcut; the click still works.

Start at Login is on after the first install and can be switched off from the menu.

## Update

Pull the latest source and run `./install.sh` again. It replaces the installed app and
restarts it; your shortcut and settings are kept.
