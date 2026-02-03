#Requires AutoHotkey v2.0
#SingleInstance Force

; 전역 변수 설정
global LastX := 0
global LastY := 0

; 좌표 모드 설정 (v2 문법)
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
            
        ; v2 SendMessage 문법
        DefaultIMEWnd := DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", hWnd, "Ptr")
        DetectSave := A_DetectHiddenWindows
        DetectHiddenWindows True
        
        ; 0x283 = WM_IME_CONTROL, 0x005 = IMC_GETOPENSTATUS
        res := SendMessage(0x283, 0x005, 0, , "ahk_id " DefaultIMEWnd)
        
        DetectHiddenWindows DetectSave
        return res
    } catch {
        return 0
    }
}

/**
 * 마우스 이동 시 및 특정 조건에서 IME를 영문으로 전환하는 메인 로직
 */
CheckIMEStatus() {
    global LastX, LastY
    
    MouseGetPos &CurrentX, &CurrentY
    
    ; 마우스가 움직였는지 확인
    if (CurrentX != LastX || CurrentY != LastY) {
        ; 체크 대상 클래스 목록
        TargetClasses := [
            "742DEA58-ED6B-4402-BC11-20DFC6D08040", ; 클립스튜디오
            "Photoshop",
            "illustrator",
            "Premiere Pro",
            "AgWinMainFrame", ; 라이트룸 클래식
            "gdkWindowToplevel",
            "AE_CApplication_25.6" ; 애프터이펙스
        ]
        
        isTargetActive := false
        for cls in TargetClasses {
            if WinActive("ahk_class " cls) {
                isTargetActive := true
                break
            }
        }
        
        if (isTargetActive) {
            if (IME_CHECK("A") != 0) {
                Send("{vk15}") ; 한영 전환 키 (vk15sc138 대신 간단히 vk15 사용 가능)
            }
        }
        
        ; 마지막 좌표 갱신
        LastX := CurrentX
        LastY := CurrentY
    }
}

; --- 핫키 설정 ---

; Shift + Enter
+Enter:: {
    if WinActive("ahk_class 742DEA58-ED6B-4402-BC11-20DFC6D08040") {
        Send("+{Enter}")
        if (IME_CHECK("A") != 0)
            Send("{vk15}")
    } else {
        Send("+{Enter}")
    }
}

; Ctrl + Enter
^Enter:: {
    if WinActive("ahk_class Photoshop") || WinActive("ahk_class illustrator") {
        Send("^{Enter}")
        if (IME_CHECK("A") != 0)
            Send("{vk15}")
    } else {
        Send("^{Enter}")
    }
}