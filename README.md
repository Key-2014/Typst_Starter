# Typst Starter

> 「誰でも短時間で Typst によるレポート作成を開始できる」

Typst Starter は、Windows 環境を中心に macOS / Linux にも対応し、Typst を初めて利用する人が環境構築から最初のレポート作成・PDF 保存までを迷わず進められるように支援するスターターキットです。

---

## 最短スタートガイド（全体マップ）

初めての方は、まず下の **必須 4 ステップ** だけ進めればレポートの作成と PDF 保存まで完了できます。  
「Typst コマンド（CLI）」「日本語フォント」「GitHub」は任意なので、あとから追加しても大丈夫です。

| 順番 | やること | 必須 / 任意 | 参照セクション |
| :---: | --- | :---: | --- |
| Step 1 | **VS Code**（文章を書くエディタ）を入れる | **必須** | [5. VS Code 導入](#5-vs-code-導入) |
| Step 2 | VS Code に **Tinymist Typst**（拡張機能）を入れる | **必須** | [6. 拡張機能](#6-拡張機能) |
| Step 3 | **Starter Package** を導入する（コマンド 1 行 または インストーラー実行） | **必須** | [9. Starter Package 導入](#9-starter-package-導入) |
| Step 4 | `My_Typst` フォルダを開いてレポートを書き、PDF を保存する | **必須** | [10. 最初のレポートの作成と-pdf-保存](#10-最初のレポートの作成と-pdf-保存) |
| 任意 | Typst コマンド（CLI）を入れる（ターミナル操作・フォント確認用） | 任意・推奨 | [4. Typst 導入任意推奨](#4-typst-導入任意推奨) |
| 任意 | 原ノ味フォントを入れる（日本語の見た目をよりきれいにする） | 任意・推奨 | [8. 日本語フォント任意推奨](#8-日本語フォント任意推奨) |
| 任意 | GitHub でレポートの変更履歴を管理する | 任意（発展） | [15. GitHub発展任意](#15-github発展任意) |

> 💡 **補足**: VS Code の拡張機能「Tinymist Typst」には Typst を実行する仕組みが内蔵されているため、Step 1〜4 だけでもレポート執筆と PDF 出力ができます。

---

## 1. Typst Starter とは

Typst Starter は、以下の 3 層構造で構成されています。

```
Package      ← レポート・論文・スライド作成に必要なテンプレート
    ↓
Examples     ← Package の利用例（01〜07）
    ↓
Learning     ← Typst の設定方法を学ぶ教材（01〜09）
```

Typst 公式ドキュメントは非常に充実しているため、細かい説明はそちらを参照してください。

---

## 2. 特徴

- 🚀 **ワンクリック自動セットアップ** — インストーラーを実行するだけでパッケージ配置・エディタ設定・作業フォルダ作成が完了
- 🇯🇵 **日本語組版の最適化** — 原ノ味明朝（本文）＋原ノ味角ゴシック（既定見出し）＋システムフォント代替、LaTeX 風の和文・数式・引用自動間隔調整（`0.25em` / `0pt`）、数式ウェイト（`400`）統一、句読点統一切り替え（`punctuation: "、。"` / `"，．"` 等）、ぶら下げ揃え脚注（日本語既定 `1)` / 切替可）、PDF メタデータ・`region: "jp"` 自動設定
- 📐 **A4 レポート・論文共通の学術組版** — 見出し（`0.8em` 間隔・複数行ぶら下げ・`heading-font` 切替）、数式／図表ナンバリング（`figure-numbering: "1"` / `"1.1"`）、`1.6em` 図表余白＆複数行ぶら下げインデント付き `10pt` キャプション、三本線（`booktabs` 既定）／`aps`／`grid` 表スタイル（`table-style`・`#with-table-style`、セル内両端揃え解除）、`0.5em` 箇条書き、ゴシックフォールバック付き `raw` コード表示、引用ブロック・別行立て数式余白を自動適用
- 🎓 **学位論文テンプレート (`thesis`)** — 卒業論文・修士論文向けに表紙・要旨・図表目次・章連動採番 `(1.1)`・ランニングヘッダー・両面印刷時の右ページ開始（`chapter-start`）・付録モード・謝辞セクションを完備
- 🖥️ **スライドテンプレート (`slide`)** — Touying 0.8.0 コア上に構築した自作 Modern Academic テーマ（16:9・ディープネイビー配色・プログレスバー・パンくずヘッダー・`#focus-slide`）
- 🧮 **充実のパッケージ同梱** — 数学・物理・化学・作図・定理環境（physica, unify, cetz, fletcher, showybox, theorion, whalogen 等）を一元管理
- 📖 **段階的学習教材** — Typst の設定方法を 01→09 の順に学べる
- 📝 **実用的なテンプレート** — すぐにレポートや論文・スライドを書き始められる構成

---

## 3. 必要環境

| 項目     | 要件                                  | 備考                                                                                   |
| -------- | ------------------------------------- | -------------------------------------------------------------------------------------- |
| OS       | Windows 10 / 11・macOS・Linux         | 各 OS 向けインストーラーを提供                                                         |
| エディタ | Visual Studio Code（推奨）            | 無料で使える文章・コード作成ソフト                                                     |
| 拡張機能 | Tinymist Typst（必須）, vscode-pdf    | VS Code 内で追加できる拡張機能                                                         |
| Typst    | 最新安定版（任意・推奨）              | ターミナルから実行するコマンド版（CLI）。VS Code 拡張機能だけでも執筆・PDF 出力は可能  |
| フォント | 原ノ味フォント（任意・推奨）          | 入っていなくても PC 標準の日本語フォントで自動代替（フォールバック）されます           |

---

## 4. Typst 導入（任意・推奨）

ターミナルから `typst compile` やフォント確認を行いたい場合は、Typst 本体（コマンド版）をインストールします。  
**急いでレポートを書き始めたい場合は、この手順をスキップして [5. VS Code 導入](#5-vs-code-導入) へ進んでも問題ありません。**

### ターミナル（PowerShell）の開き方

コマンドを実行する画面（ターミナル）は次の手順で開きます：

- **Windows**: 画面下のスタートボタン（Windows マーク）を右クリックして **「ターミナル」** を選ぶか、タスクバーの検索欄に **`PowerShell`** と入力して「Windows PowerShell」をクリックします。
- **macOS**: `Cmd + Space` を押して **`ターミナル`** と入力し、`Enter` キーを押します。

> 💡 コマンドは下のコード枠の右上のコピーボタンでコピーし、ターミナル画面に貼り付け（Windows は右クリックまたは `Ctrl + V`、macOS は `Cmd + V`）て `Enter` キーを押して実行します。

### OS 別のインストール手順

**Windows（winget を使う方法・推奨）:**

```powershell
winget install --id Typst.Typst
```

**macOS（Homebrew を使う方法）:**

```bash
brew install typst
```

**Linux:**

お使いのディストリビューションのパッケージマネージャ（例: `pacman -S typst`）または [Typst の GitHub Releases](https://github.com/typst/typst/releases) から導入してください。

<details>
<summary>Windows で winget が使えない場合の手動インストール手順（クリックで開く）</summary>

1. [Typst の GitHub Releases](https://github.com/typst/typst/releases) から最新版をダウンロードします。
2. `typst-x86_64-pc-windows-msvc.zip` を右クリック →「すべて展開」で任意のフォルダ（例: `C:\tools\typst`）に展開します。
3. Windows の検索欄で「環境変数を編集」を開き、ユーザー環境変数の `Path` に展開したフォルダを追加します。

</details>

### インストール確認

> ⚠️ **重要**: インストール直後は設定が反映されていないことがあるため、**一度ターミナル（PowerShell）を閉じて開き直してから**下のコマンドを実行してください。

```powershell
typst --version
```

`typst 0.15.x` のようにバージョンが表示されれば成功です。

---

## 5. VS Code 導入

1. [Visual Studio Code](https://code.visualstudio.com/) を開き、お使いの OS（Windows / macOS / Linux）向けのインストーラーをダウンロードします。
2. ダウンロードしたファイルを開き、画面の案内に従ってインストールします（設定は初期状態のままで問題ありません）。

> 💡 **画面を日本語にしたい場合**: VS Code のメニューが英語で表示されているときは、次の [6. 拡張機能](#6-拡張機能) の手順で **`Japanese Language Pack for Visual Studio Code`** をインストールして再起動すると日本語表示になります。

---

## 6. 拡張機能

VS Code を起動し、画面左端にある **四角が 4 つ並んだアイコン（拡張機能）** をクリックします（ショートカット: Windows は `Ctrl + Shift + X`、macOS は `Cmd + Shift + X`）。

上部の検索欄に名前を入力し、**「インストール（Install）」** ボタンを押してください。

### 必須

| 拡張機能名         | 説明                                                               |
| ------------------ | ------------------------------------------------------------------ |
| **Tinymist Typst** | Typst の入力補助・リアルタイムプレビュー・PDF 出力・エラー表示機能 |

### 推奨（任意）

| 拡張機能名                                      | 説明                                     |
| ----------------------------------------------- | ---------------------------------------- |
| **vscode-pdf**                                  | 出力した PDF ファイルを VS Code 内で閲覧 |
| **Japanese Language Pack for Visual Studio Code** | VS Code のメニューを日本語表示にする     |

---

## 7. Tinymist 推奨設定

> ✅ **通常は手動での作業は不要です**  
> この設定は、後の **[9. Starter Package 導入](#9-starter-package-導入)** のインストーラーを実行すると自動的に設定されます。そのまま次へ進んでください。

<details>
<summary>手動で設定を確認・追加したい場合（クリックで開く）</summary>

VS Code の設定ファイル（`settings.json`）に以下を追加すると、`#import` 文などでのパッケージ名補完が有効になります：

```json
{
  "[typst]": {
    "editor.quickSuggestions": {
      "strings": true
    }
  }
}
```

</details>

---

## 8. 日本語フォント（任意・推奨）

> 💡 **フォントを入れなくてもレポートは作れます**  
> 原ノ味フォントが入っていない場合でも、PC に最初から入っている日本語フォントで自動的に代替表示（フォールバック）されます。まずはレポートを書き始めて、あとから追加しても大丈夫です。

Starter テンプレートは **原ノ味明朝（Harano Aji Mincho）** を優先フォントとして設定しており、導入すると日本語の組版がより美しく仕上がります。

### ダウンロードとインストール手順

1. 下のリンクをクリックしてフォントファイル（`.otf`）をダウンロードします（出典: [Harano Aji Fonts (GitHub)](https://github.com/trueroad/HaranoAjiFonts)）：
   - レポート・論文用（おすすめ）:
     - [HaranoAjiMincho-Regular.otf](https://raw.githubusercontent.com/trueroad/HaranoAjiFonts/master/HaranoAjiMincho-Regular.otf)
     - [HaranoAjiMincho-Bold.otf](https://raw.githubusercontent.com/trueroad/HaranoAjiFonts/master/HaranoAjiMincho-Bold.otf)
   - スライドも作る場合（任意）:
     - [HaranoAjiGothic-Regular.otf](https://raw.githubusercontent.com/trueroad/HaranoAjiFonts/master/HaranoAjiGothic-Regular.otf)
     - [HaranoAjiGothic-Bold.otf](https://raw.githubusercontent.com/trueroad/HaranoAjiFonts/master/HaranoAjiGothic-Bold.otf)
2. ダウンロードした `.otf` ファイルをそれぞれダブルクリックします。
   - **Windows**: 開いた画面の上部にある **「インストール」** ボタンをクリックします。
   - **macOS**: Font Book が開くので **「フォントをインストール」** ボタンをクリックします。
3. すでに VS Code を開いていた場合は、一度閉じて開き直すとフォントが反映されます。

### インストール確認（Typst CLI を導入している場合）

**Windows (PowerShell):**
```powershell
typst fonts | Select-String "Harano"
```

**macOS / Linux:**
```bash
typst fonts | grep Harano
```

`Harano Aji Mincho` などが表示されれば認識されています。

---

## 9. Starter Package 導入

Starter Package（`@local/starter:2.9.0`）は、**① コマンド 1 行** または **② インストーラーのダウンロード実行** のどちらかで自動導入されます。

- **おすすめは ①**: 警告画面が出ず、1 回の貼り付けだけで完了します。
- **コマンド入力が不安な方は ②**: ファイルをダウンロードしてダブルクリックで実行できます。

### ① コマンドでインストール（いちばん簡単・おすすめ）

[ターミナル（PowerShell）](#ターミナルpowershellの開き方) を開き、お使いの OS に合わせて下のコマンドを 1 行コピー＆貼り付けして `Enter` キーを押します。  
（ブラウザ経由のファイル実行ではないため、Windows SmartScreen や macOS Gatekeeper の警告が出ません）

**Windows（PowerShell / コマンドプロンプト共通）:**
```bat
powershell -NoProfile -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/Key-2014/Typst_Starter/main/install.ps1 | iex"
```

**macOS / Linux:**
```bash
curl -fsSL https://raw.githubusercontent.com/Key-2014/Typst_Starter/main/install.sh | sh
```

これだけで以下の準備がすべて自動で完了します：
1. **Package の自動配置**: Typst のローカルパッケージフォルダへ最新版（`2.9.0`）が配置されます。
2. **エディタ設定・入力ショートカット（スニペット）の自動反映**: VS Code・Cursor・Antigravity・Windsurf・VSCodium 等を自動検出し、専用スニペット（`typst-starter.code-snippets`）と推奨設定を安全に追加します。
3. **作業フォルダの作成**: ホームフォルダ直下にレポート用の作業フォルダ **`My_Typst`** が作成されます（既に存在する場合は `main.typ` などの自分のファイルは消さずに、設定ファイルだけを最新化します）。
4. **CLI コマンドの登録**: ターミナルから `typst-starter` コマンドが使えるようになります。

> 💡 **macOS / Linux の補足**: 完了時に `$HOME/.local/bin is not currently in your PATH` と表示された場合は、画面に表示される案内どおり `~/.zshrc`（または `~/.bashrc`）へ `export PATH="$HOME/.local/bin:$PATH"` を追記してターミナルを開き直すと `typst-starter` コマンドが使えます（レポート作成自体は追記しなくても動作します）。

---

#### 💡 今後の更新・新しいプロジェクトの作成（CLI ツール）

インストール後、ターミナルを開き直すと `typst-starter` コマンドが利用できます：

- **パッケージの最新版への更新**:
  ```bash
  typst-starter update
  ```
- **新しい作業フォルダの作成**:
  ```bash
  typst-starter init            # 標準レポート (My_Typst)
  typst-starter init thesis     # 学位論文・卒論・修論 (My_Thesis)
  typst-starter init slide      # スライド発表 (My_Slide)
  ```

---

### ② GitHub Releases からインストーラーをダウンロード（コマンド操作が不安な方）

ブラウザからインストーラーをダウンロードして実行することもできます：

1. [Releases ページ](https://github.com/Key-2014/Typst_Starter/releases) の最新バージョンから、お使いの PC に合ったファイルをダウンロードします：
   - **Windows**: `Typst-Starter-Setup-windows-amd64.exe`
   - **macOS（M1 / M2 / M3 / M4 など最近の Mac・Apple Silicon）**: `Typst-Starter-Setup-darwin-arm64`
   - **macOS（2020 年以前の Intel Mac）**: `Typst-Starter-Setup-darwin-amd64`
   - **Linux**: `Typst-Starter-Setup-linux-amd64`
2. ダウンロードした実行ファイルを起動します（Windows では **ダブルクリック**）。

> ⚠️ **セキュリティ警告が表示された場合の実行手順（初回のみ）**  
> 本インストーラーには有料のコード署名証明書が付与されていないため、ブラウザからダウンロードした際に OS の警告が表示される場合があります。以下の手順で実行してください：
> - **Windows（Microsoft Defender SmartScreen）**:  
>   「Windows によって PC が保護されました (`Windows protected your PC`)」という青い画面が表示された場合は、**「詳細情報 (`More info`)」** をクリックし、続けて表示される **「実行 (`Run anyway`)」** ボタンをクリックしてください。
> - **macOS（Gatekeeper）**:  
>   ターミナルでダウンロードフォルダに移動し、検疫属性の解除と実行権限の付与を行ってから起動してください：
>   ```bash
>   xattr -d com.apple.quarantine Typst-Starter-Setup-*
>   chmod +x Typst-Starter-Setup-*
>   ./Typst-Starter-Setup-*
>   ```
>   （※ 画面操作で許可する場合は、「システム設定」→「プライバシーとセキュリティ」内の **「このまま開く (`Open Anyway`)」** から実行できます）
> - **Linux**:  
>   ターミナルで実行権限を付与して起動してください：
>   ```bash
>   chmod +x Typst-Starter-Setup-*
>   ./Typst-Starter-Setup-*
>   ```

---

### 便利な入力ショートカット（スニペット）の使い方

インストーラーを実行すると、`.typ` ファイルの中で **短いキーワードを入力して `Tab` または `Enter` キーを押すだけで雛形が展開される機能（スニペット）** が使えるようになります。

| 入力する文字 | 展開される内容 |
| --- | --- |
| `tlr` | 新しい **レポート** の雛形（`report`） |
| `tlt` | 新しい **卒業論文・修士論文** の雛形（表紙・要旨・目次付き） |
| `tls` | 新しい **スライド発表** の雛形（`slides`） |
| `typ-image` | 画像の挿入ブロック（キャプション・ラベル付き） |
| `typ-table` | 表の挿入ブロック（ヘッダー・キャプション付き） |
| `typ-frect` | 定理・定義などを囲む全幅の枠（`#frect`） |
| `typ-tbox` | タイトル付きの枠（`#tbox`） |
| `typ-ans` | 最終解答などを目立たせる解答枠（`#ans`） |
| `typ-u` | 物理単位の整形（例: `#u("m/s^2")`） |
| `typ-nocite` | 引用なしで参考文献一覧に追加（`#nocite(<key>)`） |
| `typ-appendix` | 論文の付録モード切替（`#start-appendix()`） |
| `typ-ack` | 論文の謝辞セクション（`#thesis-acknowledgments`） |

---

<details>
<summary>③ その他のインストール方法（開発者・上級者向け：スクリプト / 手動配置）</summary>

#### PowerShell スクリプトを使用する場合
このリポジトリをクローンまたはダウンロード後、PowerShell で以下を実行します：

```powershell
# レポート用プロジェクトを作成する場合
.\scripts\install-package.ps1 -CreateProject

# 学位論文（卒論・修論）用プロジェクトを作成する場合
.\scripts\install-package.ps1 -CreateProject -TemplateType thesis

# スライド用プロジェクトを作成する場合
.\scripts\install-package.ps1 -CreateProject -TemplateType slide
```

#### 手動配置の場合
`package/starter/2.9.0/` フォルダを手動で各 OS のローカルパッケージディレクトリに配置してください：

- **Windows**: `%APPDATA%\typst\packages\local\starter\2.9.0\`
- **macOS / Linux**: `~/.local/share/typst/packages/local/starter/2.9.0/`（または `$XDG_DATA_HOME/typst/packages/local/starter/2.9.0/`）

</details>

---

## 10. 最初のレポートの作成と PDF 保存

インストーラーで自動作成された `My_Typst` フォルダを使って、最初のレポートを作成してみましょう。

### 1. VS Code で作業フォルダ（`My_Typst`）を開く

1. VS Code を開きます。
2. 上部メニューの **「ファイル (File)」→「フォルダーを開く (Open Folder)」** をクリックします。
3. 自分のホームフォルダ直下にある **`My_Typst`** を選んで開きます。
   - **Windows**: `C:\Users\<あなたのユーザー名>\My_Typst`
   - **macOS**: `/Users/<あなたのユーザー名>/My_Typst`（サイドバーの家のマークの中）
   - **Linux**: `/home/<あなたのユーザー名>/My_Typst`

> 💡 エクスプローラー（または Finder）から `My_Typst` フォルダを VS Code の画面へドラッグ＆ドロップして開くこともできます。

### 2. `main.typ` を開いて編集する

VS Code の左側にあるファイル一覧から **`main.typ`** をクリックして開きます。  
タイトル・氏名・学生番号・本文を自分の内容に書き換えてみましょう：

```typ
#import "@local/starter:2.9.0": *

#show: report.with(
  title: "物理学実験レポート",
  author: "氏名",
  student-id: "12345678",
  date: datetime.today().display(),
  heading-numbering: "1.1",
)

= はじめに

ここに本文を書いてください。
```

> ✅ 1 行目の `#import "@local/starter:2.9.0": *` に赤い波線（エラー）が出なければ、Starter Package の導入は成功しています。

### 3. リアルタイムプレビューを表示する

編集しながら仕上がりを確認するには、次のどちらかを実行します：

- エディタ右上に表示される **プレビューアイコン（虫眼鏡や分割画面のマーク）** をクリックする
- キーボードで **`Ctrl + K` を押して離したあと、`V` を押す**（macOS は **`Cmd + K` → `V`**）

右側にレポートのプレビュー画面が開き、文字を打つたびにリアルタイムで反映されます。

### 4. 提出用の PDF ファイルを保存（書き出し）する

レポートが書けたら、次のどちらかの方法で提出用の `main.pdf` を作成します：

- **VS Code から保存する（おすすめ）**:
  1. `main.typ` を開いた状態で **`Ctrl + Shift + P`**（macOS は **`Cmd + Shift + P`**）を押してコマンド入力欄を開きます。
  2. **`Typst: Export PDF`** と入力して選択します（エディタ上部のエクスポートボタンからも実行できます）。
  3. `My_Typst` フォルダの中に **`main.pdf`** が作成されます。
- **ターミナルから保存する（Typst CLI を導入している場合）**:
  ```powershell
  typst compile main.typ
  ```

---

## 11. よくある質問・うまくいかないとき

### Q1. `typst --version` や `typst-starter` を打つと「認識されません / command not found」になる
- インストール直後は設定が反映されていないことがあります。**ターミナル（PowerShell）を一度すべて閉じて、新しく開き直してから**もう一度試してください。
- macOS / Linux で `typst-starter` が見つからない場合は、`~/.zshrc`（または `~/.bashrc`）に `export PATH="$HOME/.local/bin:$PATH"` を追加してターミナルを開き直してください。

### Q2. `#import "@local/starter:2.9.0": *` に赤い波線・エラーが出る
- [9. Starter Package 導入](#9-starter-package-導入) のインストーラーをもう一度実行したあと、**VS Code を一度閉じて再起動**してください。

### Q3. プレビュー画面が自動で表示されない
- [6. 拡張機能](#6-拡張機能) で **`Tinymist Typst`** がインストール・有効化されているか確認してください。
- `main.typ` を開いた状態で、右上のプレビューアイコンをクリックするか、**`Ctrl + K` → `V`**（macOS は **`Cmd + K` → `V`**）を押してください。

### Q4. フォントに関する警告が出る／日本語の見た目をさらにきれいにしたい
- PC 標準フォントに自動切替されるため、そのままでも PDF 作成に問題はありません。
- より美しい書体にしたい場合は、[8. 日本語フォント](#8-日本語フォント任意推奨) の原ノ味フォントをインストールし、VS Code を再起動してください。

### Q5. 別のレポートや卒論・スライドを新しく作りたい
- ターミナルで以下のコマンドを実行すると、新しい作業フォルダがホーム直下に自動作成されます：
  ```bash
  typst-starter init            # 新しいレポート用フォルダ
  typst-starter init thesis     # 卒業論文・修士論文用フォルダ
  typst-starter init slide      # スライド発表用フォルダ
  ```
- コマンドを使わずに、`My_Typst` フォルダをまるごとコピーして名前を変える方法でも新しく作成できます。

---

## 12. Project Template

`project-template/` は新規プロジェクトの開始用テンプレートです（インストーラー実行時に `My_Typst` として自動展開されます）。

```
project-template/
├── main.typ            ← メインファイル
├── refs.bib            ← 参考文献
├── images/             ← 画像格納用
├── .vscode/            ← VS Code 設定
│   ├── extensions.json
│   └── settings.json
└── .gitignore          ← PDF 除外設定
```

既存のテンプレートを複製して新しいレポートを作成したい場合は、このフォルダをコピーするだけでいつでも新しいプロジェクトを開始できます。  
詳細は [project-template/README.md](project-template/README.md) を参照してください。

---

## 13. Examples

`examples/` には Package の利用例が含まれています。

| Example           | 内容                           |
| ----------------- | ------------------------------ |
| `01_First_Report` | 最も基本的なレポート           |
| `02_Image`        | 画像の挿入方法                 |
| `03_Table`        | 表の作成方法                   |
| `04_Equation`     | 数式の記述と番号付け           |
| `05_Bibliography` | 参考文献の引用                 |
| `06_Slide`        | スライドの作成                 |
| `07_Thesis`       | 学位論文（卒論・修論）の作成例 |

各 Example は独立してコンパイル可能です。コピーして利用しても構いません。  
詳細は [examples/README.md](examples/README.md) を参照してください。

---

## 14. Learning

`learning/` は Starter の内部実装を理解するための教材です。

**Package を使いません。** 純粋な Typst のコードのみで書かれています。  
レポートを書くだけなら読む必要はありませんが、見た目を自分でカスタマイズしたくなったときに 01→09 の順に読むと仕組みが段階的に学べます。

| ファイル                 | 学習内容                         |
| ------------------------ | -------------------------------- |
| `01_minimal.typ`         | 最小のドキュメント               |
| `02_page.typ`            | ページ設定                       |
| `03_text.typ`            | フォント設定                     |
| `04_heading.typ`         | 見出し設定                       |
| `05_figure.typ`          | 図表・数式設定                   |
| `06_table.typ`           | 表の詳細設定                     |
| `07_report_template.typ` | テンプレート関数の作り方         |
| `08_slide_template.typ`  | スライドテンプレートの基礎       |
| `09_thesis_template.typ` | 学術論文（学位論文）の組版仕組み |

詳細は [learning/README.md](learning/README.md) を参照してください。

---

## 15. GitHub（発展・任意）

レポートを Git で管理することで、変更履歴の記録やバックアップが可能になります（通常のレポート作成には必須ではありません）。

### GitHub の始め方

1. [GitHub](https://github.com/) でアカウントを作成
2. [GitHub Desktop](https://desktop.github.com/) をインストール（画面操作で利用可能）
3. 新しいリポジトリを作成
4. 作業フォルダをリポジトリに追加
5. 変更をコミット・プッシュ

> 💡 Git の詳しい使い方は本プロジェクトの範囲外です。  
> [GitHub Docs](https://docs.github.com/ja) を参照してください。

---

## 16. Typst 公式ドキュメント

Typst について詳しく学ぶには、公式ドキュメントを参照してください。

- [Typst Documentation](https://typst.app/docs/) — 公式リファレンス
- [Typst Universe](https://typst.app/universe/) — パッケージ・テンプレート一覧
- [Typst GitHub](https://github.com/typst/typst) — ソースコード・Issue

---

## 17. License

- 本体: [MIT License](LICENSE)
- サードパーティライセンス（配布バイナリに含まれる Go 標準ライブラリ等）: [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)

---

## 18. Note

本リポジトリに含まれるコード、テンプレート、およびドキュメントは、生成 AI を活用して作成・編集されています。公開前に動作確認を行っておりますが、ご利用は [MIT License](LICENSE) に基づき自己責任でお願いいたします。
