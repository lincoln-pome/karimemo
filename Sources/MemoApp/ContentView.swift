import SwiftUI

/// メモ本文を保持するストア。永続化はしない（隠す/アプリ終了で破棄）。
final class MemoStore: ObservableObject {
    static let shared = MemoStore()
    @Published var text: String = ""
    private init() {}

    func clear() {
        text = ""
    }
}

/// メモ入力欄。シンプルでモダンな単一テキストエリア。
struct ContentView: View {
    @ObservedObject private var state = AppState.shared
    @ObservedObject private var store = MemoStore.shared
    @FocusState private var focused: Bool

    /// Esc やトグルキーで隠す際に呼ばれる。
    var onHide: () -> Void = {}

    var body: some View {
        ZStack(alignment: .topLeading) {
            Theme.surface

            TextEditor(text: $store.text)
                .font(.system(size: state.fontSize))
                .foregroundColor(Theme.text)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .padding(Theme.contentPadding)
                .focused($focused)

            keyboardShortcuts
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .frame(minWidth: 320, minHeight: 220)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
        .onExitCommand(perform: onHide)
        .onAppear { focused = true }
    }

    /// ⌘+ / ⌘- / ⌘0 を捕捉する不可視ボタン群。
    private var keyboardShortcuts: some View {
        ZStack {
            Button("") { state.increaseFont() }
                .keyboardShortcut("=", modifiers: .command)
            Button("") { state.increaseFont() }
                .keyboardShortcut("+", modifiers: .command)
            Button("") { state.decreaseFont() }
                .keyboardShortcut("-", modifiers: .command)
            Button("") { state.resetFont() }
                .keyboardShortcut("0", modifiers: .command)
        }
        .opacity(0)
        .frame(width: 0, height: 0)
    }
}
