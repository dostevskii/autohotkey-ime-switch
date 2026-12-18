#Requires AutoHotkey v2.0
#SingleInstance Force

; Switch_AutoEN_By_John Ver2.3
; - Ver2.2를 기초로 작성
; - IME_CHECK가 열림 상태(IMC_GETOPENSTATUS) 대신 변환 모드(IMC_GETCONVERSIONMODE)의
;   한글 비트(0x1)를 읽음. 새 Microsoft IME는 영문으로 돌아가도 열림 상태가 1로 남아
;   Adobe 앱에서 영문인데도 한/영 키를 보내는 문제가 있었음 (2026-12-18).
;   변환 모드는 이전 버전 IME와 새 IME 모두에서 실제 한/영과 일치함.
; - Caps Lock 짧게 누르기에서 실제 한/영 키에 가까운
;   VK_HANGUL(0x15) + 확장 스캔코드(E0 38)를 Event 방식으로 전송
; - Shift+Enter 및 Ctrl+Enter 핫키는 등록하지 않음

; 전역 변수 설정
global LastX := 0
global LastY := 0

; 좌표 모드 설정
CoordMode "Mouse", "Screen"
MouseGetPos &LastX, &LastY

; 20ms마다 실행되는 타이머 설정
SetTimer CheckIMEStatus, 20

/**
 * IME 상태를 체크하는 함수
 * @param WinTitle 대상 창 타이틀 (기본값 "A"는 활성창)
 * @returns {Integer} 0: 영문, 1: 한글 (또는 그 외 언어)
 */
IME_CHECK(WinTitle := "A") {
    try {
        hWnd := WinExist(WinTitle)
        if !hWnd
            return 0

        DefaultIMEWnd := DllCall(
            "imm32\ImmGetDefaultIMEWnd",
            "Ptr", hWnd,
            "Ptr"
        )

        DetectSave := A_DetectHiddenWindows
        DetectHiddenWindows True

        ; 0x283 = WM_IME_CONTROL
        ; 0x001 = IMC_GETCONVERSIONMODE (0x1 비트 = 한글)
        res := SendMessage(
            0x283,
            0x001,
            0,
            ,
            "ahk_id " DefaultIMEWnd
        )

        DetectHiddenWindows DetectSave
        return res & 1
    } catch {
        return 0
    }
}

/**
 * 실제 한/영 키에 가까운 키 이벤트를 전송
 *
 * 이 PC에서 VK_HANGUL(0x15)은 확장 스캔코드 E0 38로 매핑된다.
 * AutoHotkey에서는 이를 sc138로 표기한다.
 * SendEvent를 사용해 Windows Terminal/Codex의 raw 입력 경로에서도
 * 물리 키 입력과 최대한 비슷하게 전달한다.
 */
IME_TOGGLE_BY_KEY() {
    SendEvent("{vk15sc138}")
}

/**
 * 마우스 이동 시 특정 프로그램에서
 * IME를 영문으로 전환하는 메인 로직
 */
CheckIMEStatus() {
    global LastX, LastY

    MouseGetPos &CurrentX, &CurrentY

    ; 마우스가 움직였는지 확인
    if (CurrentX != LastX || CurrentY != LastY) {
        TargetClasses := [
            "742DEA58-ED6B-4402-BC11-20DFC6D08040", ; 클립스튜디오
            "Photoshop",
            "illustrator",
            "Premiere Pro",
            "AgWinMainFrame",       ; 라이트룸 클래식
            "gdkWindowToplevel",
            "AE_CApplication_25.6"  ; 애프터이펙트
        ]

        isTargetActive := false

        for cls in TargetClasses {
            if WinActive("ahk_class " cls) {
                isTargetActive := true
                break
            }
        }

        if isTargetActive {
            if (IME_CHECK("A") != 0)
                Send("{vk15}")
        }

        ; 마지막 좌표 갱신
        LastX := CurrentX
        LastY := CurrentY
    }
}

; ============================================================
; 핫키 설정
; ============================================================

/**
 * Caps Lock
 *
 * 짧게 누르기: 한/영 전환
 * 0.4초 이상 누르기: Caps Lock 켜기/끄기
 *
 * $ : 스크립트가 발생시킨 키 입력에 의해 재호출되는 것 방지
 * * : Shift, Ctrl 등의 조합 상태에서도 감지
 */
$*CapsLock:: {
    ; 0.4초 안에 키를 놓으면 짧게 누른 것으로 판단
    if KeyWait("CapsLock", "T0.4") {
        IME_TOGGLE_BY_KEY()
        return
    }

    ; 0.4초 이상 누르면 Caps Lock 상태 전환
    SetCapsLockState !GetKeyState("CapsLock", "T")

    ; 길게 누르고 있는 동안 반복 실행되지 않도록
    ; 실제 키를 놓을 때까지 대기
    KeyWait "CapsLock"
}
