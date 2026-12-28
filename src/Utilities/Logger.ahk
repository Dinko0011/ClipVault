class Logger {
    __New(path := "") {
        this.path := path

        if this.path = ""
            this.path := EnvGet("LOCALAPPDATA") "\ClipVault\logs\clipvault.log"
        SplitPath(this.path, , &directory)
        DirCreate(directory)
    }

    Info(message) {
        this.Write("INFO", message)
    }

    Warn(message) {
        this.Write("WARN", message)
    }

    Error(message) {
        this.Write("ERROR", message)
    }

    Write(level, message) {
        timestamp := FormatTime(, "yyyy-MM-dd HH:mm:ss")
        line := "[" timestamp "] [" level "] " message "`n"
        try FileAppend(line, this.path, "UTF-8")
    }
}