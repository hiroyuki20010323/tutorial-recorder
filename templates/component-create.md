# Template: コンポーネント新規作成

React コンポーネントを新規ファイルで作成する操作パターン。

## 前提
- Cursor で Next.js プロジェクトが開いている
- App Router 構成（`app/` ディレクトリあり）

## 操作ステップ

### 1. ファイル作成（クイックオープン経由）
- 操作: `Cmd+P`
- タイプ: `{{file_path}}`  ← 例: `app/components/TodoItem.tsx`
- 待機: 0.8 秒
- Enter（ファイルが存在しない場合は新規作成）

もしくは：

### 1'. ファイルツリーから作成
- 視覚判断: 左サイドバーで `app/` を右クリック → "New File"
- タイプ: `components/TodoItem.tsx`（フォルダごと作る場合）
- Enter
- 待機: 1 秒

### 2. import 文
- タイプ:
  ```
  "use client";

  ```
  （クライアントコンポーネントの場合のみ。Server Component なら省略）
- 速度: 60ms

### 3. props 型定義
- タイプ:
  ```
  type {{component_name}}Props = {
    {{props}}
  };

  ```
- 速度: 70ms（型は重要なのでゆっくり）

### 4. 関数コンポーネント本体
- タイプ:
  ```
  export default function {{component_name}}({ {{prop_destructure}} }: {{component_name}}Props) {
    return (
      <div>
        {{jsx_body}}
      </div>
    );
  }
  ```
- 速度: 60ms
- JSX 部分はさらにゆっくり（80ms）

### 5. 保存
- 操作: `Cmd+S`
- 待機: 0.5 秒

### 6. 親コンポーネントから import
- 操作: `Cmd+P`
- タイプ: `{{parent_file}}`（例: `app/page.tsx`）
- Enter
- 待機: 1 秒

- 操作: 適切な位置にカーソル移動（視覚判断 or `Cmd+End` → `Cmd+↑` で先頭近く）
- タイプ: `import {{component_name}} from "@/app/components/{{component_name}}";`
- 速度: 60ms
- 待機: 0.5 秒

### 7. JSX 内で使用
- 視覚判断: `return` 内の適切な位置にカーソル
- タイプ: `<{{component_name}} {{props_jsx}} />`
- 速度: 70ms

### 8. 保存して動作確認
- `Cmd+S`
- 待機: 1 秒
- ブラウザに切り替え（`Cmd+Tab`）
- 待機: 2 秒（ホットリロード）

## カスタマイズ可能パラメータ
- `{{component_name}}`: PascalCase（例: TodoItem, ExpenseRow）
- `{{file_path}}`: ファイルパス
- `{{props}}`: props の型定義行
- `{{prop_destructure}}`: 分割代入する prop 名
- `{{jsx_body}}`: コンポーネント中身の JSX
- `{{parent_file}}`: 親コンポーネントのパス
- `{{props_jsx}}`: 親から渡す props の JSX 表記

## 解説（ナレーション用テキスト案）
- 「コンポーネントは部品ごとに別ファイルに分けます」
- 「`type Props` で受け取るデータの形を決めます」
- 「親から `import` して JSX で使います」
