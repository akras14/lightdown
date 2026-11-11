import AppKit
import WebKit
@testable import LightdownKit

/// Code blocks in the preview have a copy button in the top-right corner.
@MainActor
func codeCopyChecks(_ t: Checker) {
    let h = DocumentHarness("""
    # Code

    ```swift
    let greeting = "hi <there>"
    print(greeting)
    ```

    - item

      ```
      nested in a list
      ```

    ```mermaid
    graph TD; A-->B
    ```
    """)
    defer { h.close() }
    let web = h.editor.webView!
    @MainActor func js(_ script: String) -> Any? { evaluate(script, in: web) }

    t.group("code blocks: copy button") {
        t.expect(h.waitForPreviewSettled(), true, "preview loaded")
        t.expect(js("document.querySelectorAll('#content pre').length") as? Int, 2, "two code blocks, the diagram drawn")
        t.expect(js("document.querySelectorAll('#content .ld-code-copy').length") as? Int, 2, "each code block has a copy button")
        t.expect(js("document.querySelectorAll('#content .mermaid .ld-code-copy').length") as? Int, 0, "diagrams don't")
        let button = "document.querySelector('#content .ld-code-copy')"
        t.expect(js("\(button).textContent.trim() === '' && !!\(button).querySelector('svg')") as? Bool, true, "an icon, not text")
        t.expect(js("\(button).title") as? String, "Copy", "named on hover")
        t.expect(js("""
            (() => {
              const b = \(button).getBoundingClientRect(), pre = document.querySelector('#content pre').getBoundingClientRect();
              return b.right <= pre.right && pre.right - b.right < 12 && b.top >= pre.top && b.top - pre.top < 12;
            })()
            """) as? Bool, true, "in the top-right corner")
        t.expect(js("document.querySelector('#content pre').textContent.includes('let greeting')") as? Bool, true,
                 "code text unchanged")

        let pasteboard = NSPasteboard(name: .init("lightdown-checks-\(UUID().uuidString)"))
        defer { pasteboard.releaseGlobally() }
        web.copyPasteboard = pasteboard
        defer { web.copyPasteboard = .general }

        @MainActor func copy(_ index: Int) -> String? {
            pasteboard.clearContents()
            _ = js("document.querySelectorAll('#content .ld-code-copy')[\(index)].click(); 0")
            waitUntil { pasteboard.string(forType: .string) != nil }
            return pasteboard.string(forType: .string)
        }
        t.expect(copy(0), "let greeting = \"hi <there>\"\nprint(greeting)\n", "copies the code as plain text")
        t.expect(waitUntil { js("\(button).dataset.state") as? String == "copied" }, true, "button confirms")
        t.expect(copy(1), "nested in a list\n", "code in a list too")

        // Still there after a re-render while typing.
        h.editor.textView.insertText("\n\nmore", replacementRange: NSRange(location: (h.text as NSString).length, length: 0))
        t.expect(waitUntil { js("document.getElementById('content').textContent.includes('more')") as? Bool == true }, true, "re-rendered")
        t.expect(js("document.querySelectorAll('#content .ld-code-copy').length") as? Int, 2, "buttons after re-render")
    }
}
