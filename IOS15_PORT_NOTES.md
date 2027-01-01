# WCLab — iPhone 7 / iOS 15.8.8 相容版本

本目錄是 `huami1314/WCLab` 的 iOS 15 移植版，最低部署目標已由 **iOS 16.0** 降為 **iOS 15.0**，可在 iPhone 7（A10 / arm64，iOS 15.8.8）上安裝。

## 已修改的內容

| 項目 | 原本（iOS 16+） | 改為（iOS 15 可用） |
| --- | --- | --- |
| 部署目標 | `project.yml`、`project.pbxproj` = 16.0 | 15.0 |
| 導覽 | `NavigationStack`、`navigationDestination` | `NavigationView`、隱藏 `NavigationLink(isActive:)` |
| 鍵值行 | `LabeledContent` | `CompatLabeledContent`（自訂等價 HStack 實作） |
| 分享 | `ShareLink` | `UIActivityViewController`（擴充 `ShareSheet`） |
| 工具列位置 | `.topBarLeading` / `.topBarTrailing` | `.navigationBarLeading` / `.navigationBarTrailing` |
| 鍵盤 | `.autocorrectionDisabled()`、`TextField(axis: .vertical)` | `.disableAutocorrection(true)`、單行 `TextField`（封裝於 `Compat.swift`） |
| 彈窗 | `.presentationDetents`、`.presentationDragIndicator`、`.interactiveDismissDisabled` | `#available(iOS 16, *)` 保護，iOS 15 使用系統預設整頁 sheet |
| 併發 | `Task.sleep(for: .seconds(5))` | `Task.sleep(nanoseconds:)` |
| 多彈窗限制 | 同一視圖可掛多個 sheet / alert | 合併成單一 enum 狀態（首頁、關於、備份、彩蛋頁） |
| SF Symbols | `key.horizontal`、`photo.badge.plus`（iOS 16+） | `key`、`photo`（全部符號已核對 iOS 15.0 符號表） |
| 版本資訊 / 文件 | 最低 iOS 16.0 | 最低 iOS 15.0（README、Onboarding、繁中/簡中/英文/越南文） |
| 防止回歸 | 無 | `.github/scripts/check-ios15-compat.py`，已接入 `build-ipa.sh` |

Objective-C / C 核心層（`Sources/Core`）原本就大量使用 `dlsym` 動態解析，沒有硬連結 iOS 16 才有的符號，因此無需改動。

## 編譯方式（需要 macOS + Xcode）

本工作環境是 Linux，無法執行 `xcodebuild` 產生 IPA。請在 Mac 上：

```bash
# 需要 Xcode、XcodeGen、ldid
brew install xcodegen ldid
.github/scripts/build-ipa.sh
```

或將本目錄推到自己的 GitHub fork，由 GitHub Actions（`.github/workflows/build.yml`）自動產出：

- `WCLab_<版本>.ipa`：ad-hoc 簽名，側載用（AltStore / SideStore / Sideloadly 等）
- `WCLab_<版本>.tipa`：ldid 偽簽越沙盒，TrollStore 用

## 在 iPhone 7 / iOS 15.8.8 上使用

1. 以側載工具安裝 `.ipa`（預設走 `hotd0g` 通道，不需要 App Group；請確認 iCloud Drive 可用）。
2. 首次啟動看完引導頁後，到 **關於 → 沙盒設定 → 執行沙盒自檢**，確認是否能取得微信容器權限。
3. **巨魔（TrollStore）在此版本可用**：iOS 15.8.7–15.8.8 的 A9–A11 裝置（含 iPhone 7 / A10）CoreTrust 漏洞仍在，但 KFD 已修補，所以 **TrollInstallerX / TrollHelperOTA 不適用**，需改用 **TrollRestore**（電腦 + 還原修改過的備份，先關閉「尋找我的 iPhone」，覆寫「提示/Tips」系統 App 後點 Install TrollStore，並裝上 Persistence Helper）。裝好巨魔後直接安裝 `.tipa`，自檢顯示 `direct: ok` 時可直通微信容器，不受 hotd0g 成敗影響。[安裝指南](https://ios.cfw.guide/installing-trollstore-trollrestore/)
4. 寫入前請徹底關閉微信，寫完再開啟。

## 注意事項

- 原始碼已靜態檢查並移除所有 iOS 16+ SwiftUI / SF Symbols API，但**尚未在實機 iOS 15.8.8 上實際編譯驗證**（Linux 無 Xcode）。若 Xcode 回報任何編譯錯誤，請把錯誤訊息貼回來即可修正。
- `worse_query` 通道是針對 iOS 26/27 的，iOS 15 上會自動失敗並由 `hotd0g` 處理；能否存取微信容器請以「執行沙盒自檢」結果為準。
- `hotd0g` 上游號稱支援 iOS 15.0 – 27.3 RC，但仍仰賴系統 daemon 行為，不同 iOS 15 小版本可能出現差異；若自檢失敗，巨魔 `.tipa` 是最可靠的解法。
