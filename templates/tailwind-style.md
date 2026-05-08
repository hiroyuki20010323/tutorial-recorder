# Template: Tailwind クラスでスタイリング

既存要素に Tailwind クラスを追加・変更してスタイルを変える操作パターン。

## 前提
- Tailwind 設定済みプロジェクト
- 編集対象ファイルが Cursor で開かれている

## 操作ステップ

### 1. 編集箇所を見つける
- 操作: `Cmd+F`
- タイプ: `{{search_string}}`  ← 例: `<div>` や既存のクラス名
- 待機: 0.5 秒
- Esc（検索閉じる）

### 2. クラスを追加
- 視覚判断: 該当行にカーソル移動
- 操作: 既存の `className=""` の中にカーソル → タイプ: `{{tailwind_classes}}`
  - 例: `flex items-center justify-between p-4 bg-white rounded-lg shadow`
- 速度: 50ms（Tailwind クラスは長いので少し速め）

### 3. 保存
- `Cmd+S`
- 待機: 0.5 秒

### 4. ブラウザで確認
- 操作: `Cmd+Tab` でブラウザに切り替え
- 待機: 1.5 秒（ホットリロード）

### 5. 変化を見せる "間"
- 待機: 3 秒（視聴者がスタイル変化を認識する時間）

## よく使うクラスパターン

### レイアウト
- 縦並び中央: `flex flex-col items-center justify-center`
- 横並び両端: `flex items-center justify-between`
- グリッド 3 列: `grid grid-cols-3 gap-4`

### カード
- 基本: `p-4 bg-white rounded-lg shadow`
- 強調: `p-6 bg-white rounded-xl shadow-lg border border-gray-200`

### ボタン
- 通常: `px-4 py-2 bg-blue-500 text-white rounded hover:bg-blue-600`
- 削除系: `px-3 py-1 bg-red-500 text-white rounded text-sm`

### フォーム
- input: `w-full px-3 py-2 border border-gray-300 rounded focus:outline-none focus:ring-2 focus:ring-blue-500`

## 解説（ナレーション用テキスト案）
- 「Tailwind は class を書くだけでスタイルが当たります」
- 「`flex` で横並び、`items-center` で縦中央揃え」
- 「保存するとブラウザが自動で更新されます」
