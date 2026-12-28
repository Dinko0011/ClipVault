class WindowManager {
    __New(mainWindow) {
        this.mainWindow := mainWindow
    }

    Show() {
        this.mainWindow.Show()
    }

    Hide() {
        this.mainWindow.Hide()
    }

    Toggle() {
        if this.IsVisible()
            this.Hide()
        else
            this.Show()
    }

    IsVisible() {
        hwnd := this.mainWindow.gui.Hwnd
        return WinExist("ahk_id " hwnd) && !!(WinGetStyle("ahk_id " hwnd) & 0x10000000)
    }

    Focus() {
        if !this.IsVisible()
            this.Show()

        WinActivate("ahk_id " this.mainWindow.gui.Hwnd)
    }
}