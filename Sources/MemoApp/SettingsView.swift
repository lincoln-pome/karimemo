import SwiftUI
import KeyboardShortcuts

/// 設定画面。ホットキーの再割り当て、テーマ、既定フォントサイズを変更できる。
struct SettingsView: View {
    @ObservedObject private var state = AppState.shared

    var body: some View {
        Form {
            Section("ホットキー") {
                KeyboardShortcuts.Recorder("表示 / 非表示:", name: .toggleMemo)
                Text("文字サイズ: ⌘+ / ⌘- で拡大・縮小、⌘0 でリセット")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("テーマ") {
                Picker("外観:", selection: $state.appearance) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("文字サイズ") {
                HStack {
                    Slider(
                        value: $state.fontSize,
                        in: AppState.minFontSize...AppState.maxFontSize,
                        step: 1
                    )
                    Text("\(Int(state.fontSize)) pt")
                        .monospacedDigit()
                        .frame(width: 50, alignment: .trailing)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 380)
        .fixedSize(horizontal: false, vertical: true)
    }
}
