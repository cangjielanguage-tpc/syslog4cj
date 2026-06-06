package syslog4cj.impl.filelog

import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.impl.AbstractSyslogWriter
import syslog4cj.common.SyslogIF

/**
 * 文件日志配置
 */
public class FileLogSyslogConfig <: AbstractSyslogConfig {
    protected var filePath = "./filelog.log"

    public init() {
        //
    }

    public init(filePath: String) {
        this.filePath = filePath
    }

    public override func createNewInstance(): SyslogIF {
        return FileLogSyslog()
    }

    public override func createSyslogWriter(): ?AbstractSyslogWriter {
        return FileSyslogWriter() as AbstractSyslogWriter
    }

    public override func getHost(): String {
        return this.filePath
    }

    public override func setHost(host: String): Unit {
        this.filePath = host
    }

    public override func getPort(): UInt16 {
        return 0u16
    }

    public override func setPort(port: UInt16): Unit {
        // 文件日志不使用端口
    }

    public override func getMaxQueueSize(): Int64 {
        return -1
    }

    public override func setMaxQueueSize(maxQueueSize: Int64): Unit {
        // 文件日志默认不限制队列大小
    }
}