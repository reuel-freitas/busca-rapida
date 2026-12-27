; Roda o app de verdade como processo auxiliar. É uma cópia, para não mexer no índice de quem está testando
class IndexerProcessTest {
    static Atualiza_o_índice_e_termina_sozinho(ws) {
        DirCopy(A_ScriptDir "\..\src", ws.appFolder "\src")
        FileCopy(A_ScriptDir "\..\BuscaRapida.ahk", ws.appFolder)
        changes := ws.appFolder "\index.changes"
        FileAppend("C:\pasta que não existe`n", changes, "UTF-8-RAW")

        Run('"' A_AhkPath '" /ErrorStdOut "' ws.appFolder '\BuscaRapida.ahk" /index "' changes '"', , "Hide", &processId)
        if ProcessWaitClose(processId, 60) {
            ProcessClose(processId)
            throw Error("o processo auxiliar não terminou")
        }
        AssertTrue(InStr(FileRead(ws.appFolder "\index.log", "UTF-8"), "concluído"), "o log não diz que terminou")
        AssertTrue(FileExist(ws.appFolder "\index.tsv"), "não gravou o índice")
        AssertTrue(!FileExist(changes), "não apagou o recado")
    }
}
