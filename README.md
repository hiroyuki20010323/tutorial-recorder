# Tutorial Recorder

> プログラミング教材動画の **撮影を半自動化** する [Claude Code](https://claude.com/claude-code) Skill。題材を 1 行渡すだけで、シナリオの Markdown と完成動画の `.mp4` が手元に残る。

## このマニュアルについて

- **対象読者**
  - **上司・意思決定者** — 価値判断とコスト見積もりをしたい人
  - **開発者** — 自分の Mac で実際に動かして検証したい人
- **利用シーン** — 教材動画の制作フローに半自動化を入れたい時、または Claude Code Skill の実装例として参考にしたい時
- **達成できること** — このリポジトリを `~/.claude/skills/` に配置し、Claude Code から `/tutorial-recorder` を起動すれば、Cursor の操作を録画した教材動画 1 本が `~/Movies/tutorial-recorder/` に出力される
- **最終更新日**: 2026-05-09 / **更新担当**: @hiroyuki20010323 / **次回見直し**: 2026-08-09（3 か月後）

---

## 1. 概要

### できること

| Input | Output |
|---|---|
| 題材を自然言語で 1 行（例: `React で Todo アプリを作るチュートリアル`） | (1) `scenarios/<日付>_<題材>.md` — シーン分割・キー操作・ナレーション用解説まで書かれた Markdown シナリオ<br>(2) `~/Movies/tutorial-recorder/<slug>_<時刻>.mp4` — Cursor 上の操作を逐字録画した完成動画（h264, 30fps） |

### 実例

「Tailwind 込みの Todo アプリを撮って」と頼むと、`npx create-vite` から `npm install`、ファイル編集、`npm run dev`、ブラウザ動作確認までの一連の流れが録画される。raw 約 10 分（編集後 約 5 分想定）。

### ステータス

実験的（experimental）。4 段階フロー（ヒアリング → シナリオ生成 → 確認 → 録画）は最初から最後まで通る。環境依存の制約は [`SKILL.md`](SKILL.md) Phase 4-0 にチェックリスト化済み。

---

## 2. 全体像

### 4 段階フロー

```mermaid
flowchart LR
  A[題材を1行渡す] --> B[Phase 1<br/>ヒアリング]
  B --> C[Phase 2<br/>シナリオ生成]
  C --> D[Phase 3<br/>ユーザー確認]
  D --> E[Phase 4<br/>録画実行]
  E --> F[mp4 出力<br/>＋ シナリオ履歴]
```

### 構成要素

| 部品 | 役割 |
|---|---|
| `SKILL.md` | 4 段階フロー定義 + Phase 4-0 Pre-flight チェックリスト + 事故早見表 |
| `design-principles.md` | 教材設計の指針（最初に完成形を見せる / 1 シーン 60 秒以内 / `EDIT_CUT_HERE` マーカー等） |
| `templates/*.md` | 共通操作パターン（Next.js セットアップ、useState 追加、Tailwind 適用など） |
| `scripts/*.sh` | bash ドライバ（`reset_cursor.sh` / `start_recording.sh` / `stop_recording.sh`） |
| `scenarios/*.md` | 生成済みシナリオの履歴。再撮影・差分実行に再利用 |
| `cliclick` + `osascript` | キーストローク・マウスクリックのエミュレーション |
| `ffmpeg avfoundation` | 画面全体を h264/mp4 に録画 |
| `screencapture` + Read tool | フォーカスや状態の視覚確認（録画中の進行判断） |
| 動的生成の `.vscode/settings.json` | Cursor の auto-pair / autoIndent / quickSuggestions を録画中だけ無効化 |

---

## 3. 事前準備

> 録画前に環境を整えないと `cliclick` が無音で失敗する。Phase 4-0 の Pre-flight チェック（[`SKILL.md`](SKILL.md) 参照）が **20 項目** あるが、**最低限以下の 4 つは必須**。

### 3.1 必須環境

| 項目 | 確認コマンド | 備考 |
|---|---|---|
| macOS | `sw_vers` | `cliclick` / `osascript` / `screencapture` / `ffmpeg avfoundation` が動く前提 |
| Cursor | `which cursor` | Claude Code を Cursor の統合ターミナルから起動する |
| cliclick | `which cliclick && cliclick -V` | 無ければ `brew install cliclick` |
| ffmpeg | `which ffmpeg` | 無ければ `brew install ffmpeg` |

### 3.2 権限設定（システム設定 → プライバシーとセキュリティ）

| 権限 | 対象アプリ | なぜ必要か |
|---|---|---|
| **アクセシビリティ** | Cursor | `cliclick` のキーストロークが届かない。`cliclick -V` 実行時に `WARNING: Accessibility privileges not enabled` が出る場合は未許可 |
| **画面収録** | Cursor | `ffmpeg` で録画しても黒画面になる |

> 注意: 権限を付与した後、**Cursor を再起動しない**。Claude Code は Cursor の中で動いているため、Cursor を閉じると Claude Code のセッションも終わる。「再起動」プロンプトが出ても **キャンセル** を選び、設定は次回起動時に反映させる。

### 3.3 入力ソース = ABC（最重要）

`cliclick` は IME（Kotoeri-Roman / Google IME-Roman など）配下の英字モードでは動かない。**純正の Latin キーボードレイアウト「ABC」を別途追加** する必要がある。

#### 追加手順

1. システム設定 → キーボード → 入力ソース → **編集...**
2. 左下の **+** をクリック
3. 左カラムから **English** を選択
4. 右カラムから **ABC** を選択（`U.S.` や `ABC - Extended` ではなく **ABC**）
5. **追加** → 閉じる
6. メニューバー右上の入力アイコン（`A` か `あ`）から **ABC** を選択
7. 同じ画面の **「ドキュメントごとに自動的に切替える」を OFF** にする（推奨）— ON のままだと録画中に勝手に IME に戻される

#### 確認コマンド

```bash
defaults read ~/Library/Preferences/com.apple.HIToolbox.plist AppleSelectedInputSources | head -6
```

`KeyboardLayout Name = ABC` が出れば OK。

### 3.4 環境準備チェックリスト

録画開始前に以下を全て満たすこと。

- [ ] `cliclick -V` で警告（`WARNING: Accessibility privileges not enabled`）が出ない
- [ ] `which ffmpeg` でパスが返る
- [ ] システム設定 → 画面収録 で **Cursor** にチェックが入っている
- [ ] 入力ソースの選択中が `KeyboardLayout Name = ABC`
- [ ] 「ドキュメントごとに自動的に切替える」が OFF（任意だが強く推奨）

---

## 4. インストール

### 4.1 リポジトリの配置

Claude Code の Skill ディレクトリ直下に clone する。

```bash
git clone https://github.com/hiroyuki20010323/tutorial-recorder.git \
  ~/.claude/skills/tutorial-recorder
```

### 4.2 起動確認

Cursor の統合ターミナルから Claude Code を起動し、以下を入力する。

```
/tutorial-recorder
```

または自然言語でも発動する：

```
React で Todo アプリの教材動画を撮って
```

Phase 1（ヒアリング）の質問が返ってくればインストール成功。

---

## 5. 使い方（4 段階フロー詳細）

### 5.1 Phase 1: ヒアリング

Claude Code が以下を質問する。明確に答える。

| 質問項目 | 例 |
|---|---|
| 機能の範囲 | 「Todo の追加・完了・削除のみ」 |
| 永続化 | 「localStorage を使う」 / 「メモリのみ」 |
| スタイリング | 「Tailwind CSS」 / 「素の CSS」 |
| 想定動画長 | 「編集後 5 分」 |
| 対象視聴者のレベル | 「React 初心者」 |

> 不足情報があると Phase 2 の質を下げる。「お任せ」と答えず、可能な限り具体的に答える。

### 5.2 Phase 2: シナリオ生成

Claude Code が `design-principles.md` と `templates/*.md` を読み、`scenarios/draft_<題材>_<日付>.md` にシナリオ Markdown を書き出す。

シナリオには以下が含まれる。

- ゴール（学習目標を 1 文）
- 所要時間（撮影想定 / 編集後想定）
- シーン分割（各 60 秒以内）
- 各シーンのキー操作・タイピング内容
- ナレーション用の解説（撮影時は無音、編集時にナレーションを乗せる前提）
- `EDIT_CUT_HERE` マーカー（インストール待機など本質的でない時間）

### 5.3 Phase 3: ユーザー確認

Claude Code がシナリオの要約を表示し、承認を待つ。以下を確認する。

- [ ] シーンの流れに違和感はないか
- [ ] カットしたいシーン、追加したいシーンはあるか
- [ ] 動画長の見積もりが想定と合うか

修正したい場合は「Scene 4 を削って」「編集機能は要らない」のように指示する。承認するまで録画は始まらない。

### 5.4 Phase 4: 録画実行

承認後、Claude Code が以下を順に実行する。

1. **Phase 4-0: Pre-flight チェック** — 20 項目の環境確認（[`SKILL.md`](SKILL.md) 参照）
2. `scripts/reset_cursor.sh` 実行 — 新規ワークスペース `/tmp/twsp/<時刻>` 作成 + 新 Cursor ウィンドウ起動
3. `scripts/start_recording.sh <題材スラッグ>` 実行 — `ffmpeg` 起動
4. シナリオの各シーンを順に実行（`cliclick` でタイピング、`screencapture` で進行確認）
5. `scripts/stop_recording.sh` 実行 — `ffmpeg` を SIGINT で停止
6. シナリオを `scenarios/<日付>_<題材>.md` にリネームして履歴化
7. ユーザーに完了報告（mp4 のパス、所要時間、`EDIT_CUT_HERE` 区間の一覧）

> **注意**: 録画中はキーボード・マウスを触らない。`cliclick` のキー入力に紛れる。Slack やメールの通知も DnD（Do Not Disturb）にしておくと安全。

### 5.5 録画完了後の成果物

| ファイル | 場所 | 用途 |
|---|---|---|
| 動画 | `~/Movies/tutorial-recorder/<slug>_<時刻>.mp4` | 編集ソフトに取り込んで `EDIT_CUT_HERE` 区間をカット、ナレーションを追加 |
| シナリオ | `~/.claude/skills/tutorial-recorder/scenarios/<日付>_<題材>.md` | 再撮影や差分撮影の元にする |

---

## 6. 完了チェックリスト

録画後に以下を確認する。

- [ ] mp4 ファイルが `~/Movies/tutorial-recorder/` に生成されている
- [ ] `ffprobe -v error -show_entries format=duration <mp4>` で再生時間が想定通り
- [ ] dev サーバー（`npm run dev` 等）が `pkill -f vite` で停止されている
- [ ] シナリオが `scenarios/<日付>_<題材>.md` にリネームされている（`scenarios/draft_*` が残っていないこと）
- [ ] 一時ワークスペース `/tmp/twsp/<時刻>` が不要なら削除した

---

## 7. トラブルシューティング

> 完全な事故早見表は [`SKILL.md`](SKILL.md) の「Phase 4-1 の典型的事故と対処早見表」を参照。以下は頻出 5 件の抜粋。

| 症状 | 原因 | 対処 |
|---|---|---|
| `cliclick t:` 実行時に `Sorry, cliclick cannot handle your keyboard layout` | 入力ソースが Kotoeri / Google IME など IME 系 | ABC を有効化＆選択（[3.3 節](#33-入力ソース--abc最重要)） |
| `cliclick t:` 通るのに何も入力されない | フォーカスが想定外（Cursor の New Agent パネル / 旧 Cursor ウィンドウ） | `screencapture -x /tmp/diag.png` で実画面確認 → `osascript` で AXRaise + 該当エリアをクリックして再フォーカス |
| typing したコードに `</button></span></li>...` が末尾に混入 | Cursor の AI が JSX 自動補完を発火 | typing 終了後に `cat <ファイル>` で disk 内容を確認 → 想定と違えば Write tool で disk を最終形に上書き → `Cmd+Shift+P` → `Revert File` で editor をリロード |
| `npm run dev` 後に Cursor 内蔵ブラウザが映らない | 後付けでは内蔵ブラウザが自動オープンしない | `open <URL>` で外部ブラウザ起動 → `osascript -e 'tell application "Safari" to activate'` で前面化 → `osascript -e 'tell application "Safari" to set URL of front document to "<URL>"'` で明示ナビゲート |
| 録画が想定の 1.5〜2 倍に伸びる | typing 速度（25–50ms/char）+ install 待機 + 試行錯誤の累積 | シナリオ生成時に raw 想定時間を「最終長 × 2」で見積もる。`EDIT_CUT_HERE` を install 待機・試行錯誤区間に多めに振る |

---

## 8. 参考資料 / 関連リンク

- [`SKILL.md`](SKILL.md) — 4 段階フローの完全仕様 / Phase 4-0 Pre-flight 全 20 項目 / 事故早見表
- [`design-principles.md`](design-principles.md) — 教材動画の設計指針（タイピング速度、シーン長、カットマーカー等）
- [`templates/`](templates/) — 共通操作パターン（Next.js セットアップ、useState 追加、Tailwind 適用、コンポーネント作成）
- [Claude Code 公式ドキュメント](https://docs.claude.com/claude-code) — Skill の仕組み・配置場所
- [cliclick GitHub](https://github.com/BlueM/cliclick) — キーストロークエミュレーションの仕様

---

## License

MIT — see [`LICENSE`](LICENSE).

---

<details>
<summary>📝 改訂履歴</summary>

- 2026-05-09: 初版作成（Markdown / GitHub 公開用 README）

</details>
