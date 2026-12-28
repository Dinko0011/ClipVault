class RecoveryManager {
    __New(storage, log) {
        this.storage := storage
        this.log := log
    }

    Recover() {
        recovered := 0
        removed := 0

        Loop Files, this.storage.historyDir "\*.tmp", "F" {
            try {
                FileDelete(A_LoopFileFullPath)
                removed++
            } catch Error as err {
                this.log.Call("WARN", "Could not remove temporary file: " err.Message)
            }
        }

        Loop Files, this.storage.historyDir "\*.ini", "F" {
            id := RegExReplace(A_LoopFileName, "\.ini$")
            contentPath := this.storage.historyDir "\" id ".txt"

            if !FileExist(contentPath) {
                this.log.Call("WARN", "Missing content for " id)
                try FileDelete(A_LoopFileFullPath)
                removed++
            }
        }

        Loop Files, this.storage.historyDir "\*.txt", "F" {
            id := RegExReplace(A_LoopFileName, "\.txt$")
            metadataPath := this.storage.historyDir "\" id ".ini"

            if !FileExist(metadataPath) {
                this.log.Call("WARN", "Orphaned content file: " id)
                try FileDelete(A_LoopFileFullPath)
                removed++
            }
        }

        this.log.Call("INFO", "Recovery finished. Removed " removed " invalid files.")
        return Map("recovered", recovered, "removed", removed)
    }
}