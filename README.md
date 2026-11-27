# release-readme

讓 Claude Code 這類 AI 助理為要發佈的軟體寫出「給第一次拿到檔案的人看」的短版 `README.md` 的 Agent Skill：章節固定、在 GitHub 頁面與終端機純文字下都讀得懂，並附一支 `scripts/lint.sh` 檢查寫出來的檔案是否合規。

本文件對應版本 `2026-11-17`（`SKILL.md`、`template.md` 與 `scripts/lint.sh` 的最後修訂日）。完整撰寫規則見 [SKILL.md](SKILL.md)，章節骨架見 [template.md](template.md)。

## 白話版：這是什麼、怎麼用

想像你把做好的東西裝箱寄給一個完全不認識它的人，箱子上要貼一張說明卡：這是什麼、該拿哪一包、怎麼確認沒摔壞、怎麼裝、怎麼用、壞了找誰。這個 skill 就是教 AI 助理寫那張卡的規則，外加一把量卡片的尺。它看的是你專案裡的建置腳本、程式每個結束的地方、讀設定檔的位置與版本字串，產出的是一份短短的 `README.md`，放在 GitHub 首頁、Release 頁或終端機裡用純文字看都讀得懂。

它做的幾件事：
1. **查實際檔案**：平台與檔名看建置腳本、結束碼看程式每個 exit、設定檔路徑看程式讀取的位置、版本實際跑一次 `-version` 抄下來。
2. **照固定章節寫**：定位、白話版、下載、校驗、安裝、快速上手、設定檔、結束碼、版本、授權、回報，順序固定、200 行內。
3. **只用兩邊都能顯示的寫法**：不放目錄標記、badge、流程圖、HTML；提示框只留 Warning 與 Important 兩種。
4. **自我檢查**：寫完跑 `scripts/lint.sh README.md`，不合規的地方逐行列出。

裝好以後（見下面的「安裝」與「快速上手」），每次只要在 Claude Code 裡打一句：

```bash
/release-readme 幫這個專案寫給下載者看的 README.md
```

它會先讀專案，寫出 `README.md`，再跑 lint 並把查不到資料而留白的地方列給你。想指定做法：

```bash
/release-readme 這版改成 v1.3.0，更新對應版本與版本紀錄          # 隨 release 更新
/release-readme 現有 README 太長，精簡成短版，細節搬去 playbook    # 長手冊瘦身
bash scripts/lint.sh README.md                                     # 只檢查、不改寫
```

它不做的事：不寫完整操作手冊、流程圖與踩坑紀錄，那是另一個 skill `hackmd-playbook` 的事；不替你建置程式，也不會發明授權或回報管道，repo 查不到就留尖括號待填字請你補。要先有的東西：裝好 Claude Code 的電腦，以及一個有建置腳本或執行檔可查的專案。

## 支援平台與下載

這是純文字的 skill 目錄（`SKILL.md`、`template.md` 與 `scripts/lint.sh` 三個檔案），不需編譯。從 [GitHub repo](https://github.com/ShibaYui/release-readme) 取得：`git clone`，或在 repo 頁面按 Code 再選 Download ZIP，解壓即可。下表是各 Agent Host（會讀取 skill 的 AI 助理程式）放 skill 的目錄，把整個目錄放進去或建立 symlink 即可。

| Agent Host | 放置目錄 | 驗證狀態 |
|------|------|------|
| Claude Code | `~/.claude/skills/release-readme/` | 本版實測 |
| Codex CLI | `~/.codex/skills/release-readme/` | 同一格式，未隨本版實測 |
| Cursor | `~/.cursor/skills/release-readme/` | 同一格式，未隨本版實測 |
| OpenCode | `~/.config/opencode/skills/release-readme/` | 同一格式，未隨本版實測 |

執行 skill 的電腦另需 `bash`（macOS 內建的 3.2 即可）與 `awk`、`grep`、`sed` 才能跑 `scripts/lint.sh`，macOS 與 Linux 都內建；Windows 要在 Git Bash 或 WSL 內執行。選配：產出的 README 要放「畫面」示意圖時，需要 Python 3 與可無頭執行的 Chrome 來跑產圖腳本，該腳本屬於你的專案，不在本 repo 內。

## 校驗

沒有二進位檔，校驗是確認檔案齊全、沒被改動、腳本能跑。下載或 clone 後在 skill 目錄執行：

```bash
# macOS / Linux
# 1. 三個檔案都在
ls SKILL.md template.md scripts/lint.sh

# 2. skill 名稱正確，第二行應為 name: release-readme
head -2 SKILL.md

# 3. lint 腳本能跑：不帶參數會印出一行 usage
bash scripts/lint.sh

# 4. 用 git clone 的話，下面不應印出任何東西，代表檔案沒被改過
git status --short
```

```powershell
# Windows：前兩件事在 PowerShell 做，lint 腳本改到 Git Bash 或 WSL 內跑
Get-ChildItem SKILL.md, template.md, scripts\lint.sh
Get-Content SKILL.md -TotalCount 2
git status --short
```

## 安裝

以 Claude Code 為例；其他 Host 只是目錄不同（見上表）。

```bash
# 1. 直接 clone 到 skills 目錄（已 clone 在別處時改用 ln -s <repo 路徑> ~/.claude/skills/release-readme）
git clone https://github.com/ShibaYui/release-readme.git ~/.claude/skills/release-readme

# 2. 確認裝對
ls ~/.claude/skills/release-readme/SKILL.md ~/.claude/skills/release-readme/scripts/lint.sh
```

重新啟動 Claude Code 後輸入 `/release-readme`，自動完成清單出現這個名稱即安裝成功。

## 快速上手

```bash
# 1. 進到要發佈的專案目錄，啟動 Claude Code
cd <專案目錄> && claude

# 2. 請它寫 README.md；它會先讀建置腳本、程式的 exit 與設定檔讀取位置，並實際跑一次 -version
/release-readme 幫這個專案寫給下載者看的 README.md

# 3. 自己再跑一次檢查，看到 PASSED 才算完成；[warn] 列出的佔位字要補上，或在交付說明裡列出
bash ~/.claude/skills/release-readme/scripts/lint.sh README.md
```

> [!Warning]
> **專案已有 `README.md` 時會被改寫**
>
> 規則要求保留原有正確的技術內容；若現有 README 是長篇操作手冊，它會先問你要不要改用 `hackmd-playbook` 收納成 `playbook.md`。仍建議先 commit 現況，改壞了可以用 `git diff` 比對、`git checkout -- README.md` 復原。

## 設定檔

這個 skill 沒有設定檔，不讀 `~/.config` 或環境變數。它的行為由 skill 目錄內的三個檔案決定，想改規則、骨架或檢查項目就改它們；執行時只會在你的專案目錄寫出 `README.md`，要放示意圖時才多一個 `docs/images/`。

| 檔案 | 位置 | 用途 |
|------|------|------|
| `SKILL.md` | skill 目錄 | 撰寫規則：章節順序與每節內容、GitHub 方言限制、篇幅與凍結規則、交付前檢查 |
| `template.md` | skill 目錄 | README 骨架；產出照這份的章節順序與表格欄位 |
| `scripts/lint.sh` | skill 目錄 | 檢查腳本；規則改了要同步改這裡的檢查 |
| `README.md` | 你的專案目錄 | 產出的短版 README；已存在時改寫，正確的技術內容保留 |
| `docs/images/` | 你的專案目錄（選配） | 「畫面」一節的示意圖與產圖腳本，最多三張、每張 300 KB 內 |

## 結束碼

skill 本身不是執行檔；附帶的 `scripts/lint.sh` 有結束碼，AI 助理與 CI 都靠它判斷結果：

| 代碼 | 意義 | 常見原因 |
|------|------|------|
| 0 | `PASSED`，只有 `[ok]` 與 `[warn]` | `[warn]` 仍要看：佔位字沒替換、超過 150 行、白話版過長、表格超過四欄、圖片超過 300 KB |
| 1 | `FAILED`，至少一個 `[ERR]` | 缺必要章節、第一行不是 `# 專案名`、用了 `[TOC]`、mermaid、HTML 或 `bash=`、提示框類型不對、圖片放錯節或檔案不存在、超過 200 行、沒有「對應版本」、出現個人絕對路徑 |
| 2 | 用法錯誤 | 沒給檔案參數，或指定的檔案不存在 |

## 版本紀錄

- `2026-11-17`：固定加入「白話版」章節；lint 檢查它是否為第一節與長度。
- `2026-11-02`：新增選配的「畫面」示意圖一節（依版面重繪、產圖腳本進 repo、最多三張）；lint 加入圖片位置、alt 文字與檔案存在的檢查。
- `2026-10-29`：首版。完整手冊交給 `hackmd-playbook`，這裡只寫給下載者看的短版 README，附 `scripts/lint.sh`。
- 這個 skill 沒有版本指令，以本節最上面一筆的日期為準；規則更新時會在同一個 commit 改這份 README 的對應版本。
- 變更紀錄：repo 尚無 `CHANGELOG.md`，見 [GitHub commits](https://github.com/ShibaYui/release-readme/commits/main)。

## 授權

MIT License，版權所有 2026 Yu1，全文見 [LICENSE](LICENSE)。可自由複製、修改、放進自己的 skill 集合或商用，只要保留版權與授權聲明。

## 回報問題

到 [GitHub Issues](https://github.com/ShibaYui/release-readme/issues) 回報。請附上：skill 版本（本文件開頭的對應版本，或 clone 目錄內 `git log -1 --format=%h` 的輸出）、Agent Host 與版本（如 `claude --version`）、作業系統、你下的那句指令、`bash scripts/lint.sh README.md` 的完整輸出，以及產出 README 中不對的段落（先遮蔽專案內的敏感資訊）。
