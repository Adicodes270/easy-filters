# easy-filters

Adds a **Filter** button to the top bar of Files ([Folio](https://github.com/omacom/folio)), Omarchy's file manager, and of the Open and Save dialogs it shows for other apps.

![easy-filters in Files](preview.png)

- **Sort:** A to Z, Z to A, newest first, oldest first, or by type
- **Show only:** images, videos, music, documents or archives, and Everything to go back

## Install

```sh
omarchy plugin add https://github.com/Adicodes270/easy-filters.git --enable
```

It goes well with [easy-search](https://github.com/Adicodes270/easy-search), whose button sits beside it.

## Remove

```sh
omarchy plugin remove easy-filters
```

## Good to know

- Files remembers the sort you pick for each folder, as it does for its own sort button.
- Files has no Z to A order, so that one opens as a list of its own. You can open files and folders from it, but not rename, copy or delete them there. Pick any other sort, or go back, to return to the folder. It isn't offered in dialogs.
- Show only looks in the folder you're in. In a dialog it looks in the folders below it too.
- The button is hidden while Files is fullscreen. With Files split in two, it covers the back and forward buttons of the right side.

## Requirements

Omarchy with Files (Folio). It uses `hyprctl`, `wtype`, `jq`, `python3` and `xdg-open`, which come with Omarchy.

## How it works

Folio takes no commands from other programs, so the button is drawn over the focused Files window, and a choice presses Folio's own shortcuts (`Ctrl+S`, `/`, `Ctrl+L`, F5) for you. It checks before every press that Files has the keyboard. To know how a folder is sorted, it reads Folio's settings file and never writes it.

For Z to A it copies `folio/easy-filters` to `~/.local/share/folio/plugins` while enabled, and deletes that copy when disabled or removed. It never replaces or deletes a folder it didn't create.

`./test.sh` checks this in a temporary folder.

## License

[MIT](LICENSE)
