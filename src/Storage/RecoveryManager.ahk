class RecoveryManager {
    __New(storage, log) {
        this.storage := storage
        this.log := log
    }

    Recover() {
        checked := 0
        incomplete := 0
        temporary := 0

        Loop Files, this.storage.historyDir "\*.tmp", "F" {
            temporary++
            this.log.Call("WARN", "Temporary file found: " A_LoopFileName)
        }

        Loop Files, this.storage.historyDir "\*.ini", "F" {
            id := RegExReplace(A_LoopFileName, "\.ini$")
            contentPath := this.storage.historyDir "\" id ".txt"
            checked++

            if !FileExist(contentPath) {
                incomplete++
                this.log.Call("WARN", "Missing content for " id)
            }
        }

        Loop Files, this.storage.historyDir "\*.txt", "F" {
            id := RegExReplace(A_LoopFileName, "\.txt$")
            metadataPath := this.storage.historyDir "\" id ".ini"

            if !FileExist(metadataPath) {
                incomplete++
                this.log.Call("WARN", "Missing metadata for " id)
            }
        }

        this.log.Call("INFO", "Recovery finished. Checked " checked " entries, found " incomplete " incomplete entries and " temporary " temporary files.")
        return Map(
            "recovered", 0,
            "removed", 0,
            "incomplete", incomplete,
            "temporary", temporary
        )
    }
}