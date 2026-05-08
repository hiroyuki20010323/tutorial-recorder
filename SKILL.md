---
name: tutorial-recorder
description: プログラミング初心者向け教材動画を半自動で撮影する。
  題材を自然言語で受け取り（例: 「Todoアプリを Next.js で作って」「家計簿アプリ作って」）、
  templates/ の操作パターンと design-principles.md の教材設計指針に基づいて
  操作シナリオを動的生成 → ユーザー確認 → Cursor を Computer Use で操作しながら
  ffmpeg で画面録画する。
  「教材動画を撮って」「<題材>のチュートリアル録画」「/tutorial-recorder ...」で発動。
allowed-tools: Bash, Read, Write, Glob
---

# Tutorial Recorder (Level 3: 動的シナリオ生成)

題材を受け取って操作シナリオをその場で構築し、確認を取ってから録画実行する。

## 4 段階フロー

### Phase 1: 題材ヒアリング

ユーザーから題材を受け取る。引数（`$1` 以降）または会話の文脈から拾う。

不足情報があれば **必ず質問してから次に進む**。デフォルトで埋めない。質問項目：

1. **機能の範囲**: 例「Todo追加・削除のみ」「編集・完了状態管理あり」「カテゴリ分類あり」
2. **永続化**: localStorage / なし / その他
3. **スタイリング**: Tailwind デフォルト / カスタム / shadcn/ui など
4. **想定動画長**: 3 分 / 5 分 / 10 分（編集後の目安）
5. **対象視聴者のレベル**: 「Reactのstate初学者」「JS基礎は分かる」など

回答を集めたら Phase 2 へ。

### Phase 2: シナリオ草案を生成

以下を順番に読み込む：

1. `design-principles.md` を Read して教材設計の指針を取得
2. `templates/*.md` を Glob して全テンプレートを読み込み
3. `scenarios/*.md` のうち最新 3 件を Read して過去の文体・粒度を参考にする

そのうえで、以下の構造で **シナリオ Markdown を生成** する：

```
# シナリオ: <題材>

**ゴール**: <学習目標を 1 文>
**所要時間（撮影）**: <推定>
**最終動画長**: <編集後>
**対象視聴者**: <レベル>

## Scene 1: <シーン名>（<秒数>秒）
### 1.1 <ステップ名>
- 操作: <具体的なキー操作 or タイプする内容>
- 待機: <秒数>
- 解説（ナレーション用）: <この瞬間に視聴者に何を理解させたいか>
...
```

**design-principles.md の指針を必ず守ること**。特に：
- 最初に完成形を見せる
- 1 シーンは原則 60 秒以内
- インストール待機は明示的に「EDIT_CUT_HERE」マーカーを入れる

生成したシナリオは `scenarios/draft_<題材>_<日付>.md` として **Write で保存** する。

### Phase 3: ユーザー確認（必須）

生成したシナリオの **要約**（各シーンのタイトルと長さの一覧）を会話に表示し、以下を質問：

- 流れに違和感はないか
- カットしたいシーン、追加したいシーンはあるか
- 動画長の見積もりが想定と合うか

修正要望があれば draft ファイルを編集してから再確認。**承認を得ずに録画開始しない**。

### Phase 4: 録画実行

承認後、以下を **必ずこの順番で**：

#### Phase 4-0: Pre-flight チェック（録画開始前に必須）

過去に「環境前提が満たされていないまま録画を始めて空回りする」事故があった。
以下を **start_recording.sh より前に** 一つずつ確認する。失敗したら録画を始めず、
ユーザーに具体的な対処を依頼してから再開する。

1. **アクセシビリティ権限**: `cliclick -V 2>&1 | head -3` を実行し、
   `WARNING: Accessibility privileges not enabled` が **出ない** こと。
   出る場合: ユーザーに「システム設定 > プライバシー > アクセシビリティ で
   **Cursor** を許可」と依頼。`cliclick` 自体や Terminal は対象外（cliclick は CLI で
   親アプリの権限を引き継ぐ仕様）。
2. **画面収録権限**: 同じく System Settings > 画面収録 に Cursor を追加。
   無いと ffmpeg は黒画面 or 真っ暗を撮る。Cursor は再起動しない（claude が落ちる）。
3. **入力ソース = ABC（英語）**: `cliclick t:"hello"` が成功するか
   smoke test。日本語/かな入力ソースでは `cliclick: Sorry, cliclick cannot handle
   your keyboard layout, so emulating typing is not possible.` で固まる。
   失敗したら、ユーザーに「入力ソースを ABC に切替」を依頼。
4. **Cursor の AI 補完オフ**: AI suggestion / Tab completion がオンだと
   typing 中に勝手に候補が確定して文字列が壊れる。
   Settings > Cursor Tab / Cursor Composer で Suggestion を一時 Off。
   ユーザーに依頼する場合は具体的な設定パスを示すこと。
5. **画面で実状を確認できる**: `screencapture -x /tmp/diag.png` で
   いつでもスクリーンショット取得可。Read ツールで画像を見てから次の操作を決められる。
   Phase 4-0 と Phase 4-1 中に **「視覚で確認できないなら確認する手段を
   作る」** をデフォルトに。
6. **複数 Cursor ウィンドウのフォーカス問題**: Skill は「ユーザーが操作中の
   Cursor ウィンドウ」と「reset_cursor.sh で開く新ワークスペース用の Cursor ウィンドウ」
   の **2 つの Cursor ウィンドウが共存** する前提で動く。`open -a Cursor <path>` は
   **同じパスのウィンドウを再利用** するため、固定パス `/tmp/tutorial_workspace` だと
   stale なタブが残ったまま再利用される。`reset_cursor.sh` は **タイムスタンプ付きの
   ユニークパス** `/tmp/twsp/HHMMSS` を使う設計に直してあり、毎回新規ウィンドウが開く。
7. **新 Cursor ウィンドウは「New Agent」パネルが自動展開される**: フォーカスが
   Agent 入力欄に取られているため、Cmd+J を送っても Agent 側で intercept されて
   ターミナルが開かない。**reset_cursor 直後に Agent パネルの X ボタン
   （右側パネルの上部、約 (1057, 86) で 1470x923 ウィンドウ時）をクリックして
   閉じてから** Cmd+J → 中央エディタクリック → ターミナル下部クリックで
   フォーカスをターミナルへ移す。位置は画面解像度に依存するので
   `screencapture` で都度確認すること。
8. **cliclick の `_`（アンダースコア）非対応**: ABC レイアウトでも cliclick は
   underscore のキーコードが取れない（`Unable to get key code for _`）。
   smoke test も本番のシェルコマンドも、**パスやファイル名から `_` を排除** する
   （例: `tutorial_workspace` → `twsp`）。どうしても必要なら `osascript ...
   keystroke` に切替。
9. **入力ソースは録画直前に毎回確認**: ユーザーが ABC を一度有効化しても、
   会話で日本語を打つたびに macOS の per-app 自動切替で **Kotoeri Japanese に
   勝手に戻る**。Phase 4-0 を再走行するたびに `defaults read
   ~/Library/Preferences/com.apple.HIToolbox.plist AppleSelectedInputSources` で
   `KeyboardLayout Name = ABC` を確認する。違えばユーザーに ABC 切替を依頼。
   ユーザーへの恒久対策アドバイス: **システム設定 → キーボード → 入力ソース →
   「ドキュメントごとに自動的に切替える」を off** にしてもらうと再発しなくなる。
10. **ABC は別系統の入力ソース**: ユーザーが「英語にした」と言っても、
    `Kotoeri.RomajiTyping (Roman)` や `Google 日本語入力 (Roman)` は **IME 配下の
    英字モード**で、cliclick は IME 系を一律弾く。`com.apple.keylayout.ABC` という
    純正キーボードレイアウトを別途追加する必要がある（システム設定 → キーボード →
    入力ソース → 編集 → + → **English** → **ABC**）。`KeyboardLayout Name = ABC`
    が選択中であることを確認するまで信用しない。
11. **smoke test の手順**：
    ```
    ~/.claude/skills/tutorial-recorder/scripts/reset_cursor.sh
    sleep 4
    WS=$(cat /tmp/tutorial_recorder_workspace)
    screencapture -x /tmp/diag.png   # 画面状態を確認 → New Agent パネルの位置把握
    # 必要なら Read ツールで /tmp/diag.png を見る
    cliclick c:140,82                # New Agent X クリック（左/右どちらに出るかは Cursor 状態依存）
    sleep 0.5
    cliclick c:735,400               # 中央エディタクリック（フォーカス確保）
    sleep 0.5
    osascript -e 'tell application "System Events" to keystroke "j" using {command down}'
    sleep 1.5
    cliclick c:735,750               # ターミナルパネル中央クリック（底部全幅レイアウト時）
    sleep 0.5
    cliclick -w 50 t:"echo SMOKE > marker" kp:return
    sleep 1.5
    cat "$WS/marker"                 # "SMOKE" が出たら通過
    ```
12. **エディタ typing 用の workspace 設定**: シナリオで App.tsx などのソースを
    cliclick で typing する場合、**録画前に `<workspace>/.vscode/settings.json` を
    Write tool で生成** して以下を全部 off にする（Cursor は workspace 設定を
    リアルタイム反映する）：
    ```json
    {
      "editor.autoClosingBrackets": "never",
      "editor.autoClosingQuotes": "never",
      "editor.autoIndent": "none",
      "editor.tabCompletion": "off",
      "editor.suggestOnTriggerCharacters": false,
      "editor.acceptSuggestionOnEnter": "off",
      "editor.quickSuggestions": { "other": "off", "comments": "off", "strings": "off" },
      "editor.formatOnType": false,
      "editor.formatOnPaste": false
    }
    ```
    todo-app など subfolder にも同じ settings をコピーしておくと安全。
13. **AI Tab 補完を切っても残る auto-injection**: 上記 12 の workspace 設定で
    quickSuggestions などを切っても、Cursor の **JSX auto-close tag 機能** や AI が
    typing 完了後に末尾へ閉じタグを差し込むケースが残る（観測例: typing 直後の
    `</button></span></li></ul></button></form></div></div>` 自動挿入）。
    対処: **typing 終了後に必ず disk と editor buffer の差分確認**（`cat` で disk
    内容を確認 → editor buffer がズレていれば Write tool で disk を最終形に
    上書き → Cmd+Shift+P → "Revert File" で editor をリロード）。
14. **window-level ショートカット（Cmd+W / Cmd+S 等）が旧 claude-host Cursor へ
    漏れる事故**: `osascript ... keystroke` は **frontmost の Cursor ウィンドウ** に
    送られる。何らかの拍子で旧 Cursor が前面に来ていると、Cmd+W は「claude が
    動いている旧 Cursor の close 確認ダイアログ」を出してしまう（誤って Close を
    押すと claude プロセス即死）。**毎回の window-affecting キーストロークの前に**
    AXRaise で対象ウィンドウを明示的に raise する：
    ```
    osascript <<'EOF'
    tell application "System Events"
      tell process "Cursor"
        set frontmost to true
        set targetWin to first window whose name contains "<workspace_basename>"
        perform action "AXRaise" of targetWin
      end tell
    end tell
    EOF
    ```
    確認用に `name of front window` を取って合致を verify。
15. **Cmd+A 失敗 = focus が想定外の場所に行ってる兆候**: editor で Cmd+A しても
    全選択されない、Delete しても消えない場合、ほぼ確実に **frontmost が違う
    ウィンドウ**（旧 Cursor だったり、ファイルツリーパネルだったり）。盲打ちで
    試行錯誤せず、`screencapture` を撮って Read で確認 → AXRaise で目的窓を
    再 front 化 → 再試行。
16. **エディタ buffer の強制リロード**: 外部から（Bash や Write tool で）ファイルを
    truncate / 書き換えても、Cursor のエディタ buffer は自動でリロードしない（
    特に "unsaved changes" 状態だと頑なに守る）。**`Cmd+Shift+P` → "Revert File"**
    が確実：
    ```
    osascript -e 'tell application "System Events" to keystroke "p" using {command down, shift down}'
    sleep 0.8
    cliclick -w 30 t:"Revert File"
    sleep 0.5
    osascript -e 'tell application "System Events" to key code 36'
    ```
17. **Cursor 内蔵ブラウザを後付けで開く確実な手順**:
    - `create-vite` の `Yes` 選択経路だと内蔵ブラウザが自動で開く（最も簡単）
    - `npm run dev` を後付けで叩いても開かない。`Shift+Cmd+B` を試しても
      Cursor の bind がそのコマンドに割り当てられていないことがあり、無反応
    - 確実な経路: **コマンドパレット経由で明示**
      ```
      osascript -e 'tell application "System Events" to keystroke "p" using {command down, shift down}'
      sleep 0.8
      cliclick -w 30 t:"Browser: Open URL"   # またはご利用の Cursor でのコマンド名
      sleep 0.3
      osascript -e 'tell application "System Events" to key code 36'
      ```
    - 内蔵ブラウザが動かない時のフォールバックは **外部ブラウザ + 明示的ナビゲート**:
      ```
      open http://localhost:5173        # Safari/Chrome がバックグラウンドで起動
      sleep 3
      osascript -e 'tell application "Safari" to activate'   # 前面化
      sleep 1
      # Safari が「最後に開いていたタブ」を見せて localhost に飛ばないことがある。
      # その場合は明示ナビゲート:
      osascript -e 'tell application "Safari" to set URL of front document to "http://localhost:5173"'
      ```
    - 上記を **シナリオ生成時にあらかじめ織り込む**（録画中に試行錯誤するとカット必至）
18. **cliclick が typing 不可能な文字**: ABC レイアウトでも cliclick はキーコードを
    取れない文字がある。観測されたもの:
    - `_` (underscore) — 確定
    - 日本語/中国語/韓国語など IME を要する文字 — 確定
    回避: 教材コードでは **これらを使わない設計** にする（変数名は kebab/camel、
    UI ラベルは英語化）。どうしても必要なら `osascript ... keystroke` で
    typing 部分だけ代替するか、その箇所だけ clipboard paste（`pbcopy` + `Cmd+V`）。
19. **録画長は計画より大幅に伸びる前提でシナリオを組む**: cliclick typing で
    フル走破した実績では、想定 5 分のシナリオが **9〜10 分の raw 録画**に
    なった（観測値: 9:24）。要因は ① typing 速度（25〜50ms/char）が人間より遅い、
    ② create-vite + npm install + tailwind install の合計で 1〜2 分のデッド時間、
    ③ 内蔵ブラウザ不発 → Safari 前面化等の試行錯誤で 30 秒〜1 分。
    対策:
    - **シナリオ生成（Phase 2）の段階で raw 想定時間を「最終長 × 2」で見積もる**
    - **EDIT_CUT_HERE をデッド時間（npm install / scaffolding / インストール待機）
      に必ず振る**
    - 画面切替・ブラウザ前面化など「試行錯誤の余地がある区間」は `EDIT_CUT_HERE`
      予約で短くカットする想定にする
    - ユーザーへの報告では **「raw 何分 → 編集後何分」を両方明示**
20. **フォールバック方針**: 上記が満たせないとき、`cliclick` / `osascript keystroke`
    でのリアルタイムタイピングは諦め、以下のサーバーサイド実行に切替えてユーザーに
    「タイピング動画ではなく完成までのタイムラプスになる」旨を **事前に通告** する：
    - 全コマンドは Bash ツールから直接実行
    - ファイル生成は Write ツール
    - `cursor -r <file>` で新 Cursor のエディタに完成済みファイルを開く
    - `open http://localhost:5173` でブラウザを起動
    - Cursor のファイルツリー差分とブラウザ表示が録画に映る
    この経路では「段階的に typing → 動作確認 → 段階的に拡張」というシナリオの
    構造は再現できないため、**シナリオの大半を編集（カット/再撮）前提** で残すと
    伝える。

#### Phase 4-1: 録画

1. `scripts/reset_cursor.sh` を実行（ワークスペース初期化）
2. **Phase 4-0 をここで全部実施**（特に #9〜#12 を毎回確認）
3. `scripts/start_recording.sh <題材スラッグ>` を実行
4. シナリオの各 Scene の各ステップを実行
   - 入力ソースが ABC で AI 補完オフなら: `cliclick -w <速度ms> t:"<text>"` でタイピング
   - キー入力: `cliclick kp:return`、`cliclick kd:cmd t:"j" ku:cmd`
     （`cliclick` で typing が壊れるなら `osascript ... keystroke` に切替）
   - **window-affecting なショートカット（Cmd+W / Cmd+S / Cmd+Q）の前は
     必ず AXRaise で対象ウィンドウを明示**（Phase 4-0 #14）
   - 視覚判断（フォーカス移動、ダイアログ対応）: `screencapture` + Read で
     現状確認してから次の操作。盲打ちしない
   - **エディタ typing 後は disk vs buffer の差分確認**（Phase 4-0 #13）。
     ズレていれば Write で disk 上書き → Revert File で editor 同期
5. 完了または失敗時に **必ず** `scripts/stop_recording.sh` を実行
6. dev サーバーをバックグラウンドで動かした場合は **明示的に停止**（`pkill -f vite` 等）
7. draft ファイルを `scenarios/<日付>_<題材>.md` にリネームして履歴化
8. ユーザーに報告（出力パス、所要時間、シナリオ名、EDIT_CUT_HERE 区間、
   実際にどこまで再現できたか — 特にフォールバックを使った場合は **「シナリオ通りに
   は撮れていない」と明示**。AI による末尾自動挿入や buffer ズレで「録画には残った
   が disk は別物」状態になっていたら、その旨も明示）

#### Phase 4-1 の典型的事故と対処早見表

| 症状 | 想定される原因 | 対処 |
|---|---|---|
| `cliclick t:` が `Sorry, cliclick cannot handle your keyboard layout` で失敗 | 入力ソースが Kotoeri / Google IME など IME 系 | ABC を有効化＆選択（4-0 #10）|
| `cliclick t:` 通るのに marker file が作られない | フォーカスがターミナルではなく別パネル（New Agent / 編集領域 / 旧 Cursor） | `screencapture` で実状確認 → AXRaise + click 再焦点（4-0 #14, #15）|
| Cmd+A → Delete でエディタが消えない | 旧 Cursor 側へキーストロークが行っている | AXRaise で新 Cursor を raise（4-0 #14）|
| ファイル close ダイアログがいきなり出る | Cmd+W が claude-host 側 Cursor に飛んだ | **絶対に Close を押さず Esc で dismiss**（4-0 #14）|
| typing したコードに余計な閉じタグや候補語が混入 | JSX auto-close / AI の事後挿入 | disk vs buffer 差分確認 → Write で disk 修正 → Revert File（4-0 #13）|
| `npm run dev` を typing したのに Cursor 内蔵ブラウザが映らない | 内蔵ブラウザは後付けでは開かない／`Shift+Cmd+B` も無反応のことあり | `open URL` で外部ブラウザ → `osascript ... activate` + `set URL of front document` で明示ナビゲート（4-0 #17）|
| `open URL` で Safari は出たが home ページが映る | Safari は最後の状態を見せる仕様。URL 引数を素直に開かない時がある | `tell application "Safari" to set URL of front document to "<url>"` で強制ナビゲート（4-0 #17）|
| typed 内容に `_` が抜ける / 日本語が抜ける | cliclick がキーコード取れない文字 | パス・ラベルから除外。必要なら osascript keystroke or pbcopy+Cmd+V（4-0 #18）|
| 録画が想定の倍以上に伸びる | typing 速度・install 待機・試行錯誤の累積 | Phase 2 のシナリオで raw 時間を「最終長 × 2」で見積もる、EDIT_CUT_HERE を増やす（4-0 #19）|

## エラーハンドリング

- どの段階で失敗しても録画停止は **必ず** 実行
- Cursor が応答しない場合: **絶対に Cursor を kill しない**。Skill は Cursor 内
  ターミナルから起動されている前提なので、Cursor を強制終了すると claude プロセスも
  道連れになる。ユーザーに状況を報告して中断する
- 想定外のダイアログ（更新通知など）が出た場合: ユーザーに報告して中断する
  選択肢を勝手に決めない
- Phase 4-0 の smoke test で失敗したのに気付かないまま進めない。
  「視覚で確認できないなら必ず side-effect で確認する」（marker file など）

## カスタマイズ

- 共通の操作パターンが templates/ にない場合、シナリオ生成中に新しい部品を抽出して
  `templates/<名前>.md` として Write で保存（次回以降の再利用のため）
- 同じ題材で再撮影する場合、過去の `scenarios/<日付>_<題材>.md` を読み込んで差分実行
