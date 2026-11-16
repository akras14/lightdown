import AppKit

extension EditorTextView {
    /// Deletes the lines the caret or selection is on (⇧⌘K). The caret goes to the end of the line
    /// above, or to the start of the document when the first line goes.
    @IBAction func deleteLine(_ sender: Any?) {
        let text = string as NSString
        // A selection ending at the start of a line shouldn't pull in that line.
        var range = selectedRange()
        if range.length > 0, text.character(at: NSMaxRange(range) - 1) == 0x0A { range.length -= 1 }
        var lines = text.lineRange(for: range)

        var tookNewlineBefore = false
        if lines.location > 0, NSMaxRange(lines) == text.length, lines.length == 0 || text.character(at: NSMaxRange(lines) - 1) != 0x0A {
            // The last line has no newline of its own: take the one before it.
            lines.location -= 1; lines.length += 1
            tookNewlineBefore = true
        }
        guard lines.length > 0 else { return }
        // The end of the line above: where the deleted text starts if that's the newline taken from
        // it, otherwise just before its newline.
        let caret = tookNewlineBefore || lines.location == 0 ? lines.location : lines.location - 1
        replace(lines, with: "", actionName: "Delete Line", select: NSRange(location: caret, length: 0))
    }
}
