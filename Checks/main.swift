import AppKit
import Foundation

MainActor.assumeIsolated {
    _ = NSApplication.shared
    let args = CommandLine.arguments
    if args.count >= 4, args[1] == "--snapshot" {
        snapshot(markdown: URL(fileURLWithPath: args[2]), to: URL(fileURLWithPath: args[3]),
                 dark: args.contains("dark"), viewer: args.contains("viewer"))
        exit(0)
    }
    let t = Checker()
    todoListChecks(t)
    deleteLineChecks(t)
    listMoveChecks(t)
    reloadChecks(t)
    formattingChecks(t)
    listChecks(t)
    previewChecks(t)
    frontMatterChecks(t)
    imageChecks(t)
    exportChecks(t)
    headingChecks(t)
    sectionChecks(t)
    scrollSyncChecks(t)
    outlineChecks(t)
    wordCountChecks(t)
    themeChecks(t)
    menuChecks(t)
    editStabilityChecks(t)
    sessionChecks(t)
    layoutChecks(t)
    undoChecks(t)
    viewerChecks(t)
    codeCopyChecks(t)
    moveChecks(t)
    tabShortcutChecks(t)
    commandPaletteChecks(t)
    versionChecks(t)

    print(t.failures == 0 ? "✔ \(t.count) checks passed" : "✘ \(t.failures) of \(t.count) checks failed")
    exit(t.failures == 0 ? 0 : 1)
}
