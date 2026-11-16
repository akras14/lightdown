# Lightdown

A minimal, native Markdown editor for macOS: an editor on the left and a live preview on the right. It started as a lean replacement for MacDown 3000, mainly to add zoom in and out.

![Lightdown in 20 seconds: zoom, live Mermaid, ⌘L to-dos, the outline and the dark theme](media/lightdown-demo.gif)

[Watch it as an MP4](media/lightdown-demo.mp4).

**[Lightdown-Test.md](Lightdown-Test.md)** shows everything Lightdown supports as a hands-on checklist. Open it in Lightdown and try each feature on the practice text.

## Features

**Editing**

![Editing: formatting, nested lists, to-dos and a pasted image, with the source on the left and the preview on the right](media/screenshots/editing.png)

- **Zoom.** ⌘= / ⌘- / ⌘0, or pinch on the trackpad. One zoom level covers the editor and the preview, and it's remembered between launches.
- **Formatting shortcuts.** ⌘B bold, ⌘I italic, ⇧⌘X strikethrough, ⌃` inline code, ⌘K link. Each one toggles, and applies to the word at the cursor when nothing is selected. ⌘K uses a copied URL as the link target.
- **Lists.** Return continues bullet, numbered and to-do lists; Return on an empty item moves it up a level or ends the list. Tab / ⇧Tab indent and outdent items with their sub-items, and numbered lists renumber themselves.
- **To-dos.** ⌘L turns a line into a to-do (`- [ ] `), then checks and unchecks it, on one line or a whole selection. You can also click checkboxes in the preview, including on bare `[ ] item` lines and at the start of table cells, which Lightdown shows as checkboxes too (GitHub shows them as text).
- **Move list items.** ⇧⌘↑ / ⇧⌘↓ swap the current item, with its sub-items, past its neighbour. Numbered lists keep their order. In ordinary text these keys still select to the start or end of the document.
- **Delete line.** ⇧⌘K deletes the line the cursor is on, or every line a selection touches, and puts the cursor at the end of the line above.
- **Images.** Paste a screenshot or drop image files into the editor. Images are saved or copied into an `images/` folder next to the document and linked.
- **Reloads on outside changes.** If git, another editor or an AI tool changes the file, Lightdown picks up the change and keeps your place. If you also have unsaved edits, it asks which version to keep.

**Preview**

![Preview: a table, a Mermaid diagram, highlighted Swift, a heading link and a footnote](media/screenshots/preview.png)

- **GitHub-style Markdown** via [cmark-gfm](https://github.com/swiftlang/swift-cmark): tables, task lists, strikethrough, footnotes, autolinks.
- **Front matter.** A YAML block between `---` lines at the top of a file (Jekyll, Hugo, Claude skills) shows as a compact key/value panel instead of a rule and a heading.
- **Heading links.** Headings get GitHub-style IDs, so `[see setup](#setup)` jumps to them.
- **Mermaid diagrams** in fenced ` ```mermaid ` blocks, and syntax colouring for code. Hover a code block and click the button in its top-right corner to copy the code.
- **Zoom viewer.** Click a diagram or image, or the ⤢ button that appears when you hover a table (or right-click > Open in Viewer), to see it full-window. Checkboxes in a table still work there. Zoom with the toolbar, a pinch or ⌘-scroll, drag to pan, and press Esc to close. **Copy** puts it on the clipboard as a PNG at its actual size, whatever the zoom, ready to paste into Slack, slides or a doc.
- **Collapsible sections.** Hover a heading and click the arrow to its left to hide its section, sub-sections included. View → Collapse All Sections (⌥⇧⌘←) leaves only the top-level headings, and Expand All Sections (⌥⇧⌘→) shows everything again. Sections stay collapsed while you type, and finding text in the editor opens the section that holds the match. List items with nested items fold the same way, with a guide line beside the nested items.
- **Two-way scroll sync by source line.** Scrolling either pane keeps the same content at the top of the other, even past images and long code blocks.

**Window**

![Window: the dark theme with the outline sidebar open on the right and the word count at the bottom](media/screenshots/window.png)

- **Outline sidebar** (⌘T), on the right as in Obsidian. It lists the headings, jumps to one when you click it, and highlights the section you're in.
- **Word count** in a status bar along the bottom of the window, including for the selection.
- **Appearance:** View → Appearance → System, Light or Dark. The editor and preview share one colour scheme.
- **Hide either pane:** ⌘E hides the editor, ⌘R hides the preview. With ⌘T for the outline, the three pane shortcuts sit side by side under one hand. ⌥⌘0, or double-clicking the divider, splits them 50/50 again.

- **Command palette** (⇧⌘P), as in VS Code and Sublime Text. Type part of any menu command, such as "coll all" for Collapse All Sections, and press Return. It lists everything in the menus that you can use right now, with its shortcut, and the commands you ran last come first.

**Files**

![Files: three documents open as tabs in one window](media/screenshots/files.png)

- **Standard Mac documents:** autosave, version history, tabs, Open Recent, find and replace. The documents you had open come back when you reopen Lightdown.
- **Tab shortcuts.** ⌘1–⌘9 jump to the first nine tabs, and each of those tabs shows its shortcut next to its name.
- **Export** to HTML (⇧⌘E) or PDF, **Copy HTML** (⌥⌘C) for pasting into a blog or email, and **print**. PDFs and printouts are always at normal size and in light colours.
- **Works offline.** Everything is bundled and nothing loads from the network.

## Build

You need macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`). Full Xcode isn't required.

```sh
./build.sh            # builds build/Lightdown.app
./build.sh --install  # also copies it to /Applications
```

Run the tests with:

```sh
swift run LightdownChecks
```

They're a small executable instead of an XCTest target because XCTest and Swift Testing don't run with the Command Line Tools alone. They drive real text views and a real WebKit preview offscreen.

To see the app's final menus, including the items macOS adds itself, without opening any windows:

```sh
LIGHTDOWN_PRINT_MENUS=1 build/Lightdown.app/Contents/MacOS/Lightdown
```

To check preview styles, render a document's preview to a PNG:

```sh
swift run LightdownChecks --snapshot notes.md preview.png        # add "dark" for dark mode
```

To make Lightdown the default for `.md` files, open **Get Info** on any `.md` file in Finder, choose Lightdown under **Open with**, then click **Change All…**.

### Signing

Without a certificate, `build.sh` signs ad-hoc. That signature changes with every build, so
macOS treats each rebuild as a new app and asks again for access to folders such as Documents
or Downloads. A self-signed certificate keeps the signature the same from build to build.
Create one once:

1. Open Keychain Access, then **Keychain Access > Certificate Assistant > Create a Certificate...**
2. Name it **ak-dev**, set Identity Type to **Self Signed Root** and Certificate Type to
   **Code Signing**, and click Create.

`build.sh` finds it by name and prints `Signed with "ak-dev"`. The first time, macOS may ask
whether codesign can use the key: choose Always Allow. To use a certificate you already have,
pass its name: `LOCAL_SIGN_NAME="My Cert" ./build.sh`.

## Project layout

| Path | What it does |
|------|--------------|
| `Sources/LightdownKit/EditorSplitViewController.swift` | Editor and preview panes, scroll sync, zoom, pane toggles |
| `Sources/LightdownKit/MarkdownDocument.swift` | Opening, saving, HTML export, printing |
| `Sources/LightdownKit/MarkdownRenderer.swift` | Markdown to HTML via cmark-gfm |
| `Sources/LightdownKit/FrontMatter.swift` | YAML front matter: parsing and the key/value panel |
| `Sources/LightdownKit/SyntaxHighlighter.swift` | Markdown colouring in the editor |
| `Sources/LightdownKit/Zoom.swift` | Zoom steps and the saved zoom level |
| `Sources/LightdownKit/App.swift` | App startup and menus |
| `Sources/LightdownKit/TodoList.swift`, `Lists.swift`, `ListMove.swift` | To-dos, list continuation and indenting, moving list items |
| `Sources/LightdownKit/Formatting.swift` | Bold, italic, link and other formatting shortcuts |
| `Sources/LightdownKit/EditorGeometry.swift` | Line positions in the editor, used by scroll sync |
| `Sources/LightdownKit/Outline.swift` | Heading parsing and the outline sidebar |
| `Sources/LightdownKit/PrintJob.swift` | Printing and PDF export |
| `Sources/LightdownKit/ImageInsertion.swift` | Pasting and dropping images |
| `Sources/LightdownKit/Theme.swift` | Appearance setting and shared colours |
| `Sources/LightdownKit/TabShortcuts.swift` | ⌘1–⌘9 tab switching and the shortcut in each tab's title |
| `Sources/Lightdown/main.swift` | Starts the app (the code lives in `LightdownKit`) |
| `Checks/` | Test suite |
| `Resources/preview.html`, `preview.css` | Preview page: rendering, scroll sync, checkbox clicks, styles |
| `Resources/headings.js` | Heading IDs, shared by the preview and HTML export |
| `Resources/viewer.js` | Zoom viewer for diagrams, images and tables in the preview |
| `Resources/code.js` | Copy buttons on code blocks in the preview |
| `scripts/make-icon.swift` | Builds `AppIcon.icns` from `icon-source.jpg` |

To change the icon, replace `icon-source.jpg` and run `swift scripts/make-icon.swift icon-source.jpg`.

## Third-party code

These libraries are bundled in `Resources/`:

- [highlight.js](https://highlightjs.org) 11.9.0: BSD 3-Clause
- [Mermaid](https://mermaid.js.org) 12.2.0: MIT (includes [elkjs](https://github.com/kieler/elkjs): EPL-2.0)

This one is fetched by Swift Package Manager when you build:

- [swift-cmark](https://github.com/swiftlang/swift-cmark), `gfm` branch: BSD 2-Clause

## License

Lightdown is licensed under the [Apache License 2.0](LICENSE). Third-party notices are in [NOTICE](NOTICE).
