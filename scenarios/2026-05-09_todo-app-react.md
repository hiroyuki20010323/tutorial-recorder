---
title: Todoアプリ（React + Tailwind）
target_audience: React初心者（useState を初めて触る人）
final_video_length: 5 分
---

# シナリオ: Todoアプリ（React + Tailwind）

**ゴール**: useState を使って「追加・編集・削除・完了」が動くTodoアプリを完成させる。視聴者が同じ手順で写経できることを目標とする。

**所要時間（撮影）**: 約 6〜7 分（インストール待機含む、EDIT_CUT_HEREでカット予定）
**最終動画長**: 5 分
**対象視聴者**: React初心者
**使用技術**: Vite + React + TypeScript + Tailwind CSS v4

---

## Scene 1: 完成形デモ（30 秒）

### 1.1 ブラウザで完成版を見せる
- 操作: ブラウザを前面化（`Cmd+Tab`）、`http://localhost:5173` を表示
- 待機: 2 秒
- 視覚判断: 完成版アプリ（事前に立ち上げ済み or 編集時に差し替え）が映っている
- 解説（ナレーション用）: 「これから作るのはこのTodoアプリです。タスクを追加できて、チェックで完了、ペンマークで編集、ゴミ箱で削除できます」

### 1.2 操作デモ
- 操作: 入力欄に「牛乳を買う」とタイプ → Enter
- 待機: 1 秒
- 操作: チェックボックスをクリック（完了状態に）
- 待機: 1 秒
- 操作: もう1件追加してから削除
- 待機: 1 秒
- 解説（ナレーション用）: 「機能はシンプルですが、Reactの基礎が全部詰まっています」

> **EDIT_CUT_HERE 予約**: Scene 1 の事前準備（完成版アプリの起動）は撮影前に済ませる前提。撮影本体ではこのシーンを後撮りしてもよい。

---

## Scene 2: プロジェクト作成と Tailwind 導入（70 秒、うち 40 秒は EDIT_CUT_HERE）

### 2.1 Cursor のターミナルを開く
- 操作: `cliclick kd:cmd t:"j" ku:cmd`（Cmd+J）
- 待機: 1.5 秒

### 2.2 ワークスペースに移動
- タイプ: `cd /tmp/tutorial_workspace`
- 速度: 40ms
- Enter
- 待機: 0.5 秒

### 2.3 Vite で React+TS プロジェクト作成
- タイプ: `npm create vite@latest todo-app -- --template react-ts`
- 速度: 50ms
- Enter
- 待機: 8 秒（依存解決＆プロジェクト生成）
- 解説（ナレーション用）: 「Viteを使ってReact＋TypeScriptのプロジェクトを作ります」

### 2.4 ディレクトリ移動と依存インストール
- タイプ: `cd todo-app && npm install`
- 速度: 50ms
- Enter
- 待機: 約 30 秒
- **`EDIT_CUT_HERE`**: npm install の待機時間

### 2.5 Tailwind CSS v4 インストール
- タイプ: `npm install tailwindcss @tailwindcss/vite`
- 速度: 50ms
- Enter
- 待機: 約 15 秒
- **`EDIT_CUT_HERE`**: Tailwind install の待機時間

### 2.6 vite.config.ts を編集
- 操作: `cliclick kd:cmd t:"p" ku:cmd`（Cmd+P）
- 待機: 0.5 秒
- タイプ: `vite.config.ts`
- 待機: 0.5 秒
- Enter
- 待機: 0.8 秒
- 視覚判断: import 行の最後にカーソル
- タイプ: 改行 → `import tailwindcss from "@tailwindcss/vite";`
- 速度: 60ms
- 視覚判断: `plugins: [react()]` の中に `tailwindcss()` を追加
- 操作: `react()` の後ろにカーソル → `, tailwindcss()` を挿入
- 速度: 60ms
- 保存: `Cmd+S`
- 待機: 0.5 秒
- 解説（ナレーション用）: 「Tailwindをviteのプラグインとして登録します」

### 2.7 src/index.css を Tailwind 用に書き換え
- 操作: `Cmd+P` → `src/index.css` → Enter
- 待機: 0.8 秒
- 操作: `Cmd+A`（全選択）→ Delete
- タイプ: `@import "tailwindcss";`
- 速度: 60ms
- 保存: `Cmd+S`
- 待機: 0.5 秒

### 2.8 開発サーバー起動
- 操作: `Cmd+J`（ターミナルにフォーカス）
- 待機: 0.5 秒
- タイプ: `npm run dev`
- 速度: 50ms
- Enter
- 待機: 3 秒（Vite 起動）
- 解説（ナレーション用）: 「開発サーバーを起動します。ブラウザで開いてみましょう」

### 2.9 ブラウザで初期画面確認
- 操作: `Cmd+Tab` でブラウザに切り替え（事前にブラウザ起動済み前提）
- 待機: 2 秒
- 視覚判断: Vite のデフォルトページ（"Vite + React" ロゴ）が見える

---

## Scene 3: 静的UIの骨組み（60 秒）

### 3.1 App.tsx を開く
- 操作: `Cmd+Tab` で Cursor に戻る
- 待機: 0.5 秒
- 操作: `Cmd+P`
- タイプ: `src/App.tsx`
- Enter
- 待機: 0.8 秒

### 3.2 既存内容を全削除
- 操作: `Cmd+A`
- Delete
- 待機: 0.3 秒

### 3.3 スケルトンを書く
- タイプ:
  ```tsx
  export default function App() {
    return (
      <div className="min-h-screen bg-gray-50 py-10">
        <div className="max-w-md mx-auto bg-white rounded-lg shadow p-6">
          <h1 className="text-2xl font-bold mb-4">Todo</h1>
          <form className="flex gap-2 mb-4">
            <input
              type="text"
              placeholder="やることを入力"
              className="flex-1 px-3 py-2 border border-gray-300 rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
            <button
              type="submit"
              className="px-4 py-2 bg-blue-500 text-white rounded hover:bg-blue-600"
            >
              追加
            </button>
          </form>
          <ul className="space-y-2"></ul>
        </div>
      </div>
    );
  }
  ```
- 速度: 70ms（重要部分は 90ms）
- 解説（ナレーション用）: 「まず動かない静的なUIを作ります。Tailwindのクラスで見た目を整えています」

### 3.4 保存・確認
- `Cmd+S`
- 待機: 0.5 秒
- `Cmd+Tab` でブラウザ
- 待機: 2 秒（HMR）
- 視覚判断: 入力欄と「追加」ボタンが見える

---

## Scene 4: 追加機能（useState で配列を管理）（60 秒）

### 4.1 Cursor に戻る
- `Cmd+Tab`
- 待機: 0.3 秒

### 4.2 useState を import
- 視覚判断: 1 行目にカーソル
- タイプ: `import { useState } from "react";`（Enter で改行）
- 速度: 70ms（`useState` 直前で 0.5 秒間）
- 待機: 0.5 秒

### 4.3 Todo 型と state を宣言
- 視覚判断: `export default function App() {` の直後の行にカーソル
- タイプ:
  ```tsx
    type Todo = { id: number; text: string; done: boolean };
    const [todos, setTodos] = useState<Todo[]>([]);
    const [text, setText] = useState("");
  ```
- 速度: 80ms
- 待機: 1 秒（読ませる時間）
- 解説（ナレーション用）: 「`useState` で『今のtodo一覧』と『入力欄の文字』を覚えさせます」

### 4.4 handleAdd を追加
- タイプ:
  ```tsx
    const handleAdd = (e: React.FormEvent) => {
      e.preventDefault();
      if (!text.trim()) return;
      setTodos([...todos, { id: Date.now(), text, done: false }]);
      setText("");
    };
  ```
- 速度: 70ms
- 解説（ナレーション用）: 「追加処理は新しい配列を作ってsetTodosに渡します。直接pushしないのがポイントです」

### 4.5 form と input に紐付け
- 視覚判断: `<form className="...` の中
- タイプ: ` onSubmit={handleAdd}`
- 速度: 60ms
- 視覚判断: `<input` の `placeholder=` 直前
- タイプ: ` value={text} onChange={(e) => setText(e.target.value)}`
- 速度: 60ms

### 4.6 ul に map で li を表示
- 視覚判断: `<ul className="space-y-2">` の直後
- タイプ:
  ```tsx
        {todos.map((todo) => (
          <li key={todo.id} className="flex items-center gap-2 p-2 border border-gray-200 rounded">
            <span className="flex-1">{todo.text}</span>
          </li>
        ))}
  ```
- 速度: 70ms

### 4.7 動作確認
- `Cmd+S` → `Cmd+Tab` → 待機 2 秒
- 入力欄をクリック → タイプ: `牛乳を買う` → Enter
- 待機: 1 秒
- 入力: `卵を買う` → Enter
- 待機: 1.5 秒
- 解説（ナレーション用）: 「追加できました。Reactが state の変化を見て自動で再描画しています」

---

## Scene 5: 完了トグル・削除（60 秒）

### 5.1 Cursor に戻る
- `Cmd+Tab`
- 待機: 0.3 秒

### 5.2 handleToggle と handleDelete を追加
- 視覚判断: `handleAdd` の直後
- タイプ:
  ```tsx
    const handleToggle = (id: number) => {
      setTodos(todos.map((t) => (t.id === id ? { ...t, done: !t.done } : t)));
    };
    const handleDelete = (id: number) => {
      setTodos(todos.filter((t) => t.id !== id));
    };
  ```
- 速度: 75ms
- 待機: 1 秒
- 解説（ナレーション用）: 「mapで一致したものだけ更新、filterで除外。元の配列は触らず新しい配列を作ります」

### 5.3 li の中身を拡張（チェックボックス + 削除ボタン）
- 視覚判断: `<li ...>` 内の `<span` を以下に置き換え
- 操作: `Cmd+F` → `<span className="flex-1">` → Esc
- 視覚判断: 該当 span のある行を選択
- タイプ（span を以下で置換）:
  ```tsx
            <input
              type="checkbox"
              checked={todo.done}
              onChange={() => handleToggle(todo.id)}
              className="w-4 h-4"
            />
            <span className={`flex-1 ${todo.done ? "line-through text-gray-400" : ""}`}>
              {todo.text}
            </span>
            <button
              onClick={() => handleDelete(todo.id)}
              className="px-2 py-1 text-sm text-red-500 hover:bg-red-50 rounded"
            >
              削除
            </button>
  ```
- 速度: 70ms

### 5.4 動作確認
- `Cmd+S` → `Cmd+Tab` → 待機 2 秒
- チェックボックスをクリック → 待機 1 秒（取り消し線表示）
- 削除ボタンをクリック → 待機 1 秒
- 解説（ナレーション用）: 「チェックで完了、削除も動きました」

---

## Scene 6: 編集機能（60 秒）

### 6.1 Cursor に戻る
- `Cmd+Tab`
- 待機: 0.3 秒

### 6.2 editingId と編集用 state を追加
- 視覚判断: `const [text, setText] = useState("");` の次の行
- タイプ:
  ```tsx
    const [editingId, setEditingId] = useState<number | null>(null);
    const [editingText, setEditingText] = useState("");
  ```
- 速度: 75ms
- 解説（ナレーション用）: 「『どの行を編集中か』と『編集中の文字列』を別の state で持ちます」

### 6.3 編集系ハンドラを追加
- 視覚判断: `handleDelete` の直後
- タイプ:
  ```tsx
    const startEdit = (todo: Todo) => {
      setEditingId(todo.id);
      setEditingText(todo.text);
    };
    const saveEdit = (id: number) => {
      setTodos(todos.map((t) => (t.id === id ? { ...t, text: editingText } : t)));
      setEditingId(null);
    };
  ```
- 速度: 75ms

### 6.4 li の表示を条件分岐
- 視覚判断: `<span className={...}>{todo.text}</span>` の行
- 操作: その span を `editingId === todo.id ? <input/> : <span/>` の三項演算子で置換
- タイプ（span 全体を以下で置換）:
  ```tsx
            {editingId === todo.id ? (
              <input
                type="text"
                value={editingText}
                onChange={(e) => setEditingText(e.target.value)}
                onBlur={() => saveEdit(todo.id)}
                autoFocus
                className="flex-1 px-2 py-1 border border-blue-300 rounded"
              />
            ) : (
              <span
                onDoubleClick={() => startEdit(todo)}
                className={`flex-1 cursor-pointer ${todo.done ? "line-through text-gray-400" : ""}`}
              >
                {todo.text}
              </span>
            )}
  ```
- 速度: 75ms
- 解説（ナレーション用）: 「ダブルクリックでinputに切り替えて、blur（フォーカスが外れたとき）に保存します」

### 6.5 動作確認
- `Cmd+S` → `Cmd+Tab` → 待機 2 秒
- todo をダブルクリック → input になる → 文字を変更 → 別の場所をクリック
- 待機: 1.5 秒
- 解説（ナレーション用）: 「ダブルクリックで編集、外をクリックで保存できます」

---

## Scene 7: 完成（15 秒）

### 7.1 全機能の動作確認
- 追加 → 編集 → 完了 → 削除 を一連で操作
- 各操作後 1 秒待機
- 解説（ナレーション用）: 「これで Todo アプリの完成です。useState だけで4機能を実現できました」

---

## カットすべき区間（編集時の参考）

| 区間 | 内容 | 推定時間 |
|---|---|---|
| Scene 2.4 | `npm install` 待機 | 約 30 秒 |
| Scene 2.5 | `tailwindcss` install 待機 | 約 15 秒 |

合計カット: 約 45 秒 → 撮影 6 分強 → 編集後 約 5 分

## 想定外への対応

- 開発サーバー起動失敗（ポート競合等）: 撮影中断、ユーザーに報告
- Cursor のファイル信頼ダイアログ: そのまま "Yes, I trust the authors" を選択（reset_cursor.sh で軽減）
- Tailwind v4 のバージョン不整合: 撮影中断、ユーザーに報告
