; Traduz avisos de mudança no disco em "o que o indexador precisa rever"

; Chave que pede só uma nova consulta às fontes (menu Iniciar, Steam, registro), sem varrer arquivos
RECHECK_SOURCES := "*"

; Devolve RECHECK_SOURCES, o caminho a varrer de novo ou "" quando a mudança não interessa
ReviewFileChange(change, rules) {
    static SOURCE_FILES := "i)\\steamapps\\appmanifest_\d+\.acf$|\\EpicGamesLauncher\\Data\\Manifests\\[^\\]+\.item$|\\Start Menu\\.*\.(lnk|url|appref-ms)$"
    if (change.path ~= SOURCE_FILES)
        return RECHECK_SOURCES
    isNew := change.action = FolderWatcher.ADDED || change.action = FolderWatcher.RENAMED_TO
    if (!isNew || !IsExePath(change.path) || rules.IsBlocked(change.path))
        return ""
    folder := ParentFolder(change.path)
    return rules.IsShared(folder) ? change.path : folder        ; em Downloads, por exemplo, o arquivo vale por si
}

; Uma pasta movida ou renomeada chega pronta, sem avisos sobre os arquivos de dentro. Já uma pasta criada
; agora está vazia, e os arquivos dela vão gerar os próprios avisos. Mover aparece como "removida" + "adicionada"
ReviewFolderChanges(changes, rules) {
    paths := [], hasRemoval := false
    for change in changes
        if (change.action = FolderWatcher.REMOVED)
            hasRemoval := true
    for change in changes {
        isMoved := change.action = FolderWatcher.RENAMED_TO || (change.action = FolderWatcher.ADDED && (hasRemoval || IsOldFolder(change.path)))
        if (isMoved && !rules.IsBlocked(change.path))
            paths.Push(change.path)
    }
    return paths
}

; Mover de lugar mantém a data de criação
IsOldFolder(path) {
    try
        return DateDiff(A_Now, FileGetTime(path, "C"), "Seconds") > 60
    return false
}

; Fila do que precisa ser revisto. Espera as mudanças sossegarem, para não rodar no meio de uma instalação,
; e revê cada item uma segunda vez mais tarde: o .exe pode ter sido criado antes de terminar de ser gravado
class ChangeQueue {
    static QUIET := 5000, MAX_WAIT := 60000, SECOND_LOOK := 60000

    __New() {
        this.entries := TextMap()
    }

    Count => this.entries.Count

    Add(key, now := A_TickCount) {
        entry := this.entries.Get(key, "")
        if (!entry || entry.isSecondLook)
            entry := this.entries[key] := {since: now, isSecondLook: false}
        entry.due := Min(now + ChangeQueue.QUIET, entry.since + ChangeQueue.MAX_WAIT)
    }

    TakeDue(now := A_TickCount) {
        due := []
        for key, entry in this.entries.Clone() {
            if (entry.due > now)
                continue
            due.Push(key)
            if entry.isSecondLook
                this.entries.Delete(key)
            else
                entry.isSecondLook := true, entry.due := now + ChangeQueue.SECOND_LOOK
        }
        return due
    }

    Clear() => this.entries.Clear()
}
