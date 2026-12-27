; Mantém o índice em dia sem o usuário pedir: varredura completa ao abrir e de tempos em tempos,
; e parcial, segundos depois, quando algo é instalado, copiado ou removido.
class IndexScheduler {
    static FULL_EVERY := 6 * 60 * 60 * 1000     ; ms entre varreduras completas
        , FULL_MIN_GAP := 30 * 60 * 1000        ; mesmo quando o Windows perde avisos de mudança
        , RUN_GAP := 15 * 1000                  ; entre um processo auxiliar e outro
        , RUN_LIMIT := 30 * 60 * 1000           ; acima disso o processo auxiliar travou
        , TOO_MANY := 100                       ; com tantos itens na fila, compensa varrer tudo

    ; onUpdate é chamada quando há um índice novo para carregar
    static Start(onUpdate) {
        this.onUpdate := onUpdate
        this.queue := ChangeQueue()
        this.process := 0, this.processId := 0
        this.lastRun := -this.RUN_GAP, this.lastFull := 0
        this.lastError := ""
        this.indexTime := this.ReadIndexTime()
        this.drives := TextMap()                                            ; disco → vigias (nenhum em discos externos)
        this.registryWatchers := []
        this.UpdateDrives()
        this.haveDrivesChanged := false
        OnMessage(0x0219, (*) => this.haveDrivesChanged := true)            ; WM_DEVICECHANGE: conectou ou removeu um disco
        for key in Concat(RegistryKeys("Uninstall"), RegistryKeys("App Paths"), [STORE_PACKAGES_KEY])
            try this.registryWatchers.Push(RegistryWatcher(key))        ; nem toda chave existe em todo Windows
        ; Sem índice é a primeira vez: já começa. Senão deixa o Windows terminar de iniciar
        this.fullDue := A_TickCount + (this.indexTime ? 60 * 1000 : 0)
        SetTimer(ObjBindMethod(this, "Tick"), 1000)
        OnExit((*) => this.Stop())
    }

    static RequestFullScan() {
        this.fullDue := A_TickCount
    }

    ; O processo auxiliar não sobrevive ao app. Pode parar a qualquer momento: o índice é trocado de uma vez só
    static Stop() {
        if (this.HasOwnProp("process") && this.process)
            ProcessClose(this.processId)
    }

    ; Um erro aqui não pode abrir uma caixa de mensagem a cada segundo
    static Tick() {
        try {
            if this.haveDrivesChanged
                this.haveDrivesChanged := false, this.UpdateDrives()
            this.CollectChanges()
            this.FinishRun()
            this.LoadNewIndex()
            this.StartDueRun()
        } catch as e {
            if (e.Message != this.lastError)
                IndexLog(INDEX_LOG).Add("ERRO ao acompanhar mudanças: " e.Message)
            this.lastError := e.Message
        }
    }

    ; ================= O que mudou =================
    static UpdateDrives() {
        isStartup := !this.HasOwnProp("rules")
        connected := LocalDrives()
        this.rules := FolderRules.ForThisComputer(connected)
        previous := this.drives
        this.drives := TextMap()
        for drive in connected {
            this.drives[drive] := previous.Get(drive, [])
            if (!isStartup && !previous.Has(drive))
                this.queue.Add(drive)
        }
        this.WatchDrives()
    }

    ; Vigia os discos internos que ainda não têm vigia. Os externos são varridos ao ser conectados:
    ; vigiá-los impediria "remover com segurança"
    static WatchDrives() {
        for drive, watchers in this.drives.Clone()
            if (!watchers.Length && !IsExternalDrive(drive))
                for kind in [FolderWatcher.FILES, FolderWatcher.FOLDERS]
                    try watchers.Push(FolderWatcher(drive, kind))       ; sem avisos, ainda há a varredura periódica
    }

    static CollectChanges() {
        for drive, watchers in this.drives.Clone() {
            try {
                for watcher in watchers
                    this.ReviewChanges(watcher.kind, watcher.Poll())
            } catch {
                this.drives[drive] := []        ; disco com defeito: volta a vigiar na próxima varredura completa
                this.AnticipateFullScan()
            }
        }
        for watcher in this.registryWatchers
            if watcher.Poll()
                this.queue.Add(RECHECK_SOURCES)
    }

    static ReviewChanges(kind, result) {
        if result.isIncomplete
            this.AnticipateFullScan()
        if (kind = FolderWatcher.FOLDERS) {
            for path in ReviewFolderChanges(result.changes, this.rules)
                this.queue.Add(path)
            return
        }
        for change in result.changes
            if (key := ReviewFileChange(change, this.rules))
                this.queue.Add(key)
    }

    static AnticipateFullScan() {
        this.fullDue := Min(this.fullDue, Max(A_TickCount, this.lastFull + this.FULL_MIN_GAP))
    }

    ; ================= Processo auxiliar =================
    static StartDueRun() {
        if (this.process || A_TickCount - this.lastRun < this.RUN_GAP)
            return
        if (A_TickCount >= this.fullDue || this.queue.Count > this.TOO_MANY) {
            this.WatchDrives()
            this.queue.Clear()
            this.lastFull := A_TickCount
            this.fullDue := A_TickCount + this.FULL_EVERY
            this.Launch("")
            return
        }
        due := this.queue.TakeDue()
        if !due.Length
            return
        list := ""
        for path in due
            if (path != RECHECK_SOURCES)
                list .= path "`n"
        file := FileOpen(INDEX_CHANGES, "w", "UTF-8-RAW")
        file.Write(list)
        file.Close()
        this.Launch('"' INDEX_CHANGES '"')
    }

    static Launch(argument) {
        static SYNCHRONIZE := 0x100000, QUERY_LIMITED_INFORMATION := 0x1000
        program := A_IsCompiled ? '"' A_ScriptFullPath '"' : '"' A_AhkPath '" "' A_ScriptFullPath '"'
        Run(program " /index " argument, A_ScriptDir, "Hide", &processId)
        this.processId := processId
        this.process := DllCall("OpenProcess", "uint", SYNCHRONIZE | QUERY_LIMITED_INFORMATION, "int", false, "uint", processId, "ptr")
        this.lastRun := A_TickCount
    }

    static FinishRun() {
        if !this.process
            return
        isRunning := DllCall("WaitForSingleObject", "ptr", this.process, "uint", 0) != 0
        if (isRunning && A_TickCount - this.lastRun < this.RUN_LIMIT)
            return
        if isRunning
            ProcessClose(this.processId)
        DllCall("GetExitCodeProcess", "ptr", this.process, "uint*", &exitCode := 0)
        if (isRunning || exitCode)
            this.AnticipateFullScan()           ; deu errado: o index.log diz por quê, e tenta de novo mais tarde
        DllCall("CloseHandle", "ptr", this.process)
        this.process := 0, this.processId := 0
        this.lastRun := A_TickCount
    }

    static LoadNewIndex() {
        time := this.ReadIndexTime()
        if (time = this.indexTime)
            return
        this.indexTime := time
        (this.onUpdate)()
    }

    static ReadIndexTime() => FileExist(INDEX_FILE) ? FileGetTime(INDEX_FILE) FileGetSize(INDEX_FILE) : ""
}
