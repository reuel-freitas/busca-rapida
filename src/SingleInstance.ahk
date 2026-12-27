; Só um Busca Rápida por vez: abrir de novo substitui o que estava rodando.
; É o mesmo que "#SingleInstance Force", que não serve aqui: ele fecharia o app principal toda vez que
; o processo auxiliar (/index), que usa o mesmo executável, começasse.

CloseOtherInstances() {
    previousMode := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    title := WinGetTitle(A_ScriptHwnd)              ; caminho do script: igual em todas as instâncias dele
    for hwnd in WinGetList("ahk_class AutoHotkey") {
        try {
            if (hwnd = A_ScriptHwnd || WinGetTitle(hwnd) != title)
                continue
            processId := WinGetPID(hwnd)
            PostMessage(0x0010, 0, 0, , hwnd)       ; WM_CLOSE
            if ProcessWaitClose(processId, 2)
                ProcessClose(processId)
        }
    }
    DetectHiddenWindows(previousMode)
}

; O processo auxiliar troca de título para não ser confundido com o app
HideFromOtherInstances() {
    previousMode := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    WinSetTitle(APP_NAME " (indexador)", A_ScriptHwnd)
    DetectHiddenWindows(previousMode)
}
