#Requires AutoHotkey v2.0
#SingleInstance Force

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
        ; 0x005 = IMC_GETOPENSTATUS
        res := SendMessage(
            0x283,
            0x005,
            0,
            ,
            "ahk_id " DefaultIMEWnd
        )

        DetectHiddenWindows DetectSave
        return res
    } catch {
        return 0
    }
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
        Send("{vk15}")
        return
    }

    ; 0.4초 이상 누르면 Caps Lock 상태 전환
    SetCapsLockState !GetKeyState("CapsLock", "T")

    ; 길게 누르고 있는 동안 반복 실행되지 않도록
    ; 실제 키를 놓을 때까지 대기
    KeyWait "CapsLock"
}

; Shift + Enter
+Enter:: {
    if WinActive(
        "ahk_class 742DEA58-ED6B-4402-BC11-20DFC6D08040"
    ) {
        Send("+{Enter}")

        if (IME_CHECK("A") != 0)
            Send("{vk15}")
    } else {
        Send("+{Enter}")
    }
}

; Ctrl + Enter
^Enter:: {
    if WinActive("ahk_class Photoshop")
        || WinActive("ahk_class illustrator") {
        Send("^{Enter}")

        if (IME_CHECK("A") != 0)
            Send("{vk15}")
    } else {
        Send("^{Enter}")
    }
}