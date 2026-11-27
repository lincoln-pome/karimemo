import KeyboardShortcuts

/// ユーザーが設定画面で変更可能なグローバルホットキーの定義。
/// 既定値はここで指定し、変更後の値は KeyboardShortcuts により UserDefaults へ自動保存される。
extension KeyboardShortcuts.Name {
    /// メモウィンドウの表示/非表示トグル（既定: ⌥M）
    static let toggleMemo = Self("toggleMemo", default: .init(.m, modifiers: [.option]))
}
