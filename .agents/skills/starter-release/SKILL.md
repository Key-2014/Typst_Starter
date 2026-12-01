---
name: starter-release
description: Automates version bumping, template export, and GitHub release workflows for Typst_Template and Typst_Starter. Use when the user requests to bump the Typst_Template version, sync/export to Typst_Starter, or create a release for Typst_Starter.
---

# Typst Release Workflow Skill

This skill defines version upgrades, **Agent-curated synchronization**, deterministic `.ps1` safety gates, and GitHub Releases across `Typst_Template` (private/core) and `Typst_Starter` (public/distribution).

> [!IMPORTANT]
> **One-Way Security Boundary**: Never store private repository paths, personal identifiers (PII), or blocked-pattern lists inside `Typst_Starter`. All PII patterns and private sync bookmarks live exclusively in `Typst_Template`.

---

## 1. Supported Scenarios

| Scenario | User Trigger Examples | Actions Taken |
| :--- | :--- | :--- |
| **A. Starter Version Bump (Local Only)** | "Starterを2.5.0にバージョンアップして" | Updates package references, scripts, installers, examples, and docs in `Typst_Starter`. |
| **B. Starter Release (Agent-Curated Sync + `.ps1` Gate)** | "Templateの変更を選別してStarterを2.5.0にリリースして"<br>"Sync selected Template changes to Starter 2.5.0" | Performs 4-step hybrid sync: (1) Agent diff analysis & curation proposal → (2) Selective porting & doc/example sync → (3) `export-to-starter.ps1 -VerifyOnly -RebuildInstaller` deterministic gate → (4) Release & `starter-sync-*` bookmark tag in `Typst_Template`. |
| **C. Full Release (Both)** | "Templateを更新してStarterもリリースして" | Updates `Typst_Template` first (see `Typst_Template` skill), then executes Scenario B sequentially. |

---

## 2. Starter Curation Policy（採否基準）

`Typst_Starter` targets beginners who want a lightweight, readable, and stable starter kit. When syncing changes from `Typst_Template`, the Agent **must** evaluate each commit/feature against these criteria before porting:

- **原則採用（Port by Default）**:
  - バグ修正（例: `#eqtag` のグローバル式カウンタ保護、参照ロケーション修正）
  - 直感的で単機能なマクロ・テンプレート部品（例: `#tbox`, `#pm`, `#mp`, `#thesis-acknowledgments`）
  - 無害で自然な組版改善（例: コード図の `図` / `Fig.` 統一、段落インデント修正）
  - 外部パッケージのカプセル化・内部リファクタリング（**`lib.typ` での公開シンボル再エクスポート維持が必須**）
- **原則見送り（Defer / Require Explicit User Approval）**:
  - 新規 `@preview/*` 依存を増やす機能（例: `@preview/equate` 導入など）
  - Typst 本体や外部パッケージの内部仕様（`state` キー名・AST 構造・計測ハック等）に強く依存する実装
  - 標準 Typst 記法と異なる独自構文（例: 数式ブロック内 `#<eq:...>` や `#eqnum` / `#notag`）
  - 個人ゼミ・教科書番号再現に特化した高度機能（例: 多形態 `#eqtag`、連番グルーピング等）

---

## 3. Detailed Procedures

### Scenario A: Bump Typst Starter Version

When updating `@local/starter:<OldVersion>` to `<NewVersion>` inside `Typst_Starter`:

1. **Locate and Update Version References in `Typst_Starter`**:
   - `package/starter/<NewVersion>/typst.toml`: Update `version = "<NewVersion>"`
   - `package/starter/<NewVersion>/lib.typ`: Update header comment `@local/starter:<NewVersion>`
   - `scripts/install-package.ps1`: Update banner, `$PackageSource`, and `$TypstDataDir` to `<NewVersion>`
   - `installer/main.go`: Update `Version = "<NewVersion>"` and `PackageVersion = "<NewVersion>"`
   - `installer/build.ps1`: Update `$PackageSource` to `package\starter\<NewVersion>`
   - `.github/workflows/ci.yml`: Add `<NewVersion>` directory setup and copy step
   - `project-template/main.typ` & `examples/*/main.typ`: Update `#import "@local/starter:<NewVersion>": *`
   - `project-template/.vscode/typst.code-snippets`: Update import statements and descriptions to `<NewVersion>` (verify zero PII)
   - `README.md`, `project-template/README.md`, `examples/README.md`, `package/README.md`, `scripts/README.md`: Update version text and any newly added/removed API or snippet tables
   - `CHANGELOG.md`: Prepend `## [<NewVersion>] - YYYY-MM-DD`

2. **Run Deterministic Verification**:
   - Run `..\Typst_Template\export-to-starter.ps1 -Version "<NewVersion>" -VerifyOnly -RebuildInstaller` (if `Typst_Template` is available), or run `scripts/install-package.ps1`, `installer/build.ps1`, `go test ./...` inside `installer/`, and compile all `examples/*/main.typ`, `project-template/main.typ`, and `learning/*.typ`.

---

### Scenario B: Agent-Curated Sync & Release (`Typst_Template` → `Typst_Starter`)

When synchronizing selected improvements from `Typst_Template` into `Typst_Starter` version `<StarterVersion>` (e.g., `2.5.0`):

#### Step 1: 差分解析と採否提案（Agent）
1. Inspect recent commits in `Typst_Template` since the latest `starter-sync-*` tag (`git -C ..\Typst_Template log <last-sync-tag>..HEAD --oneline`, or compare against the latest `package/starter/<OldVersion>/`).
2. Classify each feature/fix against **Section 2 (Starter Curation Policy)** into:
   - **採用**（初心者向けに有益・安全）
   - **簡略化**（例: バグ修正やシンプルな部分だけ移植）
   - **見送り**（複雑・高依存・上級者特化）
3. Present the classification table to the user and **wait for user approval** before modifying files.

#### Step 2: 選別移植 & 連動更新（Agent）
Once approved, apply changes carefully to `Typst_Starter` (keep previous `package/starter/<OldVersion>/` intact for backward compatibility):
1. Create `package/starter/<StarterVersion>/` and port only the approved features into `typst.toml`, `fonts.typ`, `common.typ`, `utils.typ`, `report.typ`, `thesis.typ`, `slide.typ`, and `lib.typ`.
   - **Verify `lib.typ` explicit exports**: Whenever functions move between `common.typ` and `utils.typ` (e.g., Tier 1 wrappers `num`, `qty`, `unit`, `ce`, `showybox`), ensure `lib.typ` explicitly re-exports all public symbols so existing documents never break.
2. Update `project-template/.vscode/typst.code-snippets` with approved snippets only (sanitized with zero PII and zero private package references).
3. Update all version references, `README.md`, `project-template/README.md`, `examples/README.md`, `package/README.md`, `scripts/README.md`, `examples/*/main.typ`, `project-template/main.typ`, `scripts/install-package.ps1`, `installer/main.go`, `installer/build.ps1`, `.github/workflows/ci.yml`, and `CHANGELOG.md` (documenting both included changes and intentionally deferred complex features).

#### Step 3: `.ps1` 決定論的安全ゲート（Deterministic Gate）
Run `Typst_Template`'s verification gate without overwriting Agent-curated files:
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File "..\Typst_Template\export-to-starter.ps1" -Version "<StarterVersion>" -VerifyOnly -RebuildInstaller
```
This script deterministically verifies:
1. Full-repo PII & private package identifier scan across `Typst_Starter` (hard gate: aborts on any match).
2. Local package registration (`@local/starter:<StarterVersion>`).
3. `typst compile` across all `examples/*/main.typ`, `project-template/main.typ`, and `learning/*.typ`.
4. Cross-platform Go installer rebuild in `dist/` (4 binaries) and `go test ./...` inside `installer/`.

Additionally run a quick smoke compilation check on any newly added public APIs (and verify zero leftover references to `<OldVersion>`).

#### Step 4: リリース & 同期ブックマーク
1. **Git Commit, Tag & Push (`Typst_Starter`)**:
   ```powershell
   git add .
   git commit -m "v<StarterVersion>: Release v<StarterVersion> with <summary of changes>"
   git tag -a "v<StarterVersion>" -m "Release v<StarterVersion>: <summary of changes>"
   git push origin main
   git push origin "v<StarterVersion>"
   ```
2. **Create GitHub Release & Upload 4 `dist/` Binaries**:
   Write the script below to a temporary file (e.g., `$env:TEMP\release_starter.ps1`, keeping `$body` inside a literal here-string `@' ... '@` so quotes and backticks never break shell escaping), run it with `pwsh -NoProfile -ExecutionPolicy Bypass -File`, and delete the temporary file afterwards:
   ```powershell
   $ErrorActionPreference = "Stop"
   $psi = New-Object System.Diagnostics.ProcessStartInfo
   $psi.FileName = "git"
   $psi.Arguments = "credential fill"
   $psi.RedirectStandardInput = $true
   $psi.RedirectStandardOutput = $true
   $psi.UseShellExecute = $false
   $psi.CreateNoWindow = $true
   $p = [System.Diagnostics.Process]::Start($psi)
   $p.StandardInput.WriteLine("protocol=https")
   $p.StandardInput.WriteLine("host=github.com")
   $p.StandardInput.WriteLine("")
   $p.StandardInput.Close()
   $out = $p.StandardOutput.ReadToEnd()
   $p.WaitForExit()

   $token = ""
   foreach ($line in ($out -split "`r?`n")) {
       if ($line -like "password=*") { $token = $line.Substring("password=".Length); break }
   }
   if (-not $token) { throw "GitHub credentials not found." }

   $tag = "v<StarterVersion>"
   $body = @'
   <ReleaseBodyText>
   '@
   $releaseData = @{
       tag_name = $tag
       name = "Typst Starter $tag"
       body = $body
       draft = $false
       prerelease = $false
   } | ConvertTo-Json

   $headers = @{
       "Authorization" = "token $token"
       "Accept" = "application/vnd.github.v3+json"
       "User-Agent" = "Typst-Release-Agent"
   }
   $resp = Invoke-RestMethod -Uri "https://api.github.com/repos/Key-2014/Typst_Starter/releases" -Method Post -Headers $headers -Body ([System.Text.Encoding]::UTF8.GetBytes($releaseData)) -ContentType "application/json; charset=utf-8"

   $uploadBase = $resp.upload_url -replace "\{\?name,label\}", ""
   $distDir = (Resolve-Path ".\dist").Path
   foreach ($asset in (Get-ChildItem -Path $distDir -File)) {
       $uri = "$($uploadBase)?name=$($asset.Name)"
       $bytes = [System.IO.File]::ReadAllBytes($asset.FullName)
       $h = @{ "Authorization" = "token $token"; "User-Agent" = "Typst-Release-Agent" }
       Invoke-RestMethod -Uri $uri -Method Post -Headers $h -Body $bytes -ContentType "application/octet-stream" | Out-Null
       Write-Host "Uploaded $($asset.Name)" -ForegroundColor Green
   }
   Write-Host "Release created: $($resp.html_url)" -ForegroundColor Cyan
   ```
3. **Record Sync Bookmark Tag in `Typst_Template` (Private)**:
   Normally no commit is needed on `Typst_Template`—simply tag and push the sync bookmark (commit & push `Typst_Template` first *only* if its scripts or skill files were actually modified):
   ```powershell
   git -C ..\Typst_Template tag -a "starter-sync-<StarterVersion>" -m "Synced curated changes to Typst_Starter v<StarterVersion>"
   git -C ..\Typst_Template push origin "starter-sync-<StarterVersion>"
   ```
