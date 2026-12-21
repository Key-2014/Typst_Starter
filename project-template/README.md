# Typst Starter 作業フォルダ 使い方ガイド

このフォルダ（`My_Typst` 等）は、Typst Starter でレポート・論文・スライドを作成するための作業フォルダです。  
このまま **`main.typ`** を編集するだけで、すぐに文書を作成できます。

> 💡 **別のレポートを新しく作りたいとき**  
> このフォルダごとコピーして名前を変えるか、ターミナルで `typst-starter init`（論文は `typst-starter init thesis`、スライドは `typst-starter init slide`）を実行してください。

---

## 1. 書き始めから PDF 保存までの 3 ステップ

### Step 1: `main.typ` を編集する

VS Code の左側にあるファイル一覧から **`main.typ`** をクリックして開き、タイトル・氏名・学生番号・本文を書き換えます。

```typ
#import "@local/starter:2.9.0": *

#show: report.with(
  title: "レポートタイトル",
  author: "氏名",
  student-id: "学生番号",
  date: datetime.today().display(),
  heading-numbering: "1.1",
)

= はじめに

ここに本文を書いてください。
```

### Step 2: リアルタイムプレビューを表示する

編集中の仕上がりを確認するには、次のどちらかを行います：

- エディタ右上の **プレビューアイコン** をクリックする
- キーボードで **`Ctrl + K` を押して離したあと、`V`** を押す（macOS は **`Cmd + K` → `V`**）

### Step 3: 提出用の PDF ファイルを保存する

完成したら、次のどちらかの方法で `main.pdf` を書き出します：

- **VS Code から保存する（おすすめ）**:
  1. `main.typ` を開いた状態で **`Ctrl + Shift + P`**（macOS は **`Cmd + Shift + P`**）を押します。
  2. **`Typst: Export PDF`** と入力して実行します。
  3. このフォルダの中に **`main.pdf`** が保存されます。
- **ターミナルから保存する（Typst CLI を導入している場合）**:
  ```powershell
  typst compile main.typ
  ```

---

## 2. よく使う書き方（クイックチートシート）

- **見出し**: 行頭に `=` を付けます（`= 大見出し`、`== 中見出し`、`=== 小見出し`）
- **画像を入れる**: 画像ファイルを `images/` フォルダに入れ、本文に以下を書きます：
  ```typ
  #figure(
    image("images/sample.png", width: 80%),
    caption: [サンプル画像],
  )
  ```
- **表を入れる**:
  ```typ
  #figure(
    table(
      columns: 3,
      [項目], [値], [単位],
      [長さ], [1.0], [m],
    ),
    caption: [測定結果],
  )
  ```
- **参考文献を入れる**: `refs.bib` に文献情報を書き、`main.typ` の末尾にある `// #bibliography("refs.bib")` の先頭の `//` を消します（本文中は `@キー名` で引用、本文で引用しない文献を載せたい場合は `#nocite(<キー名>)` や `bib-full: true` が使えます）。

### 便利な入力ショートカット（スニペット）

`.typ` ファイル内で以下のキーワードを入力し、`Tab` または `Enter` キーを押すと雛形が自動で展開されます：

| 入力する文字 | 展開される内容 |
| --- | --- |
| `tlr` | レポートの雛形（`report`） |
| `tlt` | 卒業論文・修士論文の雛形（`thesis`） |
| `tls` | スライド発表の雛形（`slides`） |
| `typ-image` | 画像挿入ブロック |
| `typ-table` | 表挿入ブロック |
| `typ-frect` | 定理・定義などを囲む枠（`#frect`） |
| `typ-tbox` | タイトル付きの枠（`#tbox`） |
| `typ-ans` | 解答枠（`#ans`） |
| `typ-u` | 物理単位の整形（`#u("m/s^2")`） |
| `typ-nocite` | 引用なしで参考文献に追加（`#nocite(<key>)`） |

---

## 3. フォルダの中身の説明

| ファイル / フォルダ | 説明 |
| --- | --- |
| `main.typ` | メインの原稿ファイル。ここにレポートを書きます |
| `refs.bib` | 参考文献リストを書くファイル（BibTeX 形式） |
| `images/` | レポートに載せたい画像ファイル（PNG / JPEG 等）を入れておくフォルダ |
| `.vscode/settings.json` | VS Code の補完機能を使いやすくする自動設定ファイル（普段は触らなくて OK） |
| `.vscode/extensions.json` | 推奨拡張機能（Tinymist Typst）の案内ファイル |
| `.gitignore` | Git を使う人向けの除外設定ファイル（普段は触らなくて OK） |

---

## 4. Starter Package との関係・参考リンク

このフォルダの `main.typ` は Starter Package（`@local/starter:2.9.0`）を読み込んでいます。  
`#import "@local/starter:2.9.0": *` の 1 行で、以下が自動的に適用されます：

- ページ設定（A4、上下余白 `26mm`/`30mm`、本文 `10.5pt` + 和欧光学比率 `0.94` など）
- 日本語フォント・組版設定（原ノ味明朝 + ゴシック見出し/強調既定 + LaTeX 風の和文・数式・引用アキ調整・仮想ボディ行リズム・数式ウェイト統一）
- 見出し・図表余白（`1.6em`）・キャプション（`9.5pt`・`mincho`/`gothic`/`colon`切替・`#flex-caption`）・三本線表（`booktabs` 既定 / `aps` / `grid` + `#with-table-break` による長表分割切替）・ぶら下げ脚注（`1)` 既定）・`raw` コード枠の自動整形
- 数学・物理・化学パッケージとユーティリティ関数（句読点一括切替 `punctuation`、`table-style` / `cite-style`（`"physics"` 既定, `"ieee"`, `"aps"`, `"aip"`, `"sup-bracket"`） / `bib-full` / `footnote-style`、`color-links` / `line-numbers`、`#nocite(<key>)`、`#u("9.8m/s")` 等）

さらに詳しい使い方や記述例は、GitHub の各ページを参照してください：

- [Typst Starter トップページ（導入ガイド・FAQ）](https://github.com/Key-2014/Typst_Starter)
- [Examples（画像・表・数式・参考文献・スライド・論文の実例集）](https://github.com/Key-2014/Typst_Starter/tree/main/examples)
- [Learning（テンプレートの仕組みを学ぶ教材）](https://github.com/Key-2014/Typst_Starter/tree/main/learning)
