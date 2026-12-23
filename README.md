<div align="center">

# 캡스락 한영키

**capslock-hanyoung — caps lock as the korean/english key**

캡스락을 짧게 누르면 한/영, 길게 누르면 캡스락 · [한국어 설명](#한국어)

AutoHotkey v2 script for Windows: a short Caps Lock press toggles the Korean IME,<br>
a long press toggles Caps Lock, and creative apps snap back to English when the mouse moves.

**[▶ 다운로드 / Download — capslock-hanyoung-v2.3.exe](https://github.com/dostevskii/capslock-hanyoung/releases/download/v2.3/capslock-hanyoung-v2.3.exe)**

</div>

---

![캡스락 한영키 — short press toggles Korean/English, long press toggles Caps Lock, moving the mouse in a creative app returns to English](docs/images/hero.png)

> [!WARNING]
> **Do not use the previous version of Microsoft IME.** Turn off "Previous version of Microsoft IME" in the Windows IME settings before running this script.

## What is capslock-hanyoung?

A small AutoHotkey v2 script that starts at logon through a scheduled task. It turns Caps Lock into the Korean/English (한/영) key, so the key you press most for switching input sits under your left pinky.

It also watches a fixed list of creative apps (Photoshop, Illustrator, Premiere Pro, After Effects, Lightroom Classic, Clip Studio Paint). In those apps, single-key shortcuts break while the IME is in Korean mode, so the script switches back to English as soon as the mouse moves.

It runs elevated so that the key also works in administrator terminals.

## Features

- **Short press (< 0.4 s)** — sends `VK_HANGUL` with the extended scan code `E0 38` (`{vk15sc138}`) through `SendEvent`, the closest match to the physical 한/영 key. Works in Windows Terminal as well.
- **Long press (≥ 0.4 s)** — toggles Caps Lock, once per press.
- **Auto-English in creative apps** — on every mouse move (checked every 20 ms), if the active window class is on the list and the IME is in Korean mode, the script sends 한/영 once.
- **Made for the new Microsoft Korean IME** — since Ver2.3 the Korean/English check reads the conversion mode instead of the open status (see below).

## Controls

There is no window or settings screen — Caps Lock and the mouse are the interface:

| Input | Result |
|---|---|
| Caps Lock, released within 0.4 s | Korean ⇄ English, on release |
| Caps Lock, held for 0.4 s | Caps Lock on/off, while the key is still down |
| Mouse move while a listed app is active | Korean → English; nothing happens if it is already English |

## How auto-English decides

```mermaid
flowchart LR
  T["Every 20 ms"] --> M{"Mouse moved?"}
  M -- yes --> C{"Listed app active?"}
  C -- yes --> K{"IME in Korean?"}
  K -- yes --> S["Send 한/영"]
```

Any "no" ends the check until the next tick. Apps are matched by window class:

| App | Window class |
|---|---|
| Photoshop | `Photoshop` |
| Illustrator | `illustrator` |
| Premiere Pro | `Premiere Pro` |
| After Effects 25.6 | `AE_CApplication_25.6` |
| Lightroom Classic | `AgWinMainFrame` |
| Clip Studio Paint | `742DEA58-ED6B-4402-BC11-20DFC6D08040` |
| Apps built with GTK | `gdkWindowToplevel` |

## How the IME state is read

| Version | Message to the default IME window | Problem |
|---|---|---|
| ≤ Ver2.2 | `WM_IME_CONTROL` + `IMC_GETOPENSTATUS (0x005)` | The new Microsoft IME keeps the open status at 1 after switching back to English, so the script kept toggling in creative apps. |
| Ver2.3 | `WM_IME_CONTROL` + `IMC_GETCONVERSIONMODE (0x001)`, bit `0x1` | Matches the real Korean/English state in the new Microsoft IME (tested 2026-12-18). |

## Versions

| File | Date | Change |
|---|---|---|
| `Switch_AutoEN.ahk` | 2026-02-03 | Original: auto-English in creative apps, Shift+Enter / Ctrl+Enter helpers |
| `Switch_AutoEN_By_John_Ver2.0.ahk` | 2026-08-07 | Adds Caps Lock short/long press |
| `Switch_AutoEN_By_John_Ver2.1.ahk` | 2026-08-23 | Experiment: sets the IME open status directly instead of sending 한/영 |
| `Switch_AutoEN_By_John_Ver2.2.ahk` | 2026-08-23 | Sends `{vk15sc138}` with `SendEvent`; drops Shift+Enter / Ctrl+Enter |
| `Switch_AutoEN_By_John_Ver2.3.ahk` | 2026-12-18 | Reads the conversion mode; fixes auto-English with the new Microsoft IME |

Each version is also a git tag (`v1.0`, `v2.0` … `v2.3`).

## Tech stack

- [AutoHotkey v2](https://www.autohotkey.com/) — script, compiled with Ahk2Exe (64-bit base)
- Windows Task Scheduler — runs the compiled `.exe` at logon with highest privileges
- PowerShell — `Install_AutoHotkey_CapsLock_Task.ps1` registers the task

## Project structure

```
Switch_AutoEN*.ahk                    # one file per version
Install_AutoHotkey_CapsLock_Task.ps1  # registers the "AutoHotkey CapsLock IME" task (points to Ver2.3)
docs/images/                          # README illustration (hero.svg is the source of hero.png)
```

Compiled `.exe` files are not committed; the latest one is on the [Releases page](https://github.com/dostevskii/capslock-hanyoung/releases/latest).

## Getting started

1. Download [`capslock-hanyoung-v2.3.exe`](https://github.com/dostevskii/capslock-hanyoung/releases/download/v2.3/capslock-hanyoung-v2.3.exe) (64-bit Windows, AutoHotkey not required).
2. Double-click it. The file is unsigned, so SmartScreen may ask you to choose **More info → Run anyway**.
3. To start it at logon, press `Win`+`R`, enter `shell:startup`, and put a shortcut to the `.exe` in that folder.

To quit, right-click the green **H** tray icon and choose **Exit**. To use the key in administrator windows, run the `.exe` as administrator.

### Build it yourself

```powershell
# compile
& "C:\Program Files\AutoHotkey\Compiler\Ahk2Exe.exe" /in Switch_AutoEN_By_John_Ver2.3.ahk `
  /out Switch_AutoEN_By_John_Ver2.3.exe /base "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"

# register the logon task (run as administrator)
.\Install_AutoHotkey_CapsLock_Task.ps1
```

The task runs the `.exe` with administrator rights, so keep it in a protected folder such as `C:\Program Files`. If other programs can replace the file, they gain those rights too.

## Known limitations

- `Install_AutoHotkey_CapsLock_Task.ps1` registers the task for the current user and expects the compiled `.exe` in the same folder as the script.
- The app list is matched by window class. `AE_CApplication_25.6` matches one After Effects version only.
- Korean/English state is still kept per window by Windows; the script does not sync it across windows.

## License

© 2026 황보정 / FRAMEWORKS

[GNU General Public License v3.0 only](LICENSE) — covers every version in this repository, including the earlier tags. You may use, change and share it; if you distribute a modified version, publish its source under the same license. There is no warranty.

---

# 한국어

> [!WARNING]
> **이전 버전의 Microsoft IME 사용 금지.** 이 스크립트를 쓰기 전에 Windows 입력기 설정에서 "이전 버전의 Microsoft IME"를 꺼야 합니다.

## 캡스락 한영키란?

Windows용 AutoHotkey v2 스크립트입니다. 로그온할 때 예약 작업으로 시작되며, Caps Lock을 한/영 키로 바꿔 줍니다.

또 정해진 그래픽 프로그램(Photoshop, Illustrator, Premiere Pro, After Effects, Lightroom Classic, 클립 스튜디오)을 지켜봅니다. 이 프로그램들은 한글 상태에서 단축키가 먹지 않기 때문에, 마우스가 움직이면 바로 영문으로 되돌립니다.

관리자 권한으로 연 터미널에서도 키가 듣도록 관리자 권한으로 실행합니다.

## 기능

- **짧게 누르기 (0.4초 미만)** — `VK_HANGUL`과 확장 스캔코드 `E0 38`(`{vk15sc138}`)을 `SendEvent`로 보냅니다. 실제 한/영 키와 가장 비슷하며 Windows Terminal에서도 동작합니다.
- **길게 누르기 (0.4초 이상)** — Caps Lock을 켜고 끕니다. 한 번 누를 때 한 번만 바뀝니다.
- **그래픽 프로그램 자동 영문** — 20ms마다 마우스 이동을 확인하고, 활성 창이 목록에 있고 한글 상태이면 한/영을 한 번 보냅니다.
- **새 Microsoft 한글 입력기 기준** — Ver2.3부터 한/영 판정에 열림 상태 대신 변환 모드를 읽습니다(아래 참고).

## 조작 방법

창이나 설정 화면이 없습니다. Caps Lock과 마우스가 곧 인터페이스입니다:

| 조작 | 동작 |
|---|---|
| Caps Lock을 0.4초 안에 뗌 | 한글 ⇄ 영문 (뗄 때 바뀜) |
| Caps Lock을 0.4초 누르고 있음 | Caps Lock 켜기/끄기 (누르고 있는 동안 바뀜) |
| 목록에 있는 프로그램에서 마우스 이동 | 한글 → 영문. 이미 영문이면 아무 일도 없음 |

## 자동 영문이 판단하는 순서

```mermaid
flowchart LR
  T["20ms마다"] --> M{"마우스가 움직였나?"}
  M -- 예 --> C{"목록의 프로그램인가?"}
  C -- 예 --> K{"한글 상태인가?"}
  K -- 예 --> S["한/영 전송"]
```

하나라도 "아니오"면 다음 확인 때까지 아무것도 하지 않습니다. 프로그램은 창 클래스로 찾습니다:

| 프로그램 | 창 클래스 |
|---|---|
| Photoshop | `Photoshop` |
| Illustrator | `illustrator` |
| Premiere Pro | `Premiere Pro` |
| After Effects 25.6 | `AE_CApplication_25.6` |
| Lightroom Classic | `AgWinMainFrame` |
| Clip Studio Paint | `742DEA58-ED6B-4402-BC11-20DFC6D08040` |
| GTK로 만든 프로그램 | `gdkWindowToplevel` |

## 입력기 상태를 읽는 방법

| 버전 | 기본 IME 창에 보내는 메시지 | 문제 |
|---|---|---|
| Ver2.2 이하 | `WM_IME_CONTROL` + `IMC_GETOPENSTATUS (0x005)` | 새 Microsoft IME는 영문으로 돌아가도 열림 상태가 1로 남아, 그래픽 프로그램에서 한/영이 계속 뒤집혔습니다. |
| Ver2.3 | `WM_IME_CONTROL` + `IMC_GETCONVERSIONMODE (0x001)`, `0x1` 비트 | 새 Microsoft IME에서 실제 한/영과 일치합니다(2026-12-18 시험). |

## 버전

| 파일 | 날짜 | 바뀐 점 |
|---|---|---|
| `Switch_AutoEN.ahk` | 2026-02-03 | 원본: 그래픽 프로그램 자동 영문, Shift+Enter / Ctrl+Enter 보조 |
| `Switch_AutoEN_By_John_Ver2.0.ahk` | 2026-08-07 | Caps Lock 짧게/길게 누르기 추가 |
| `Switch_AutoEN_By_John_Ver2.1.ahk` | 2026-08-23 | 시험판: 한/영 키 대신 IME 열림 상태를 직접 설정 |
| `Switch_AutoEN_By_John_Ver2.2.ahk` | 2026-08-23 | `{vk15sc138}`을 `SendEvent`로 전송, Shift+Enter / Ctrl+Enter 제거 |
| `Switch_AutoEN_By_John_Ver2.3.ahk` | 2026-12-18 | 변환 모드로 판정, 새 Microsoft IME에서 자동 영문 오작동 수정 |

버전마다 git 태그(`v1.0`, `v2.0` … `v2.3`)도 붙어 있습니다.

## 기술 스택

- [AutoHotkey v2](https://www.autohotkey.com/) — 스크립트, Ahk2Exe(64비트 베이스)로 컴파일
- Windows 작업 스케줄러 — 컴파일된 `.exe`를 로그온 때 최고 권한으로 실행
- PowerShell — `Install_AutoHotkey_CapsLock_Task.ps1`이 예약 작업 등록

## 프로젝트 구조

```
Switch_AutoEN*.ahk                    # 버전마다 파일 하나
Install_AutoHotkey_CapsLock_Task.ps1  # "AutoHotkey CapsLock IME" 예약 작업 등록 (Ver2.3 기준)
docs/images/                          # README 그림 (hero.svg가 hero.png의 원본)
```

컴파일된 `.exe`는 저장소에 넣지 않고 [릴리스 페이지](https://github.com/dostevskii/capslock-hanyoung/releases/latest)에 올립니다.

## 시작하기

1. [`capslock-hanyoung-v2.3.exe`](https://github.com/dostevskii/capslock-hanyoung/releases/download/v2.3/capslock-hanyoung-v2.3.exe)를 받습니다(64비트 Windows용, AutoHotkey 설치 불필요).
2. 더블클릭하면 바로 동작합니다. 서명이 없는 파일이라 "Windows의 PC 보호" 창이 뜨면 **추가 정보 → 실행**을 누르세요.
3. 로그인할 때 자동으로 켜려면 `Win`+`R`에 `shell:startup`을 입력하고, 열린 폴더에 exe의 바로 가기를 넣으세요.

끄려면 작업 표시줄 오른쪽의 초록색 **H** 아이콘을 오른쪽 클릭하고 **Exit**를 누릅니다. 관리자 권한으로 연 창에서도 쓰려면 exe를 관리자 권한으로 실행하세요.

### 직접 빌드하기

```powershell
# 컴파일
& "C:\Program Files\AutoHotkey\Compiler\Ahk2Exe.exe" /in Switch_AutoEN_By_John_Ver2.3.ahk `
  /out Switch_AutoEN_By_John_Ver2.3.exe /base "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"

# 로그온 예약 작업 등록 (관리자 권한)
.\Install_AutoHotkey_CapsLock_Task.ps1
```

예약 작업은 `.exe`를 관리자 권한으로 실행합니다. `C:\Program Files`처럼 보호된 폴더에 두세요. 다른 프로그램이 파일을 바꿔치기할 수 있으면 그 프로그램도 관리자 권한을 얻게 됩니다.

## 알려진 제한 사항

- `Install_AutoHotkey_CapsLock_Task.ps1`은 지금 로그인한 사용자로 예약 작업을 등록하며, 컴파일한 `.exe`가 스크립트와 같은 폴더에 있어야 합니다.
- 프로그램 목록은 창 클래스로 찾습니다. `AE_CApplication_25.6`은 After Effects 한 버전에만 맞습니다.
- 한/영 상태는 Windows가 창마다 따로 기억합니다. 스크립트는 창 사이의 한/영을 맞춰 주지 않습니다.

## 라이선스

© 2026 황보정 / FRAMEWORKS

[GNU General Public License v3.0](LICENSE)(이 버전만) — 이전 태그를 포함해 이 저장소의 모든 버전에 적용됩니다. 자유롭게 쓰고 고치고 나눌 수 있으며, 고친 버전을 배포할 때는 같은 라이선스로 소스를 공개해야 합니다. 보증은 없습니다.

---

<div align="center">

© 2026 FRAMEWORKS · producer@frwks.studio · GPL-3.0-only

</div>
