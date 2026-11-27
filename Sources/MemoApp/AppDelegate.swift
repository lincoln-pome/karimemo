import AppKit
import SwiftUI
import KeyboardShortcuts

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: MemoPanel?
    private var settingsWindow: NSWindow?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Dock 非表示・メニューバー常駐スタイル
        NSApp.setActivationPolicy(.accessory)

        // 保存済みテーマを反映
        AppState.shared.applyAppearance()

        setupMainMenu()
        setupStatusItem()

        // グローバルホットキー: 表示/非表示トグル
        KeyboardShortcuts.onKeyDown(for: .toggleMemo) { [weak self] in
            self?.toggleMemo()
        }
    }

    // MARK: - メインメニュー（標準ショートカットのため）

    /// ⌘C / ⌘V / ⌘X / ⌘A / ⌘Z などの標準編集ショートカットを有効にするためのメインメニュー。
    /// LSUIElement アプリでもメインメニューが無いとキー入力がテキストへルーティングされず
    /// ビープ音になるため、最小限の App / Edit メニューを用意する。
    private func setupMainMenu() {
        let mainMenu = NSMenu()

        // App メニュー（⌘Q など）
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "設定…", action: #selector(openSettings), keyEquivalent: ",")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "終了", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        // Edit メニュー（標準の編集アクション）
        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "編集")
        editMenu.addItem(withTitle: "取り消す", action: Selector(("undo:")), keyEquivalent: "z")
        let redo = editMenu.addItem(withTitle: "やり直す", action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "カット", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "コピー", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "ペースト", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "削除", action: #selector(NSText.delete(_:)), keyEquivalent: "")
        editMenu.addItem(withTitle: "すべてを選択", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)

        NSApp.mainMenu = mainMenu
    }

    // MARK: - メニューバー

    private func setupStatusItem() {
        let item = NSStatusItem.button(in: NSStatusBar.system)
        if let image = Bundle.main.image(forResource: "menubarTemplate") {
            image.size = NSSize(width: 18, height: 18)
            image.isTemplate = true
            item.button?.image = image
            item.button?.image?.accessibilityDescription = "かりめも"
        } else {
            // `swift run` など、バンドル外で動かしたときの代替
            item.button?.image = NSImage(
                systemSymbolName: "note.text",
                accessibilityDescription: "かりめも"
            )
        }

        let menu = NSMenu()
        menu.addItem(
            withTitle: "メモを表示 / 非表示",
            action: #selector(toggleMemo),
            keyEquivalent: ""
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: "設定…",
            action: #selector(openSettings),
            keyEquivalent: ","
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: "終了",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        item.menu = menu
        statusItem = item
    }

    // MARK: - パネル制御

    private func makePanel() -> MemoPanel {
        let root = ContentView(onHide: { [weak self] in self?.hideMemo() })
        return MemoPanel(rootView: root)
    }

    @objc func toggleMemo() {
        let panel = self.panel ?? makePanel()
        self.panel = panel

        if panel.isVisible {
            hideMemo()
        } else {
            panel.center()
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKeyAndOrderFront(nil)
        }
    }

    private func hideMemo() {
        panel?.orderOut(nil)
        // メモは保存しない: 隠したら内容をクリア
        MemoStore.shared.clear()
    }

    // MARK: - 設定

    @objc private func openSettings() {
        if settingsWindow == nil {
            let hosting = NSHostingController(rootView: SettingsView())
            let window = NSWindow(contentViewController: hosting)
            window.title = "設定"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.center()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

private extension NSStatusItem {
    /// ボタン付きの可変長 StatusItem を生成するヘルパ。
    static func button(in bar: NSStatusBar) -> NSStatusItem {
        bar.statusItem(withLength: NSStatusItem.variableLength)
    }
}
