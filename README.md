<div align="center">

# autohotkey-ime-switch

**caps lock as the korean/english key**

AutoHotkey v2 script for Windows: a short Caps Lock press toggles the Korean IME,<br>
a long press toggles Caps Lock, and creative apps snap back to English when the mouse moves.

</div>

---

## What is autohotkey-ime-switch?

A small AutoHotkey v2 script that runs elevated at logon through a scheduled task. It turns Caps Lock into the Korean/English (한/영) key, so the key you press most for switching input sits under your left pinky.

It also watches a fixed list of creative apps (Photoshop, Illustrator, Premiere Pro, After Effects, Lightroom Classic, Clip Studio Paint). In those apps, single-key shortcuts break while the IME is in Korean mode, so the script switches back to English as soon as the mouse moves.

## Features

- **Short press (< 0.4 s)** — sends `VK_HANGUL` with the extended scan code `E0 38` (`{vk15sc138}`) through `SendEvent`, the closest match to the physical 한/영 key. Works in Windows Terminal as well.
- **Long press (≥ 0.4 s)** — toggles Caps Lock, once per press.
- **Auto-English in creative apps** — on every mouse move (checked every 20 ms), if the active window class is on the list and the IME is in Korean mode, the script sends 한/영 once.
- **Works with both Microsoft Korean IMEs** — since Ver2.3 the Korean/English check reads the conversion mode instead of the open status (see below).

## How the IME state is read

| Version | Message to the default IME window | Problem |
|---|---|---|
| ≤ Ver2.2 | `WM_IME_CONTROL` + `IMC_GETOPENSTATUS (0x005)` | The new Microsoft IME keeps the open status at 1 after switching back to English, so the script kept toggling in creative apps. |
| Ver2.3 | `WM_IME_CONTROL` + `IMC_GETCONVERSIONMODE (0x001)`, bit `0x1` | Matches the real Korean/English state in both the legacy and the new IME (tested 2026-12-18). |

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
Install_AutoHotkey_CapsLock_Task.ps1  # registers the "AutoHotkey CapsLock IME" task (written for Ver2.2)
```

Compiled `.exe` files and task backups are kept locally and not committed.

## Getting started

```powershell
# compile
& "C:\Program Files\AutoHotkey\Compiler\Ahk2Exe.exe" /in Switch_AutoEN_By_John_Ver2.3.ahk `
  /out Switch_AutoEN_By_John_Ver2.3.exe /base "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"

# register the logon task (run as administrator)
.\Install_AutoHotkey_CapsLock_Task.ps1
```

## Known limitations

- `Install_AutoHotkey_CapsLock_Task.ps1` still points to the Ver2.2 `.exe` and a fixed user/PC name. The live task was switched to Ver2.3 by hand.
- The app list is matched by window class. `AE_CApplication_25.6` matches one After Effects version only.
- Korean/English state is still kept per window by Windows; the script does not sync it across windows.

---

# 한국어

## autohotkey-ime-switch는?

Windows용 AutoHotkey v2 스크립트입니다. 로그온할 때 예약 작업으로 관리자 권한으로 실행되며, Caps Lock을 한/영 키로 바꿔 줍니다.

또 정해진 그래픽 프로그램(Photoshop, Illustrator, Premiere Pro, After Effects, Lightroom Classic, 클립 스튜디오)을 지켜봅니다. 이 프로그램들은 한글 상태에서 단축키가 먹지 않기 때문에, 마우스가 움직이면 바로 영문으로 되돌립니다.

## 기능

- **짧게 누르기 (0.4초 미만)** — `VK_HANGUL`과 확장 스캔코드 `E0 38`(`{vk15sc138}`)을 `SendEvent`로 보냅니다. 실제 한/영 키와 가장 비슷하며 Windows Terminal에서도 동작합니다.
- **길게 누르기 (0.4초 이상)** — Caps Lock을 켜고 끕니다. 한 번 누를 때 한 번만 바뀝니다.
- **그래픽 프로그램 자동 영문** — 20ms마다 마우스 이동을 확인하고, 활성 창이 목록에 있고 한글 상태이면 한/영을 한 번 보냅니다.
- **두 Microsoft 한글 입력기 모두 지원** — Ver2.3부터 한/영 판정에 열림 상태 대신 변환 모드를 읽습니다(아래 참고).

## 입력기 상태를 읽는 방법

| 버전 | 기본 IME 창에 보내는 메시지 | 문제 |
|---|---|---|
| Ver2.2 이하 | `WM_IME_CONTROL` + `IMC_GETOPENSTATUS (0x005)` | 새 Microsoft IME는 영문으로 돌아가도 열림 상태가 1로 남아, 그래픽 프로그램에서 한/영이 계속 뒤집혔습니다. |
| Ver2.3 | `WM_IME_CONTROL` + `IMC_GETCONVERSIONMODE (0x001)`, `0x1` 비트 | 이전 버전 IME와 새 IME 모두에서 실제 한/영과 일치합니다(2026-12-18 시험). |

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
Install_AutoHotkey_CapsLock_Task.ps1  # "AutoHotkey CapsLock IME" 예약 작업 등록 (Ver2.2 기준)
```

컴파일된 `.exe`와 예약 작업 백업은 PC에만 두고 올리지 않습니다.

## 시작하기

```powershell
# 컴파일
& "C:\Program Files\AutoHotkey\Compiler\Ahk2Exe.exe" /in Switch_AutoEN_By_John_Ver2.3.ahk `
  /out Switch_AutoEN_By_John_Ver2.3.exe /base "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"

# 로그온 예약 작업 등록 (관리자 권한)
.\Install_AutoHotkey_CapsLock_Task.ps1
```

## 알려진 제한 사항

- `Install_AutoHotkey_CapsLock_Task.ps1`은 아직 Ver2.2 `.exe`와 고정된 사용자/PC 이름을 가리킵니다. 실제 예약 작업은 직접 Ver2.3으로 바꿨습니다.
- 프로그램 목록은 창 클래스로 찾습니다. `AE_CApplication_25.6`은 After Effects 한 버전에만 맞습니다.
- 한/영 상태는 Windows가 창마다 따로 기억합니다. 스크립트는 창 사이의 한/영을 맞춰 주지 않습니다.

---

<div align="center">

© 2026 FRAMEWORKS · producer@frwks.studio · All rights reserved.

</div>
