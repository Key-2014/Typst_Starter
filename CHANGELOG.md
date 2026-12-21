# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and this project adheres to [Semantic Versioning](https://semver.org/).

---

## [2.9.0] - 2026-12-21

### Added

- **Starter Package v2.9.0 (`package/starter/2.9.0/`) — 理系参考文献組版・未引用文献制御・見出しスケール統一**
  - **組込み物理学向け引用スタイル (`cite-style: "physics"` 既定) & 文献欄整形 (`utils.typ`, `report.typ`, `thesis.typ`, `slide.typ`)**: APS / JPSJ に準拠した組み込み `physics` CSL（`[1]` 引用＋論文タイトル・太字巻数・年号・`author` 置換・学位論文・会議録・Web 等対応）を新設して既定化し、`sup-bracket` も同ベースへ統合。さらに文献欄の日本語/英語混在整形（和文文献の `博士論文` / `修士論文`・`and` 除去・`版` 表記、核種/化学式の上下付き・`\mathrm`/`\text`/`\url` 展開、日本語斜体抑止、行間/列間隔調整）を追加（従来の `"ieee"` も `cite-style: "ieee"` で継続利用可能）
  - **未引用文献・全件出力制御 (`#nocite`, `bib-full`) & `typ-nocite` スニペット (`utils.typ`, `lib.typ`, `report.typ`, `thesis.typ`, `slide.typ`, `project-template/.vscode/typst.code-snippets`)**: LaTeX `\nocite` 相当の公開ヘルパー `#nocite(..keys)`（`<key>` ラベル / `"key"` 文字列 / 配列対応）と `bib-full: false` オプションを追加し、非表示引用（`form: none`）で和文アキや `color-links` 着色が誤発火しないよう保護
- **VS Code 推奨 Typst 設定 & 拡張機能レコメンド (`project-template/.vscode/`, `installer/editors.go`, `scripts/install-package.ps1`)**:
  - `project-template/.vscode/extensions.json`（`myriad-dreamin.tinymist`）を追加し、`settings.json` およびインストーラー/スクリプトの非破壊マージ（既存ユーザー上書き保護・厳密冪等）対象を 5 項目（`editor.quickSuggestions.strings`, `editor.wordWrap`, `editor.wrappingIndent`, `editor.suggest.snippetsPreventQuickSuggestions`, `editor.tabSize`）へ拡張

### Changed

- **LaTeX 基準の見出し・タイトルスケール統一 (`report.typ`, `thesis.typ`, `utils.typ`)**: `report` / `thesis` の各見出しレベル、タイトル/サブタイトル、`thesis-abstract` / `thesis-toc` 見出し、および `bib-heading-size` を `font-size` 基準の LaTeX（`jsarticle` / `jlreq`）比率で算出するよう統一
- すべての Examples (`examples/`)、初期テンプレート (`project-template/`)、スニペット、インストーラー (`installer/`)、スクリプト (`scripts/`)、CI (`.github/workflows/ci.yml`)、ドキュメントを `2.9.0` に更新

### Fixed

- **表示ブロック直後の継続行インデント抑制拡張 (`utils.typ`)**: `suppress-eq-indent` を箇条書き・番号付きリスト・用語リスト（ネストやリスト内数式含む）、引用ブロック（`#quote(block: true)`）、コードブロック（`raw(block: true)`）直後の空行なし継続行にも対応させ、`#noindent` 併用時の二重負インデントを防止

---

## [2.8.0] - 2026-12-08

### Added

- **Starter Package v2.8.0 (`package/starter/2.8.0/`) — 日本語美文書組版・学位論文・レポート機能の大幅拡充**
  - **和欧光学バランス・仮想ボディ行リズム (`font-size: 10.5pt`, `ja-scale: 0.94`, `covers: "latin-in-cjk"`)**: 欧文と和文の見かけの大きさを光学的に均等化し、`top-edge` / `bottom-edge` の統一と引き締めた行送り（`0.72em` / `0.75em`）・余白設計（上下 `26mm`/`30mm`）を導入（`fonts.typ` の `_raw-font-family` 重複定義も整理）
  - **強調・キャプション様式オプション (`strong-font`, `caption-style`)**: `*強調*` をゴシック太字、` _強調_ ` を和文ゴシック正体／欧文斜体（数式フォント保護）とし、`caption-style`（`"mincho"` 既定 / `"gothic"` / `"colon"`）を追加
  - **目次・本文キャプション使い分け (`#flex-caption`)**: `#flex-caption(short, long)` により、目次（図目次・表目次）では短い見出し・本文では詳細な説明を自動切替
  - **長表のページ分割対応とフロート制御 (`table-breakable`, `#with-table-break`, `float-figures`)**: 既定では短表や図が節をまたがない安全な非分割インライン配置（`table-breakable: false`, `float-figures: none`）としつつ、`table-breakable: true` や `#with-table-break(true)` で `booktabs` / `aps` 複線 / `grid` 表のヘッダ反復付きページまたぎに対応し、`float-figures: "auto"` オプトイン時は章頭・タイトル直上・同頁見出し直上への飛び出しを防ぐボトムフロートガードを適用
  - **学位論文組版の完成度向上 (`thesis.typ`)**: 章開始ページを LaTeX `plain` 様式（ヘッダなし・フッタ中央ページ番号）化、`twoside` 時の偶数ページ=章／奇数ページ=節ヘッダ切替、`chapter-style`（`"block"` 既定 / `"inline"`）、レベル 4 見出し、`lang: auto` による `thesis-cover` / `thesis-abstract` / `thesis-toc` / `thesis-acknowledgments` の言語自動継承、図表目次ドットリーダーとラベル幅の調整
  - **レポート機能拡張 (`report.typ`)**: `paper`, `margin`, `subtitle`, `affiliation`, `abstract`, レベル 1〜4 見出し階層、ドットリーダー付き `#outline()`、および共用 `#start-appendix()`（`utils.typ` へ統合）に対応
  - **引用スタイル追加 (`"aip"`, `"sup-bracket"` `^[1]`) & 文献欄整形 (`9.5pt`)**: 既定 `"ieee"` を維持しつつ、物理学系向け上付き引用スタイルとタイポグラフィ整形を追加（`slide.typ` 含む）
  - **閲覧向けリンク着色 (`color-links`) & 校閲用行番号 (`line-numbers`)**: 電子提出用（`thesis(binding: "digital")` では `auto` により既定 ON）のリンク・引用着色と、見出し・図表等を除外した余白行番号オプションを追加

### Changed

- すべての Examples (`examples/`)、初期テンプレート (`project-template/`)、スニペット、インストーラー (`installer/`)、スクリプト (`scripts/`)、CI (`.github/workflows/ci.yml`)、ドキュメントを `2.8.0` に更新
- `examples/07_Thesis/main.typ` の手動表罫線上書きを削除し、組込みの `booktabs` 既定スタイルを直接利用するよう整理

### Fixed

- `thesis-abstract` の中央ブロック配置のずれおよび `thesis` ヘッダ補助関数の変数シャドウイングを修正

---

## [2.7.0] - 2026-12-07

### Added

- **Starter Package v2.7.0 (`package/starter/2.7.0/`) — 日本語学術組版のさらなる LaTeX 準拠強化**
  - **物理学論文向け表スタイル (`table-style` & `#with-table-style`)**: すべての `table` セル内の両端揃え・1字下げを解除して狭いセルでの文字間間延びを解消するとともに、`report` / `thesis` に `table-style`（`"booktabs"` 三本線既定 / `"aps"` 上下二重線 / `"grid"` 全格子線）を追加し、公開関数 `#with-table-style()` で局所切替に対応（`stroke:` 明示表は互換維持）
  - **脚注スタイル (`footnote-style`) & ぶら下げ揃え**: `footnote.entry` を `9pt`・区切り線 `35%`・番号後ろ揃えのぶら下げ組にし、数式累乗との混同を避けるため日本語では `"paren"`（`1)` 形式）を既定に設定（`"super"` 上付き切替可）
  - **参考文献引用の間隔調整 & `cite-style`**: `@key` / `#cite(...)` 前後の和文語との境界に `0.25em` の微細アキ（句読点直前は `0pt`）を自動挿入し、`cite-style`（`"ieee"` 既定 / `"aps"` 短縮指定等）に対応
  - **`twoside` 時の右ページ章開始 (`thesis.typ` の `chapter-start`)**: `binding: "twoside"` 時に第1見出し章および本文 1 ページ目を自動で奇数（右）ページ開始（`"odd"` 既定 / `"any"` / `"even"` 切替可）とし、挿入される白紙ページのヘッダー・フッターを自動非表示化

### Changed

- **図表・コード・リスト・数式ウェイト・引用ブロックの仕上げ (`utils.typ`, `report.typ`, `thesis.typ`)**:
  - **図表まわりと本文の分離**: `figure` の上下余白を `1.6em`、図・キャプション間隔を `0.8em`、キャプション文字を `10pt` レギュラー（`leading: 0.65em`）に統一し、本文との境界を明確化
  - **数式ウェイト統一 (`weight: "regular"`)**: Typst 数式モードの既定ウェイト `450` を本文と同じ `400`（Regular）へ揃え、本文の英数字・和文と数式内リテラル（`$"AB"$` / `$1$` / `$"..."$`）の太さズレを解消
  - **`raw` コード表示の整備**: 等幅フォントに `Harano Aji Gothic` フォールバックを追加して日本語コメントの明朝混在を解消し、インラインピルと枠付きコードブロックを設定（`punctuation` 指定時の `raw` 保護も維持）
  - **箇条書き・別行立て数式・引用ブロック**: `list` / `enum` に `0.5em` インデント、別行立て数式に `above/below: 1.2em`、ブロック `quote` に左罫線・字下げ解除・出典右寄せを適用
- すべての Examples (`examples/`), 初期テンプレート (`project-template/`), スニペット, インストーラー (`installer/`), スクリプト (`scripts/`), CI (`.github/workflows/ci.yml`), ドキュメントを `2.7.0` に更新

---

## [2.6.0] - 2026-12-07

### Added

- **Starter Package v2.6.0 (`package/starter/2.6.0/`) — 日本語学術組版の大幅強化 & Modern Academic スライドテーマ**
  - **ゴシック見出しデフォルト & 切替オプション (`heading-font`)**: 日本語文書のタイトル・見出し（および論文の概要・目次見出し）の既定を原ノ味角ゴシック体とし、`heading-font: "mincho"` で明朝体への切替に対応
  - **句読点スタイルのグローバル切替 (`punctuation`)**: `report` / `thesis` / `slide` に `punctuation`（`auto` / `none` 無変換，`"，．"`，`"、。"`，`"，。"`，`"、．"`）を追加し，コードブロック（`raw`）・小数・欧文を保護しつつ出力句読点を一括統一可能に
  - **節連動の図表番号切替 (`report.typ` の `figure-numbering`)**: 通し番号 `"1"`（既定）と節リセット `"1.1"` の切替および相互参照の自動追従に対応
  - **Modern Academic スライドテーマ刷新 (`slide.typ`)**: 外部テーマ依存を廃し Touying 0.8.0 コア上に自作テーマ（プログレスバー・セクション番号付きパンくずヘッダー・統一ネイビー配色・`#focus-slide`・`equation-numbering` 対応）を実装（従来の `#show: slide.with(...)` 互換を維持）
  - **PDF ドキュメントメタデータ & 地域ロケール (`region: "jp"`)**: `set document(title, author, date)` の自動抽出と日本字形（`region: "jp"`）指定を追加

### Changed

- **日本語組版・アキ・見出し・キャプション品質の向上 (`utils.typ`, `report.typ`, `thesis.typ`, `slide.typ`)**:
  - 和文文字とインライン数式 `$...$`・`#u()`・`#ce()` の境界を四分アキ（`0.25em`），句読点・全角括弧隣を `0pt` に自動正規化（LaTeX の `\xkanjiskip` 相当）
  - `@ref` 直前後の不要スペースおよびソース改行由来の全角間空白を自動除去（人名等の意図的半角スペースや並列引用は維持）
  - 日本語文書での参照・キャプション表記を理系標準（`1章` / `3.1節` / `付録A` / `式(1.1)` / `図1.1` / `表1.1`）へ統一し，`thesis.typ` の接頭辞判定を `lang` に一本化
  - 見出し番号とタイトルの間隔を `0.8em` に拡張して複数行見出しをぶら下げインデント化し，見出しのページ末孤立防止（`sticky: true`）を適用
  - 図表キャプションを「1行中央揃え／複数行ぶら下げインデント」へ改善
  - 字下げ有効時の段落間隔を `leading` と同一に設定し，英語文献（`show bibliography`）を `lang: "en", region: none` で統一
- すべての Examples (`examples/`), 初期テンプレート (`project-template/`), スニペット, インストーラー (`installer/`), スクリプト (`scripts/`), CI (`.github/workflows/ci.yml`), ドキュメントを `2.6.0` に更新

### Fixed

- **`#u()` の書体統一・無空白記法対応・`dot` 表記インライン化 (`utils.typ`)**: `#u("9.8m/s")` や `#u("25℃")` に対応し（`#u("1/s")` は純単位として維持），`dot` 表記が別行ブロック化しないよう修正のうえ常にインライン数式として出力
- **`datetime` の自動フォーマット (`utils.typ`, `report.typ`, `thesis.typ`)**: `report(date: ...)` と `thesis-cover(date: ...)` に `datetime` を渡した場合も `YYYY年M月D日` / `Month D, YYYY` に自動整形

---

## [2.5.0] - 2026-12-01

### Added

- **Starter Package v2.5.0 (`package/starter/2.5.0/`) — 初心者向けに厳選した機能追加**
  - **学位論文の謝辞コンポーネント (`thesis.typ`, `common.typ`)**: 章番号なしで目次・ランニングヘッダーに自動連動する `#thesis-acknowledgments()`（英式綴り別名 `#thesis-acknowledgements`）と `typ-acknowledgments` / `typ-ack` スニペットを追加
  - **タイトル付き強調ボックス (`utils.typ`)**: `showybox` の複雑なオプションを隠蔽したシンプルな `#tbox(title: "...")[...]` マクロと `typ-tbox` スニペットを追加
  - **複合記号ヘルパー (`utils.typ`)**: `#pm`（±）および `#mp`（∓）を追加
- **初心者向けドキュメントの全面改訂 (`README.md`, `project-template/README.md`, `examples/README.md`, `learning/README.md`)**
  - `README.md` 冒頭に「最短スタートガイド（全体マップ）」を追加し、必須 4 ステップと任意設定（Typst CLI・原ノ味フォント・GitHub）を明確に分離
  - PowerShell / ターミナルの開き方、インストール後の開き直し案内、原ノ味フォントの `.otf` 個別ダウンロード手順、スニペット一覧、PDF 書き出し手順（`Typst: Export PDF`）、トラブルシューティングを追加
  - インストーラーが生成する作業フォルダ内ガイド（`project-template/README.md`）を `2.5.0` 前提の初心者向け手順へ刷新し、親ディレクトリ相対リンク切れを解消

### Changed

- **コードブロック図の `図` / `Fig.` 統一 (`report.typ`, `thesis.typ`, `slide.typ`)**: `#figure(```...```)` を `kind: image` に統一し、通常の図と連番・下キャプション・図目次登録を共有（`typ-png` / `typ-code` は `<fig:...>`、`typ-table` は `<tab:...>` に統一）
- **外部パッケージの内部カプセル化 (`common.typ`, `utils.typ`, `lib.typ`)**: `unify` / `whalogen` / `showybox` を `utils.typ` のプライベートインポート＋薄いラッパー（`#num`, `#qty`, `#unit`, `#ce`, `#showybox`）へ集約し、`lib.typ` からの公開 API 互換性を維持
- **意図的な非導入（設計判断）**: 高度な数式モード拡張（`@preview/equate` 依存や数式内独自マーカー等）は初心者向けテンプレートのシンプルさと保守性を優先して見送り、従来の直感的な数式記法を維持
- すべての Examples (`examples/`), 初期テンプレート (`project-template/`), インストーラー (`installer/`), スクリプト (`scripts/`), CI (`.github/workflows/ci.yml`) を `2.5.0` に更新

### Fixed

- **`#eqtag()` のグローバル式カウンタ保護 (`utils.typ`)**: `#eqtag()` 利用時に全体の式番号カウンタが進んでしまう問題を修正し、`math.equation` 入力のアンラップと型変換を安定化
- **`report.typ` の見出しカウンタ取得の近代化**: `counter(heading).at(here())` を `counter(heading).get()` に更新

---

## [2.4.1] - 2026-11-25

### Added

- **マルチエディタ自動検出によるグローバルスニペット & 設定の自動反映 (`installer/editors.go`, `scripts/install-package.ps1`)**
  - `Antigravity IDE` / `Antigravity` / `Code` / `Code - Insiders` / `Cursor` / `Windsurf` / `VSCodium` の各ユーザー設定ディレクトリを Windows / macOS / Linux で自動検出し（未検出時は `Code` へフォールバック）、`typst-starter.code-snippets` の配置と `[typst].editor.quickSuggestions.strings = true` の非破壊マージを実施
- **既存 `My_Typst` の `.vscode` / `.gitignore` 冪等同期と旧ワークスペーススニペット整理**
  - インストーラー（`.exe`）通常実行時および `typst-starter update`（`--package-only`）実行時に、既存の `~/My_Typst` 内の `main.typ` やカスタムスニペット・JSONC コメントを保護したまま、`.vscode/settings.json` と `.gitignore`（`*.pdf`）を重複なく同期
  - 既存の `My_Typst/.vscode/typst.code-snippets` が残っている場合は重複補完防止のため自動削除
- **Go 単体テストスイートの追加 (`installer/editors_test.go`)**
  - マルチエディタ検出、JSON / `.gitignore` の冪等マージ、JSONC 保護、埋め込みテンプレートからのワークスペーススニペット除外、`PackageVersion` と `typst.toml` の整合性を検証

### Changed

- **グローバルスニペットへの一本化 (`installer/build.ps1`, `installer/embed.go`, `scripts/install-package.ps1`)**
  - 新規 `My_Typst` および `typst-starter init` 生成フォルダの `.vscode/` には `typst.code-snippets` を展開しない構成に変更し、候補の二重表示を解消
- **インストーラー / CLI バージョン (`v2.4.1`) とパッケージバージョン (`@local/starter:2.4.0`) の分離 (`installer/main.go`)**
- **`README.md` および `scripts/README.md` の更新** — マルチエディタ対応と既存 `My_Typst` 設定同期の説明を反映

---

## [2.4.0] - 2026-11-06

### Added

- **VS Code グローバルスニペット自動配置機能**
  - インストーラーおよび `install-package.ps1` 実行時に、VS Code のユーザースニペットフォルダへ専用スニペット（`typst-starter.code-snippets`）を自動配置
  - プロジェクトフォルダ外や任意のディレクトリで新規 `.typ` ファイルを作成した場合でも、`tlr` (Report), `tlt` (Thesis), `tls` (Slide) などの初期化スニペットや数式・図表スニペットが即座に利用可能
  - ユーザー独自の `typst.json` を上書きしない専用ファイル名設計
  - 全スニペットに `"scope": "typst"` を追加し、他言語ファイル編集中におけるスニペットの誤爆を防止
  - テンプレートからの自動エクスポート処理時に個人情報（氏名・学籍番号・大学名・指導教員名）の完全除去と多重ハードゲート検査を導入
- **CLI コマンドツール & クイックインストーラー**
  - コマンドライン 1 行で導入可能な自動インストールスクリプト (`install.ps1`, `install.sh`) を追加（SmartScreen / Gatekeeper 警告を回避可能）
  - `typst-starter` CLI を自動的にユーザー環境変数 PATH へ登録
  - `typst-starter update`: 最新リリースへの自動更新コマンド（パッケージとグローバルスニペットを同時に最新化）
  - `typst-starter init [report|thesis|slide] [name]`: 各種テンプレートの即時初期化コマンド

### Changed

- **Starter Package v2.4.0** (`package/starter/2.4.0/`) への更新
- すべての Examples (`examples/`) および初期プロジェクトテンプレート (`project-template/`) のインポートを `@local/starter:2.4.0` に更新
- インストーラーおよびパッケージ管理スクリプトを v2.4.0 対応に更新

---

## [2.3.0] - 2026-11-06

### Added

- **Starter Package v2.3.0** (`package/starter/2.3.0/`)
  - **ブロック数式直後の継続行における自動字下げ抑制 (`thesis.typ`, `report.typ`, `utils.typ`)**
    - 別行立て数式（`$ ... $`）の直後に空行を入れずに文を続けた場合、同じ段落の継続とみなして自動的に先頭行の字下げ（インデント）を無効化する処理（`suppress-eq-indent()`）を導入
    - 数式の後に空行を入れた場合は従来通り新しい段落とみなして 1 文字字下げを実行
    - 任意の段落先頭で手動で字下げを解除できる `#noindent` ユーティリティ関数を追加
  - **単位フォーマット関数 `u()` の機能強化 (`utils.typ`)**
    - ドット積表記（`dot`, `·`, `⋅`, `*`、例: `u("MeV dot s")`, `u("N*m")`）のパースと整形に対応
    - 温度単位エイリアス（`℃`, `°C`, `degC` → `dC`、`℉`, `°F`, `degF` → `dF`）の自動変換に対応
    - 角括弧付き単位表記（`b: true` または `"[...]"`）のスペーシングを改善

### Changed

- すべての Examples (`examples/`) および初期プロジェクトテンプレート (`project-template/`) のインポートを `@local/starter:2.3.0` に更新
- インストーラーおよびパッケージ管理スクリプトを v2.3.0 対応に更新

---

## [2.2.0] - 2026-10-26

### Added

- **Starter Package v2.2.0** (`package/starter/2.2.0/`)
  - **目次 (`thesis-toc`) デザインのリファクタリング (`thesis.typ`)**
    - 目次エントリ配置ヘルパー `toc-entry()` を導入し、章・節・項番号の配置幅とインデントを厳密化（レベルごとのズレを解消）
    - 第1レベル（章）のドットリーダーを非表示にし、視覚的な階層・メリハリを改善
    - 付録（Appendix）および図目次（LOF）・表目次（LOT）の番号フォーマット対応を強化
  - **VS Code スニペット (`project-template/.vscode/typst.code-snippets`)**
    - Typst Starter 向けのスニペット定義を追加（論文、レポート、スライド、数式、図表、CeTZ 等の入力支援）

### Changed

- すべての Examples (`examples/`) および初期プロジェクトテンプレート (`project-template/`) のインポートを `@local/starter:2.2.0` に更新
- インストーラーおよびパッケージ管理スクリプトを v2.2.0 対応に更新

---

## [2.1.0] - 2026-10-25

### Added

- **Starter Package v2.1.0** (`package/starter/2.1.0/`)
  - **学位論文テンプレート (`thesis.typ`) の機能強化**
    - 製本・印刷余白モード `binding` オプションを追加 (`"digital"` / `"oneside"` / `"twoside"`)
    - 両面印刷（`twoside`）時の奇数・偶数ページでの見開きランニングヘッダー左右交互配置に対応
    - 表紙テンプレート (`thesis-cover`) に `subtitle`（副題）引数を追加し、全体の垂直余白バランスを改善
  - **レポートテンプレート (`report.typ`) の引数整理**
    - `report()` 関数で `title`, `author`, `student-id`, `date` などのメタデータを直接指定可能に
    - `project` および `report-header` との互換性を強化
  - **ユーティリティ改善 (`utils.typ`)**
    - 単位表記関数 `u()` のパース処理を改善（掛け算記号 `*` の正規化など）

### Changed

- テンプレートコード内のコメントおよび内部ドキュメントを英語に統一・整理し国際化対応を推進
- パッケージ内部のフォント・数式フォント設定処理をリファクタリング


---

## [2.0.0] - 2026-10-22

### Added

- **Starter Package v2.0.0** (`package/starter/2.0.0/`)
  - Typst 0.15.1 完全対応（`context` & `here()` 構文ベース）
  - 学位論文（卒業論文・修士論文・博士論文）テンプレート `thesis.typ`（`thesis()`, `thesis-cover()`, `thesis-abstract()`, `thesis-toc()`, `start-appendix()`）を追加
  - 章番号連動の数式・図表採番 `(1.1)`, `図 1.1`, `表 1.1` および付録自動採番 `(A.1)`, `図 A.1`
  - レポートテンプレートの `project()` + `report-header()` 分離スタイル対応
  - 外部パッケージのアップデート（`cetz:0.5.3`, `touying:0.8.0`）

- **Examples & Learning**
  - `examples/07_Thesis` — 学位論文（卒論・修論）の実践サンプルを追加
  - `learning/09_thesis_template.typ` — 学術論文テンプレートの内部実装・状態管理を学ぶステップ教材を追加

- **CI/CD & Installer**
  - `.github/workflows/ci.yml` — 全サンプル（`examples/`, `learning/`, `project-template/`）の自動コンパイル検証ワークフローを追加
  - `scripts/install-package.ps1` に `-TemplateType {report | thesis | slide}` オプションを追加
  - 単一バイナリインストーラー（`installer/`, `dist/`）を v2.0.0 向けに更新

---

## [1.1.1] - 2026-08-06

### Changed

- **Single-binary Installer / Scripts**
  - 初回プロジェクトの作成場所をカレントディレクトリ（`Downloads`等）からユーザーのホームディレクトリ（`C:\Users\{username}\`）直下に変更
  - 生成される初期プロジェクトのデフォルトフォルダ名を `My_Typst_Report` から `My_Typst` に変更
  - ドキュメント (`README.md`) の作成パスおよびチュートリアル手順の表記を更新

---

## [1.1.0] - 2026-08-05

### Added

- **Single-binary Installer** (`installer/`, `dist/`)
  - Go製クロスプラットフォーム単一バイナリインストーラー (`Typst-Starter-Setup-windows-amd64.exe` 等) の追加
  - ダブルクリックによるローカルパッケージ自動配置 (`%APPDATA%\typst\packages\local\starter\1.0.0`)
  - 新規プロジェクト (`project-template`) の自動フォルダ生成機能
  - リソース埋め込み (`go:embed`) とクロスコンパイル用ビルドスクリプト (`installer/build.ps1`)

- **Scripts** (`scripts/`)
  - `install-package.ps1` に `-CreateProject` スイッチを追加（CLIでのパッケージ配置 ＋ プロジェクト初期化対応）

---

## [1.0.0] - 2026-07-17

### Added

- **Starter Package** (`package/starter/1.0.0/`)
  - `report()` — レポートテンプレート
  - `slide()` — スライドテンプレート（Touying university theme）
  - 日本語フォント設定（原ノ味フォント優先 + フォールバック）
  - ローカライズされたキャプションラベル（図・表・式）
  - 外部パッケージ一元管理（physica, unify, cetz, showybox, whalogen）
  - ユーティリティ関数（bk, qed, crect, frect, ans, u, eqtag 等）


- **Project Template** (`project-template/`)
  - 最小構成のレポートテンプレート
  - VSCode 推奨設定
  - 参考文献ファイル
  - .gitignore

- **Examples** (`examples/`)
  - `01_First_Report` — 基本レポート
  - `02_Image` — 画像挿入
  - `03_Table` — 表作成
  - `04_Equation` — 数式記述
  - `05_Bibliography` — 参考文献
  - `06_Slide` — スライド作成

- **Learning** (`learning/`)
  - `01_minimal` 〜 `08_slide_template` — 段階的学習教材（8ファイル）

- **Scripts** (`scripts/`)
  - `install-package.ps1` — ローカルパッケージインストーラー


- **Documentation**
  - README.md（16章構成の導入ガイド）
  - 各ディレクトリの README.md
  - CHANGELOG.md
  - LICENSE（MIT）
  - 設計資料（docs/）
