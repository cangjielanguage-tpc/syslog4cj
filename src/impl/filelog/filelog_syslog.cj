package syslog4cj.impl.filelog

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.sync.ReentrantMutex

/**
 * 写入文件的 Syslog 实现
 */
public class FileLogSyslog <: AbstractSyslog {
    private let lock = ReentrantMutex()

    protected var writer: ?FileSyslogWriter = None

    protected var fileLogSyslogConfig: ?FileLogSyslogConfig = None

    /**
     * 初始化
     */
    public override func initialize(): Unit {
        try {
            this.fileLogSyslogConfig = (this.syslogConfig.getOrThrow() as FileLogSyslogConfig).getOrThrow()
        } catch (e: Exception) {
            throw SyslogRuntimeException("config must be FileLogSyslogConfig")
        }
    }

    /**
     * 获取日志Writer
     * @return 日志Writer
     */
    public func getWriter(): ?AbstractSyslogWriter {
        return getWriter(true)
    }

    /**
     * 获取日志Writer
     * @param create 是否创建
     * @return 日志Writer
     */
    public func getWriter(create: Bool): ?AbstractSyslogWriter {
        synchronized(lock) {
            if (this.writer.isSome() || !create) {
                return this.writer ?? None
            }

            this.writer = (createWriter().getOrThrow() as FileSyslogWriter)
            return this.writer ?? None
        }
    }

    /**
     * 写入日志
     * @param level 日志级别
     * @param message 日志消息
     */
    protected override func write(level: Int64, message: Array<Byte>): Unit {
        let syslogWriter = getWriter().getOrThrow()

        try {
            syslogWriter.write(message)
        } catch (e: Exception) {
            throw SyslogRuntimeException(e.toString())
        } finally {
            returnWriter(syslogWriter)
        }
    }

    /**
     * 刷新
     */
    public override func flush(): Unit {
        let syslogWriter = getWriter(false)
        syslogWriter?.flush()
    }

    /**
     * 关闭
     */
    public func shutdown(): Unit {
        let syslogWriter = getWriter(false)
        syslogWriter?.shutdown()
    }

    /**
     * 归还日志Writer
     * @param syslogWriter 日志Writer
     */
    public func returnWriter(syslogWriter: AbstractSyslogWriter): Unit {
        // 单写入器实现，无需回收
    }
}