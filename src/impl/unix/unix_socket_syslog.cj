package syslog4cj.impl.unix

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.net.RawSocket
import std.net.RawAddress
import std.net.SocketDomain
import std.net.UnixSocketAddress
import std.net.SocketType
import std.net.ProtocolType
import std.sync.ReentrantMutex

@When[os != "Windows"]
/**
 * Unix 域套接字 Syslog 实现类
 */
public class UnixSocketSyslog <: AbstractSyslog {
    /**
     * 线程安全互斥锁
     */
    protected let LOCK = ReentrantMutex()
    
    /**
     * Unix 套接字配置
     */
    protected var unixSocketSyslogConfig: ?UnixSocketSyslogConfig = None
    
    /**
     * 原始套接字连接
     */
    protected var socket: ?RawSocket = None

    /**
     * 初始化 Unix 套接字 Syslog 实例
     * 
     * @throws SyslogRuntimeException 配置类型不匹配时抛出
     */
    public func initialize() {
        // 验证配置类型必须为 UnixSocketSyslogConfig
        this.unixSocketSyslogConfig = (this.syslogConfig.getOrThrow() as UnixSocketSyslogConfig).getOrThrow {
            throw SyslogRuntimeException("config must be of type UnixSocketSyslogConfig")
        }
    }

    /**
     * 建立 Unix 域套接字连接
     * 
     * @note 线程安全方法
     */
    protected func connect() {
        let config = unixSocketSyslogConfig.getOrThrow()
        synchronized(LOCK) {
            // 创建原始套接字
            let rs = RawSocket(config.getDomain(), config.getType(), config.getProtocol())
            
            // 连接指定路径的 Unix 套接字
            rs.connect(RawAddress(UnixSocketAddress(config.getPath()).getAddressBytes()))
            
            this.socket = rs
        }
    }

    /**
     * 写入日志消息到套接字
     * 
     * @param level 日志级别
     * @param message 日志消息字节数组
     * 
     * @note 自动建立连接（如果未连接）
     */
    protected override func write(level: Int64, message: Array<Byte>) {
        // 未连接时自动连接
        if (this.socket.isNone()) {
            connect()
        }
        
        // 发送消息
        if (let Some(rs) <- this.socket) {
            rs.send(message, 0)
        }
    }

    /**
     * 刷新日志缓冲区（实际执行关闭连接）
     * 
     * @note 等同于 shutdown()
     */
    public override func flush(): Unit {
        shutdown()
    }

    /**
     * 关闭套接字连接
     */
    public override func shutdown(): Unit {
        this.socket?.close()
        this.socket = None
    }

    /**
     * 获取日志写入器（不支持）
     * 
     * @return None（Unix 套接字不使用写入器模式）
     */
    public override func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    /**
     * 归还日志写入器（空实现）
     * 
     * @note Unix 套接字不使用写入器模式
     */
    public override func returnWriter(_: AbstractSyslogWriter) {
        //
    }
}
