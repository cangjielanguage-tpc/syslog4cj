package filelog

import syslog4cj.Syslog
import syslog4cj.impl.filelog.FileLogSyslogConfig
import std.fs.*

func removeIfExists(path: String): Unit {
    let filePath = Path(path)
    if (exists(filePath)) {
        remove(filePath)
    }
}

main(): Int64 {
    let logPath = "./filelog-output.log"
    removeIfExists(logPath)

    let config = FileLogSyslogConfig(logPath)
    config.setIdent("filelog")
    config.setLocalName("filelog-local")

    let syslog = Syslog.createInstance("filelog", config).getOrThrow()
    syslog.info("first line")
    syslog.warn("second line")
    syslog.error("third line")
    syslog.shutdown()

    let content = String.fromUtf8(File.readFrom(logPath))
    println(content)

    println("keep log file at: ${logPath}")
    return 0
}