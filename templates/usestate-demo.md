# Template: useState の追加と動作確認

React コンポーネントに useState で状態を加える操作パターン。教材として一番頻出。

## 前提
- クライアントコンポーネント（`"use client"` 宣言済み、または page.tsx ではない）
- 編集対象ファイルが開かれている

## 操作ステップ

### 1. import を追加
- 操作: `Cmd+End` → `Cmd+↑` で先頭付近に移動
  もしくは `Cmd+P` でファイルを開き直して先頭から
- 視覚判断: 既存の import 文の最後に新しい行を追加

- タイプ: `import { useState } from "react";`
- 速度: 70ms（`useState` の前で 0.5 秒の "間" → 強調）
- Enter
- 待機: 1 秒

### 2. state を宣言
- 視覚判断: コンポーネント関数の先頭（return の上）にカーソル
- タイプ:
  ```
  const [{{state_name}}, set{{StateName}}] = useState{{type_param}}({{initial_value}});
  ```
  例: `const [todos, setTodos] = useState<Todo[]>([]);`
- 速度: 80ms（重要構文なのでゆっくり）
- 待機: 1 秒（視聴者に読ませる）

### 3. ハンドラ関数を追加
- タイプ:
  ```
  const handle{{ActionName}} = ({{params}}) => {
    set{{StateName}}({{update_logic}});
  };

  ```
  例: `const handleAdd = (text: string) => { setTodos([...todos, { id: Date.now(), text }]); };`
- 速度: 70ms

### 4. JSX に紐付け
- 視覚判断: return 内の対象要素にカーソル移動
- タイプ: `onClick={() => handle{{ActionName}}({{args}})}` など
- 速度: 60ms

### 5. state を表示する箇所も更新
- 視覚判断: 表示部分（`<ul>` や `<div>`）にカーソル
- タイプ:
  ```
  {{{state_name}}.map(({{item}}) => (
    <li key={{{item}}.id}>{{item_display}}</li>
  ))}
  ```
- 速度: 70ms

### 6. 保存と動作確認
- `Cmd+S`
- 待機: 0.5 秒
- `Cmd+Tab` でブラウザに切り替え
- 待機: 2 秒（ホットリロード）

### 7. 動作デモ
- 視覚判断: 入力欄やボタンを操作して動きを見せる
- 操作: 適切な要素をクリック → タイプ → Enter
- 待機: 各操作後 1.5 秒（変化を見せる "間"）

## カスタマイズ可能パラメータ
- `{{state_name}}`: state 変数名（例: count, todos, expenses）
- `{{StateName}}`: setter のサフィックス（PascalCase: Count, Todos, Expenses）
- `{{type_param}}`: TypeScript の型引数（例: `<number>`、`<Todo[]>`、空文字）
- `{{initial_value}}`: 初期値（0, [], "" など）
- `{{ActionName}}`: ハンドラ名のサフィックス（Add, Delete, Toggle など）
- `{{params}}`: ハンドラの引数
- `{{update_logic}}`: setter に渡す更新ロジック
- `{{args}}`: JSX から渡す引数
- `{{item}}`: map のアイテム変数名
- `{{item_display}}`: アイテムの表示内容

## 解説（ナレーション用テキスト案）
- 「`useState` で値を覚えさせます」
- 「現在の値と、それを更新する関数のペアが返ってきます」
- 「ボタンが押されたら setter を呼んで値を変えます。すると React が画面を更新します」
- 「state は直接書き換えず、setter を通して更新するのがルールです」
