# <專案名>

<一句話：這是什麼、給誰用、解決什麼問題。>

本文件對應版本 `<版本字串，與 -version 輸出一致>`。完整操作手冊、流程圖與故障排除見 <playbook 連結>。

## 白話版：這是什麼、怎麼用

<用 2–3 句話和一個生活比喻說這個工具看的是什麼、產出什麼，寫給第一次聽到它的人。>

它做的幾件事：

1. **<動詞>**：<一行>
2. **<動詞>**：<一行>
3. **<動詞>**：<一行>

裝好以後（見下面的「安裝」與「快速上手」），每天一句：

```bash
<app> <每天那一句>
```

<跑完會看到什麼，1–2 句。>想自己查：

```bash
<app> <查詢一>        # <這是在看什麼>
<app> <查詢二>        # <這是在看什麼>
```

它不做的事：<讀者最容易誤會的 2–3 點，一段寫完>。要先有的東西：<一句話>。

## 支援平台與下載

從 <Release 頁／`dist/`／內部共享路徑> 取得對應檔案，下載即可用，不需編譯。

| 平台 | 檔名 |
|------|------|
| Apple Silicon Mac | `<app>_darwin_arm64` |
| Intel Mac | `<app>_darwin_amd64` |
| Linux x86_64 | `<app>_linux_amd64` |
| Windows x64 | `<app>_windows_amd64.exe` |

目標機器另需 <執行期必要的外部工具，例如 p4 CLI> 在 `PATH` 上；<選配工具與用途>。

## 校驗

同目錄的 `<SHA256SUMS>` 列出每個檔案的 SHA-256。

```bash
# macOS
shasum -a 256 -c <SHA256SUMS>

# Linux
sha256sum -c <SHA256SUMS>
```

```powershell
# Windows：比對輸出的 Hash 與 <SHA256SUMS> 內的值
Get-FileHash .\<app>_windows_amd64.exe -Algorithm SHA256
```

> [!Warning]
> **macOS 會隔離瀏覽器下載的執行檔**
>
> 執行前先解除隔離標記：`xattr -d com.apple.quarantine <檔案>`。只對校驗值核對過的檔案這麼做。

## 安裝

```bash
# 1. 放進 PATH 並改名
install -m 755 <app>_darwin_arm64 ~/bin/<app>

# 2. 確認裝對
<app> -version
```

## 快速上手

```bash
# 1. 產生設定檔
<app> -init-config <必要參數>

# 2. 第一次執行
<app> <最常用的參數>
```

## 畫面

<沒有畫面的工具刪掉本節。>三張圖依 `<app>` 的版面與訊息重繪，是示意圖不是截圖；版面改了執行 `python3 docs/images/build_screens.py` 重新產生。

![<畫面一在做什麼，一句話>](docs/images/<screen-1>.png)

![<畫面二在做什麼，一句話>](docs/images/<screen-2>.png)

## 設定檔

| 設定檔 | 路徑 | 用途 |
|------|------|------|
| `config.json` | `~/.config/<app>/config.json` | <第一次一定要填的鍵與用途> |

其餘設定鍵見 <playbook 連結>。

## 結束碼

| 代碼 | 意義 | 常見原因 |
|------|------|------|
| 0 | 正常結束 | |
| 1 | <意義> | <原因> |
| 2 | <意義> | <原因> |

## 自行編譯

<不從原始碼建置的專案刪掉本節>

```bash
# 需要 <工具鏈與版本>；產出 <路徑>
VERSION=<版本> <建置指令>
```

## 版本紀錄

- `<版本>`：<一行摘要>
- 變更紀錄：[CHANGELOG.md](CHANGELOG.md)／<Release 頁>

## 授權

<授權名稱>，見 [LICENSE](LICENSE)。<內部工具改寫：僅供 <團隊> 內部使用。>

## 回報問題

<issue tracker／頻道／負責人>。回報時請附上 `<app> -version` 的輸出、作業系統與架構、完整錯誤訊息。
