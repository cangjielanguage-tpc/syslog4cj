package syslog4cj.server.impl.event

import syslog4cj.server.common.SyslogServerSessionEventHandlerIF
import syslog4cj.server.common.SyslogServerEventHandlerIF
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.common.Session
import syslog4cj.common.SyslogUtility
import std.io.OutputStream
import std.net.SocketAddress
import std.time.DateTime
import std.console.Console

/**
 * 输出流 Syslog 服务器事件处理器\n
 * 
 * 将接收到的 Syslog 事件格式化为文本后写入指定的输出流，
 * 提供基本的日志输出功能。
 */
public open class OutputStreamSyslogServerEventHandler <: SyslogServerSessionEventHandlerIF {
    /**
     * 目标输出流
     */
    protected let output: OutputStream

    /**
     * 创建输出流事件处理器
     * 
     * @param output 目标输出流
     */
    public init(output: OutputStream) {
        this.output = output
    }

    /**
     * 会话建立时触发（空实现）
     */
    public open override func sessionOpened(session: Session, syslogServer: SyslogServerIF,
        socketAddress: ?SocketAddress): Unit {
        // 默认无操作
    }

    /**
     * 处理接收到的 Syslog 事件,格式化事件为："{FACILITY} 时间戳 级别 消息"
     * 
     * @param event Syslog 事件对象
     */
    public open override func event(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress,
        event: SyslogServerEventIF): Unit {
        let date = (event.getDate() ?? DateTime.now()).toString()
        let facility = SyslogUtility.getFacilityString(event.getFacility())
        let level = SyslogUtility.getLevelString(event.getLevel())
        this.output.write("{${facility}} ${date} ${level} ${event.getMessage()}\n".toArray())
    }

    /**
     * 处理异常事件（空实现）
     */
    public open override func exception(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress,
        exception: Exception): Unit {
        // 默认无操作
    }

    /**
     * 会话关闭时触发（空实现）
     */
    public open override func sessionClosed(session: Session, syslogServer: SyslogServerIF,
        socketAddress: ?SocketAddress, timeout: Bool): Unit {
        // 默认无操作
    }

    /**
     * 初始化处理器（空实现）
     */
    public open override func initialize(syslogServer: SyslogServerIF): Unit {
        // 默认无操作
    }

    /**
     * 销毁处理器（空实现）
     */
    public open override func destroy(syslogServer: SyslogServerIF): Unit {
        // 默认无操作
    }
}

/**
 * 标准输出 Syslog 服务器事件处理器\n
 * 将 Syslog 事件输出到系统标准输出流（stdout），
 * 适用于控制台调试和简单日志记录。
 */
public open class StdOutSyslogServerEventHandler <: OutputStreamSyslogServerEventHandler {
    /**
     * 创建标准输出处理器
     * 
     * @note 使用系统标准输出流初始化
     */
    public init() {
        super(Console.stdOut)
    }
}
