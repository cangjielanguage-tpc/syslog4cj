package syslog4cj.impl.filelog

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.fs.*

/**
 * 以文件追加方式输出日志的 SyslogWriter
 */
public class FileSyslogWriter <: AbstractSyslogWriter {
    protected var file: ?File = None

    protected var filePath = ""

    /**
     * 构造函数
     */
    public init() {
        //
    }

    /**
     * 初始化
     * @param abstractSyslog Syslog实例
     */
    public override func initialize(abstractSyslog: AbstractSyslog) {
        super.initialize(abstractSyslog)

        try {
            this.filePath = this.syslogConfig.getOrThrow().getHost()
        } catch (e: Exception) {
            throw SyslogRuntimeException(e.toString())
        }

        openFile()
    }

    /**
     * 打开文件
     */
    protected func openFile(): Unit {
        try {
            this.file = File(this.filePath, Append)
        } catch (e: Exception) {
            throw SyslogRuntimeException(e.toString())
        }
    }

    /**
     * 关闭文件
     */
    protected func closeFile(): Unit {
        if (this.file.isNone()) {
            return
        }

        if (!this.file.getOrThrow().isClosed()) {
            try {
                this.file.getOrThrow().close()
            } catch (e: Exception) {
                throw SyslogRuntimeException(e.toString())
            }
        }

        this.file = None
    }

    /**
     * 写入日志消息
     * @param message 日志消息
     */
    public override func write(message: Array<Byte>) {
        synchronized(lock) {
            if (this.file.isNone() || this.file.getOrThrow().isClosed()) {
                openFile()
            }

            try {
                this.file.getOrThrow().write(message)
                this.syslog.getOrThrow().setBackLogStatus(false)
            } catch (e: Exception) {
                throw SyslogRuntimeException(e.toString())
            }
        }
    }

    /**
     * 刷新日志消息
     */
    public func flush(): Unit {
        synchronized(lock) {
            if (this.file.isNone() || this.file.getOrThrow().isClosed()) {
                return
            }

            try {
                this.file.getOrThrow().flush()
            } catch (e: Exception) {
                throw SyslogRuntimeException(e.toString())
            }
        }
    }

    /**
     * 关闭写入器
     */
    public func shutdown(): Unit {
        synchronized(lock) {
            this.isShutdown = true

            if (this.syslogConfig.getOrThrow().isThreaded()) {
                return
            }

            closeFile()
        }
    }

    /**
     * 运行完成后的处理
     */
    protected func runCompleted(): Unit {
        closeFile()
    }
}