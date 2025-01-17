package syslog4cj.impl

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.LEVEL_INFO
import std.collection.LinkedList
import std.sync.ReentrantMutex

/**
 * 抽象的SyslogWriter
 */
public abstract class AbstractSyslogWriter {
    protected let lock = ReentrantMutex()

    protected var syslog: ?AbstractSyslog = None

    protected var queuedMessages: ?LinkedList<Array<Byte>> = None
    private let queuedMessagesLock = ReentrantMutex()

    protected var thread: ?Future<Unit> = None

    protected var syslogConfig: ?AbstractSyslogConfigIF = None

    protected var isShutdown = false

    /**
     * 初始化Syslog写入器
     * @param abstractSyslog 抽象的Syslog实例
     */
    public open func initialize(abstractSyslog: AbstractSyslog) {
        this.syslog = abstractSyslog

        this.syslogConfig = (this.syslog.getOrThrow().getConfig() as AbstractSyslogConfigIF).getOrThrow()

        try {
            this.syslogConfig = (this.syslog.getOrThrow().getConfig() as AbstractSyslogConfigIF).getOrThrow()
        } catch (e: Exception) {
            throw SyslogRuntimeException("config must implement interface AbstractSyslogConfigIF")
        }

        if (this.syslogConfig.getOrThrow().isThreaded()) {
            this.queuedMessages = LinkedList<Array<Byte>>()
        }
    }

    /**
     * 将消息加入队列
     * @param level 日志级别
     * @param message 日志消息
     */
    public func queue(level: Int64, message: Array<Byte>) {
        synchronized(this.queuedMessagesLock) {
            let maxQueueSize = this.syslogConfig.getOrThrow().getMaxQueueSize()
            if (maxQueueSize == -1 || this.queuedMessages.getOrThrow().size < maxQueueSize) {
                this.queuedMessages.getOrThrow().append(message)
            } else {
                this.syslog.getOrThrow().backLog(level, String.fromUtf8(message),
                    "MaxQueueSize (${maxQueueSize}) reached")
            }
        }
    }

    /**
     * 设置线程
     * @param thread 线程
     */
    public func setThread(thread: Future<Unit>) {
        this.thread = thread
    }

    /**
     * 检查是否有线程
     * @return 是否有线程
     */
    public func hasThread() {
        return this.thread.isSome()
    }

    /**
     * 写入日志消息
     * @param message 日志消息
     */
    public func write(message: Array<Byte>): Unit

    /**
     * 刷新日志消息
     */
    public func flush(): Unit

    /**
     * 关闭写入器
     */
    public func shutdown(): Unit

    /**
     * 运行完成后的处理
     */
    protected func runCompleted(): Unit

    /**
     * 运行写入
     */
    public func run(): Unit {
        while (!this.isShutdown || !this.queuedMessages.getOrThrow().isEmpty()) {
            var queuedMessagesCopy: ?LinkedList<Array<Byte>> = None

            synchronized(this.queuedMessagesLock) {
                queuedMessagesCopy = LinkedList<Array<Byte>>(this.queuedMessages.getOrThrow())
                this.queuedMessages.getOrThrow().clear()
            }

            if (queuedMessagesCopy.isSome()) {
                while (let Some(message) <- queuedMessagesCopy.getOrThrow().popFirst()) {
                    try {
                        write(message)

                        this.syslog.getOrThrow().setBackLogStatus(false)
                    } catch (sre: SyslogRuntimeException) {
                        this.syslog.getOrThrow().backLog(LEVEL_INFO, String.fromUtf8(message), sre)
                    }
                }
            }

            sleep(this.syslogConfig.getOrThrow().getThreadLoopInterval())
        }

        runCompleted()
    }
}
