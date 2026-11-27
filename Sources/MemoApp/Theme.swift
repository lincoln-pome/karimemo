import SwiftUI

/// モダンで視認性の高い配色。ライト/ダークは SwiftUI の動的カラーで自動切替する。
enum Theme {
    /// メモ用紙の背景色。
    static let surface = Color(nsColor: .textBackgroundColor)

    /// テキスト色。
    static let text = Color(nsColor: .labelColor)

    /// プレースホルダ色。
    static let placeholder = Color(nsColor: .placeholderTextColor)

    /// アクセント色。
    static let accent = Color.accentColor

    /// パネルの角丸半径。
    static let cornerRadius: CGFloat = 14

    /// 本文の内側余白。
    static let contentPadding: CGFloat = 16
}
