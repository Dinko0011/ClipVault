#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

#Include src\Utilities\Logger.ahk
#Include src\Settings\SettingsManager.ahk
#Include src\Storage\FileStore.ahk
#Include src\Storage\IniStore.ahk
#Include src\Storage\StorageManager.ahk
#Include src\Storage\RecoveryManager.ahk
#Include src\Search\SearchEngine.ahk
#Include src\History\HistoryManager.ahk
#Include src\Clipboard\ClipboardMonitor.ahk
#Include src\GUI\MainWindow.ahk
#Include src\Integration\WindowManager.ahk
#Include src\Integration\Hotkeys.ahk
#Include src\Integration\StartupManager.ahk
#Include src\Core\Application.ahk

try {
    global ClipVaultApp := Application()
    ClipVaultApp.Start()
} catch Error as err {
    MsgBox("ClipVault could not start.`n`n" err.Message, "ClipVault - Startup error", "Iconx")
    ExitApp(1)
}
