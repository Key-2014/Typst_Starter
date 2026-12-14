# Third-Party Licenses and Notices

本プロジェクト（Typst Starter）のコードおよびドキュメント自体は [MIT License](LICENSE) の下で提供されています。  
一方で、配布バイナリや参照先リソースに関するサードパーティのライセンス表記は以下のとおりです。

---

## 1. Go Standard Library and Runtime（配布バイナリに適用）

`dist/` および GitHub Releases で配布しているビルド済みインストーラーバイナリ（`Typst-Starter-Setup-*`）は Go でコンパイルされており、Go 標準ライブラリおよびランタイムが静的リンクされています。

```text
Copyright 2009 The Go Authors.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

   * Redistributions of source code must retain the above copyright
notice, this list of conditions and the following disclaimer.
   * Redistributions in binary form must reproduce the above
copyright notice, this list of conditions and the following disclaimer
in the documentation and/or other materials provided with the
distribution.
   * Neither the name of Google LLC nor the names of its
contributors may be used to endorse or promote products derived from
this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
OWNER OR CONTRIBUTORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

---

## 2. External Typst Universe Packages (`@preview/*`)

以下の外部パッケージは本リポジトリおよび配布バイナリには**同梱・再配布されていません**。利用者の環境で Typst をコンパイルする際、Typst コンパイラによって Typst Universe から直接取得されます。

| パッケージ | ライセンス |
| --- | --- |
| `@preview/physica` | MIT（コード） / CC-BY-ND-4.0（ドキュメント） |
| `@preview/unify` | MIT |
| `@preview/cetz` | LGPL-3.0-or-later |
| `@preview/showybox` | MIT |
| `@preview/whalogen` | Apache-2.0 |
| `@preview/touying` | MIT |
| `@preview/fletcher` | MIT |
| `@preview/numbly` | MIT |
| `@preview/theorion` | MIT |

---

## 3. Fonts（再配布なし）

**原ノ味フォント（Harano Aji Fonts）**（SIL Open Font License 1.1）のフォントファイルは、本リポジトリおよび配布バイナリには含まれていません。ドキュメント内では、本家リポジトリ（[trueroad/HaranoAjiFonts](https://github.com/trueroad/HaranoAjiFonts)）へのダウンロードリンクのみを案内しています。
