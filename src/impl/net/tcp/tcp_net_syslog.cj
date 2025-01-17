package syslog4cj.impl.net.tcp

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogConfigIF
import syslog4cj.impl.net.AbstractNetSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.sync.ReentrantMutex

/**
 * TCPNetSyslog类
 */
public class TCPNetSyslog <: AbstractNetSyslog {
    private let lock = ReentrantMutex()

    protected var writer: ?TCPNetSyslogWriter = None

    protected var tcpNetSyslogConfig: ?TCPNetSyslogConfigIF = None

    /**
     * 初始化
     */
    public override func initialize() {
        super.initialize()

        try {
            this.tcpNetSyslogConfig = (this.syslogConfig.getOrThrow() as TCPNetSyslogConfigIF)
        } catch (e: Exception) {
            throw SyslogRuntimeException("config must implement interface TCPNetSyslogConfigIF")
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

            this.writer = (createWriter().getOrThrow() as TCPNetSyslogWriter)

            if (this.tcpNetSyslogConfig.getOrThrow().isThreaded()) {
                createWriterThread(this.writer.getOrThrow())
            }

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
            if (syslogWriter.hasThread()) {
                syslogWriter.queue(level, message)
            } else {
                synchronized(syslogWriter.lock) {
                    syslogWriter.write(message)
                }
            }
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
    public func returnWriter(syslogWriter: AbstractSyslogWriter) {
        //
    }
}
