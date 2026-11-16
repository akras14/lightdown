import AppKit
@testable import LightdownKit

/// ⇧⌘K deletes the lines the caret or selection is on, as in VS Code.
@MainActor
func deleteLineChecks(_ t: Checker) {
    t.group("delete line") {
        let cases = [
            ("one\ntw|o\nthree\n", "one|\nthree\n", "middle line; caret to the end of the line above"),
            ("long line\n|x\ny\n", "long line|\ny\n", "from the start of the line too"),
            ("|one\ntwo", "|two", "first line: no line above, so the start of the document"),
            ("one\ntw|o", "one|", "last line takes the newline before it"),
            ("one\n|", "one|", "empty last line"),
            ("on|ly", "|", "only line"),
            ("a\n|\n", "a|\n", "empty line with a newline at the end"),
            ("a\n\n|", "a\n|", "empty last line under an empty line"),
            ("|", "|", "empty document"),
            ("a\n«b\nc»\nd\n", "a|\nd\n", "selection deletes every line it touches"),
            ("a\n«b\n»c\n", "a|\nc\n", "selection ending at a line start leaves that line"),
        ]
        for (input, expected, label) in cases {
            let h = TextHarness(input)
            h.view.deleteLine(nil)
            t.expect(h.marked, expected, label)
        }

        let h = TextHarness("one\ntw|o\nthree\n")
        h.act { h.view.deleteLine(nil) }
        h.view.undoManager?.undo()
        t.expect(h.view.string, "one\ntwo\nthree\n", "undo brings the line back")
    }

    t.group("delete line shortcut") {
        let edit = MainMenu.build().items.lazy.compactMap { $0.submenu }.first { $0.title == "Edit" }
        let item = edit?.items.first { $0.action == #selector(EditorTextView.deleteLine(_:)) }
        t.expect(item?.title, "Delete Line")
        t.expect(item?.keyEquivalent, "k")
        t.expect(item?.keyEquivalentModifierMask, [.command, .shift])
    }
}
