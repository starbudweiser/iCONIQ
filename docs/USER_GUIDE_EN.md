# iCONIQ user guide

iCONIQ is a personal icon library for the Mac, inspired by IconJar (not affiliated with its authors). This guide describes version 1.1.9.

![The iCONIQ window with demo icons](img/biblio-en.png)

## Install

1. Download the [latest release](https://github.com/starbudweiser/iCONIQ/releases/latest).
2. Unzip it and move **iCONIQ.app** to Applications.

You need macOS 14 Sonoma or later. The interface follows the Mac's language: English, French, Spanish or Italian (English otherwise).

## Import icons

The **Import** button offers three choices. You can also drop items on the window.

| Choice | What happens |
| --- | --- |
| IconJar library or jar (⌘I) | Everything lands in an iCONJAR group, with tags and favorites. |
| Icon folder (⇧⌘I) | Each subfolder becomes a collection. |
| SVG, PNG, ICNS… files | They go to the open collection, otherwise to "Imported files". |

iCONIQ copies the files into its library and leaves the originals alone.

## Search and organize

- The sidebar holds All icons, Favorites, Recently used, MiCONE, your groups and collections, then the portals.
- Search looks at names and tags and ignores accents.
- At the bottom of the window: thumbnail background, sort order (name, date added, size) and zoom.
- ⌘N creates a collection. The + button next to Library also creates groups and separators.
- Drag groups, collections and separators to reorder them.
- Drag icons onto a collection to move them there, or right-click and choose "Move to".

To select several icons: ⌘-click, ⇧-click, drag a rectangle or press ⌘A. Escape deselects.

## Use an icon

![The detail panel](img/detail-en.png)

- Double-click or ⌘C copies the icon.
- Drag it to Finder or another app.
- The detail panel (⌥⌘I) lets you rename it, tag it (comma-separated, then Return), mark it as a favorite, export it to PNG (64 to 1024 px), copy its SVG code or show it in Finder.

## Delete

Deleting is permanent: the file leaves the iCONIQ library. The Delete key asks for confirmation. The trash button, the context menu and deleting a collection or group act at once, files included.

## Portals

![A demo page open in a portal, with the detected icons](img/portail-en.png)

Seven sites are preset (SVG Repo, Iconify, Lucide, Phosphor, Tabler Icons, Flaticon, Icons8). The + button adds another, with an optional search address where `{q}` stands for the search word. Right-click a portal to edit or delete it.

- **Detect** lists the icons on the page. Tick the ones you want, pick the collection, then **Add**.
- The **crosshair** turns on capture mode: one click on an icon adds it.
- An image or ZIP downloaded from the portal is imported directly.

Check the icons' license on the site before using them.

## MiCONE link

Every icon exported by MiCONE arrives in the "MiCONE" collection, a landing spot before filing. An icon you move stays where you put it, and exporting it again updates it in place, keeping its favorite mark and tags.

## AI control

![Settings, AI control tab](img/ia-en.png)

1. Settings › AI control: tick **Allow AI control**.
2. Click **Connect** next to your AI (Claude Code, Claude Desktop, Cursor, Codex, Gemini CLI) or copy the command, then restart the AI.
3. Allow it on its first call.

The agent can make an app icon and its folder icon, set it on the folder and file both in the collection you confirm. You can choose default collections, filing rules, the folder colour and whether the replaced icon is backed up. System folders, Applications, app bundles and disk roots are refused.

The server works while iCONIQ is closed. It deletes no icon from the library and sends nothing over the Internet; your AI follows its own privacy rules.

## Updates and troubleshooting

- Updates install automatically by default. To check by hand: iCONIQ menu › Check for Updates.
- Wrong previews: Settings › General › Clear the preview cache.
- Backup: copy `~/Library/Application Support/iCONIQ/` while iCONIQ is closed.
- No icon detected on a portal: scroll the page and detect again, or use capture mode.

## Help and license

Questions and bugs: [GitHub Issues](https://github.com/starbudweiser/iCONIQ/issues). MIT License, © 2026 Starbudweiser. Provided as is, without warranty. The app is free; you can [support the project](https://github.com/sponsors/starbudweiser).
