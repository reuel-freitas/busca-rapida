; Configurações do app. Para personalizar, é só este arquivo que você precisa editar.

; ================= Busca =================
HOTKEY_OPEN := "!Space"        ; Alt+Espaço  (^Space = Ctrl+Espaço, ^!Space = Ctrl+Alt+Espaço)
MAX_RESULTS := 8
; Os apps instalados e portáteis são achados sozinhos (ver src\discovery). Aqui entram pastas que você quer
; listar por inteiro, inclusive scripts e atalhos (busca recursiva). Ex.: "C:\Tools", "\\servidor\apps"
EXTRA_DIRS  := [
    ; "C:\Tools",
]
EXTRA_EXT   := "exe,lnk,bat,cmd,ps1,url"

; ================= Aparência =================
WIDTH  := 680
ROW_H  := 42                   ; altura de cada linha (espaçamento entre apps)
ICON   := 24                   ; tamanho do ícone

; Cores (RRGGBB)
C_KEY    := "141416"           ; cor "transparente" (vira vidro) — não use em outro lugar
C_SEL    := "3A3A40"           ; fundo do item selecionado
C_LINE   := "3A3A3A"
C_TEXT   := "F5F5F5"
C_SUB    := "9A9A9A"
C_BORDER := 0x484848           ; 0xBBGGRR
GLASS_TINT := 0x90181818       ; 0xAABBGGRR — AA = opacidade do vidro (00 = transparente, FF = sólido)

; ================= App =================
APP_NAME    := "Busca Rápida"
APP_EXE     := "BuscaRapida.exe"
INSTALL_DIR := EnvGet("LOCALAPPDATA") "\BuscaRapida"
INSTALL_EXE := INSTALL_DIR "\" APP_EXE
STARTUP_LNK := A_Startup "\" APP_NAME ".lnk"
MENU_LNK    := A_Programs "\" APP_NAME ".lnk"

; Arquivos que o app grava, ao lado do executável
HISTORY_FILE  := A_ScriptDir "\history.ini"
INDEX_FILE    := A_ScriptDir "\index.tsv"          ; apps achados fora do menu Iniciar
INDEX_LOG     := A_ScriptDir "\index.log"          ; resumo da última indexação
INDEX_CHANGES := A_ScriptDir "\index.changes"      ; recado para o processo auxiliar: o que varrer de novo
