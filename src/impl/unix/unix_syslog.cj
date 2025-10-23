package syslog4cj.impl.unix

import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogWriter
import syslog4cj.common.SyslogMessageProcessorIF
import syslog4cj.common.SyslogRuntimeException
import std.sync.ReentrantMutex

@When[os != "Windows"]
foreign {
    func openlog(ident: CString, option: Int32, facility: Int32): Unit

    func syslog(priority: Int32, format: CString, message: CString): Unit

    func closelog(): Unit
}

/**
 * Unix 系统日志（syslog）原生实现类
 */
@When[os != "Windows"]
public class UnixSyslog <: AbstractSyslog {
     /**
     * 全局互斥锁（保护共享状态）
     */
    protected static let LOCK = ReentrantMutex()
    
    /**
     * 标记是否已调用 openlog
     */
    protected static var openlogCalled = false
    
    /**
     * 当前配置的设施类型
     */
    protected static var currentFacility = -1

    /**
     * Unix 系统日志配置
     */
    protected var unixSyslogConfig: ?UnixSyslogConfig = None

    /**
     * 初始化 Unix 系统日志实例
     * 
     * @throws SyslogRuntimeException 配置类型不匹配时抛出
     */
    public func initialize() {
        this.unixSyslogConfig = (this.syslogConfig.getOrThrow() as UnixSyslogConfig).getOrThrow {
            SyslogRuntimeException("config must be of type UnixSyslogConfig")
        }
    }

    /**
     * 写方法（不实现）
     */
    protected override func write(level: Int64, message: Array<Byte>) {
        // NO-OP
    }

    /**
     * 核心日志写入方法（线程安全）
     * 
     * @param level 日志级别
     * @param message 日志消息字符串
     * @param config Unix 系统日志配置
     */
    protected static func _write(level: Int64, message: String, config: UnixSyslogConfig) {
        synchronized(LOCK) {
            if (currentFacility != config.getFacility()) {
                if (openlogCalled) {
                    unsafe { closelog() }
                    openlogCalled = false
                }

                currentFacility = config.getFacility()
            }

            if (!openlogCalled) {
                let ident = config.getIdent()
                var identBuffer = CString(CPointer<Byte>())
                unsafe {
                    if (!ident.isAsciiBlank()) {
                        identBuffer = LibC.mallocCString(ident)
                    }
                    openlog(identBuffer, Int32(config.getOption()), Int32(currentFacility))
                    LibC.free(identBuffer)
                }
                openlogCalled = true
            }

            unsafe {
                let priority = currentFacility | level
                let fmt = LibC.mallocCString("%s")
                let cMessage = LibC.mallocCString(message)
                syslog(Int32(priority), fmt, cMessage)
                LibC.free(fmt)
                LibC.free(cMessage)
            }
        }
    }

    /**
     * 记录日志消息
     * 
     * @param messageProcessor 消息处理器（未使用）
     * @param level 日志级别
     * @param message 日志消息字符串
     */
    public override func log(messageProcessor: SyslogMessageProcessorIF, level: Int64, message: String) {
        _write(level, message, this.unixSyslogConfig.getOrThrow())
    }

    /**
     * 刷新日志缓冲区（关闭系统日志连接）
     */
    public override func flush() {
        synchronized(LOCK) {
            unsafe {
                closelog()
            }
            openlogCalled = false
        }
    }

    /**
     * 关闭系统日志连接
     */
    public override func shutdown() {
        flush()
    }

    /**
     * 获取日志写入器（不支持）
     * 
     * @return None（原生 API 不使用写入器模式）
     */
    public override func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    /**
     * 归还日志写入器（空实现）
     */
    public override func returnWriter(syslogWriter: AbstractSyslogWriter) {
        //
    }
}
