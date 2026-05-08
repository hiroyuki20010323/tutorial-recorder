# Template: Next.js プロジェクト初期セットアップ

新規 Next.js プロジェクトを作成して Cursor で開くまでの共通操作パターン。

## 前提
- 親ディレクトリ: `/tmp/tutorial_workspace`（reset_cursor.sh で作成済み）
- Cursor が起動済み（reset_cursor.sh 後の状態）

## 操作ステップ

### 1. ターミナルを開く
- 操作: `Cmd+J`
- 待機: 1.5 秒

### 2. ワークスペースに移動
- タイプ: `cd /tmp/tutorial_workspace`
- 速度: 40ms
- Enter
- 待機: 0.5 秒

### 3. プロジェクトディレクトリ作成
- タイプ: `mkdir {{project_name}}`  ← 題材ごとに置換
- Enter
- 待機: 0.8 秒

### 4. ディレクトリへ移動
- タイプ: `cd {{project_name}}`
- Enter
- 待機: 0.5 秒

### 5. Cursor で開く
- タイプ: `cursor .`
- Enter
- 待機: 3 秒（新ウィンドウ起動待ち）

### 6. 新ウィンドウにフォーカス
- 視覚判断: タイトルバーに「{{project_name}}」を含むウィンドウをアクティブ化
- 「ファイルを信頼するか」ダイアログ → "Yes, I trust the authors"
- 待機: 1 秒

### 7. 新ウィンドウのターミナルを開く
- 操作: `Cmd+J`
- 待機: 1.5 秒

### 8. create-next-app 実行
- タイプ: `npx create-next-app@latest .`
- 速度: 50ms
- Enter
- 待機: 6 秒（プロンプト表示まで）

### 9. プロンプト応答（デフォルトで進む場合）
プロンプト一覧（順番、create-next-app のバージョンで変動する場合あり）:
- TypeScript? → Yes（Enter）
- ESLint? → Yes（Enter）
- Tailwind CSS? → Yes（Enter）
- src/ directory? → No（Enter）
- App Router? → Yes（Enter）
- Turbopack? → Yes（Enter）
- import alias? → No（Enter）

各 Enter 後に 0.5 秒待機。視覚判断で次のプロンプトが出ているか確認してから次へ。

### 10. インストール待機
- 待機: 約 60 秒
- **`EDIT_CUT_HERE`**: この区間は編集時にカット
- 視覚判断: ターミナルに `Success!` または `Happy hacking!` が出るまで

## カスタマイズ可能パラメータ
- `{{project_name}}`: プロジェクトディレクトリ名（題材から導出: 例 todo-app, kakeibo-app）
- プロンプト応答: 題材に応じて変える可能性（例: Tailwind 不要なら No）

## 解説（ナレーション用テキスト案）
- 「まずプロジェクトを置くフォルダを作ります」
- 「Cursor をターミナルから開きます。`cursor .` で現在のフォルダが開きます」
- 「`create-next-app` で Next.js のひな形を作ります。質問はすべてデフォルトで答えます」
