#Requires AutoHotkey v2.0
#SingleInstance Off
#NoTrayIcon
#Warn VarUnset, StdOut
#Warn Unreachable, StdOut
; Roda todos os testes e escreve o resultado na saída padrão. Use .\test.ps1
; Avisos e erros também vão para a saída: uma caixa de mensagem deixaria os testes parados

#Include ..\src\Config.ahk
#Include ..\src\Search.ahk
#Include ..\src\History.ahk
#Include ..\src\Catalog.ahk
#Include ..\src\Launcher.ahk
#Include ..\src\discovery\Paths.ahk
#Include ..\src\discovery\Drives.ahk
#Include ..\src\discovery\Names.ahk
#Include ..\src\discovery\Executable.ahk
#Include ..\src\discovery\Classification.ahk
#Include ..\src\discovery\FolderListing.ahk
#Include ..\src\discovery\FolderRules.ahk
#Include ..\src\discovery\FileScanner.ahk
#Include ..\src\discovery\KnownApps.ahk
#Include ..\src\discovery\sources\StartMenu.ahk
#Include ..\src\discovery\sources\Steam.ahk
#Include ..\src\discovery\sources\EpicGames.ahk
#Include ..\src\discovery\sources\WindowsRegistry.ahk
#Include ..\src\indexing\IndexStore.ahk
#Include ..\src\indexing\Indexer.ahk
#Include ..\src\indexing\Watchers.ahk
#Include ..\src\indexing\Changes.ahk
#Include ..\src\ui\Graphics.ahk
#Include ..\src\ui\Icons.ahk
#Include ..\src\ui\ResultList.ahk
#Include ..\src\ui\SearchWindow.ahk

#Include Framework.ahk
#Include NamesTest.ahk
#Include ClassificationTest.ahk
#Include ExecutableTest.ahk
#Include SteamTest.ahk
#Include EpicGamesTest.ahk
#Include WindowsRegistryTest.ahk
#Include FolderRulesTest.ahk
#Include FileScannerTest.ahk
#Include KnownAppsTest.ahk
#Include IndexStoreTest.ahk
#Include IndexerTest.ahk
#Include ChangesTest.ahk
#Include WatchersTest.ahk
#Include SearchTest.ahk
#Include HistoryTest.ahk
#Include CatalogTest.ahk
#Include SearchWindowTest.ahk
#Include IndexerProcessTest.ahk
#Include ThisComputerTest.ahk

OnError((e, *) => (Print("ERRO fora de um teste: " e.Message "`n" e.Stack), ExitApp(2)))
Tests.Run(NamesTest, ClassificationTest, ExecutableTest, SteamTest, EpicGamesTest, WindowsRegistryTest, FolderRulesTest, FileScannerTest
    , KnownAppsTest, IndexStoreTest, IndexerTest, ChangesTest, WatchersTest, SearchTest, HistoryTest, CatalogTest
    , SearchWindowTest, IndexerProcessTest, ThisComputerTest)
