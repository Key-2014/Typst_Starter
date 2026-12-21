// lib.typ
// Typst Starter 2.9.0 公開 API エントリーポイント
//
// 利用者は以下のように import する:
//   #import "@local/starter:2.9.0": *
//
// 提供されるテンプレート:
// - report() / project() + report-header(): 一般レポート・実験レポート
// - thesis() + thesis-cover() / thesis-abstract() / thesis-toc() / start-appendix() / thesis-acknowledgments(): 学術論文・学位論文
// - slide() / slides(): プレゼンテーションスライド (Modern Academic theme on Touying 0.8.0 core)

// --- 外部パッケージ & 多言語ラベル ---
#import "common.typ": *

// --- ユーティリティ関数 (Tier 1 ラッパー含む) ---
#import "utils.typ": num, qty, unit, ce, showybox, bk, qed, rhs, lhs, pm, mp, combination, permutation, hcombination, crect, frect, tbox, ans, u, eqtag, noindent, nocite, with-table-style, with-table-break, flex-caption, start-appendix

// --- レポートテンプレート ---
#import "report.typ": report, project, report-header

// --- 論文テンプレート ---
#import "thesis.typ": thesis, thesis-cover, thesis-abstract, thesis-toc, thesis-acknowledgments, thesis-acknowledgements

// --- スライドテンプレート (Touying & Theorion 含む) ---
#import "slide.typ": *
