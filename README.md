# かりめも（Karimemo）— 仮のメモを書く場所 (macOS)

一時的なメモを取り、他の作業をしながら手元で参照するための超軽量メモアプリです。
グローバルホットキーで瞬時に呼び出せ、常に最前面に表示されます。**メモは保存されません**（隠す/終了すると内容は消えます）。

## 特徴

- 🔑 **グローバルホットキーで呼び出し**（既定: `⌥M`、設定で変更可）
- 📌 **常に最前面表示**（別の Space やフルスクリーンの上にも表示）
- 🗑 **保存しない** — 隠して再表示すると、まっさらな状態
- 🔠 **文字サイズをホットキーで変更**（`⌘+` / `⌘-` / `⌘0`）
- 🎨 **ライト / ダーク / システム** のテーマ切替
- 🪶 **邪魔にならない** — ネイティブ Swift、Dock 非表示でメニューバー常駐

## 操作

| 操作 | キー |
|---|---|
| 表示 / 非表示 | `⌥M`（設定で変更可） |
| 隠す | `Esc` または 表示/非表示キー |
| 文字を大きく | `⌘+` |
| 文字を小さく | `⌘-` |
| 文字サイズをリセット | `⌘0` |

設定・テーマ切替・終了はメニューバーのかりめもアイコンから行えます。

## 動作環境

- macOS 13 (Ventura) 以降

## ビルド / 実行

### ソースから実行（最も手軽）

```bash
git clone <this-repo>
cd tmp_memo_for_mac
swift run
```

### `.app` を生成して使う

```bash
./build.sh
open Karimemo.app
```

`Karimemo.app`（アドホック署名済み）と `Karimemo.zip` が生成されます。`/Applications` などにコピーして使えます。

## インストール（配布版）

このアプリは Apple の署名・公証を受けていません（アドホック署名のみ）。そのため、ダウンロードした
`Karimemo.app` は、初回起動時に macOS の Gatekeeper の警告が出ることがあります。

1. Releases から `Karimemo.zip` をダウンロードして展開し、`Karimemo.app` を `/Applications` に置く
2. 開けない場合は、次のどちらかを試す
   - 一度開こうとしたあと、「システム設定 → プライバシーとセキュリティ」の「このまま開く」を押す
   - ターミナルで隔離属性を外す:
     ```bash
     xattr -dr com.apple.quarantine /Applications/Karimemo.app
     ```

警告なしで配布するには Apple Developer Program（年額）への登録による署名 + 公証が必要です。
利用者が増えたら検討します。

## 構成

- `Package.swift` — Swift Package Manager 定義（依存: [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts)）
- `Sources/MemoApp/` — アプリ本体（SwiftUI + AppKit）
- `Resources/` — `Info.plist`（`LSUIElement`: Dock 非表示 など）、アイコン
- `build.sh` — `.app` の生成・アドホック署名・zip 化スクリプト（arm64 + x86_64）

## ライセンス

MIT License（`LICENSE` を参照）
