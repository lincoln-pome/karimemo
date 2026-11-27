import AppKit
import SwiftUI

/// メモ用の浮遊パネル。常時最前面・全 Space 表示・キー入力可能。
final class MemoPanel: NSPanel {
    init(rootView: some View) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 280),
            styleMask: [.titled, .closable, .resizable, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        // 常時最前面・全 Space / フルスクリーン上にも表示
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isFloatingPanel = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false

        // モダンでミニマルな外観（タイトルバーは隠すが不透明で確実に表示）
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        isMovableByWindowBackground = true
        standardWindowButton(.miniaturizeButton)?.isHidden = true
        standardWindowButton(.zoomButton)?.isHidden = true

        let hosting = NSHostingView(rootView: rootView)
        hosting.autoresizingMask = [.width, .height]
        contentView = hosting
    }

    // テキスト入力のためにキーウィンドウになれるようにする
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
