package syslog4cj.server.common

import std.time.DateTime
import std.time.DateTimeFormat
import std.net.SocketAddress
import std.collection.HashMap

/**
 * Syslog 服务器事件接口
 * <p>
 * 定义处理 Syslog 服务器事件所需的基本方法，
 * 提供对事件原始数据、设施代码、时间戳等信息的访问。
 */
public interface SyslogServerEventIF {
    /**
     * 获取事件的原始字节数据
     * 
     * @return 原始字节数组（每次调用可能产生新数组）
     * 
     * @note 建议调用一次后存储结果，避免重复复制
     */
    func getRaw(): Array<Byte>

    /**
     * 获取事件的设施代码
     * 
     * @return Syslog 设施代码
     */
    func getFacility(): Int64

    /**
     * 设置事件的设施代码
     * 
     * @param facility 新的设施代码
     */
    func setFacility(facility: Int64): Unit

    /**
     * 获取事件的发生时间
     * 
     * @return 事件时间戳（可能为空）
     */
    func getDate(): ?DateTime

    /**
     * 设置事件的发生时间
     * 
     * @param date 新的时间戳
     */
    func setDate(date: DateTime): Unit

    /**
     * 获取事件的日志级别
     * 
     * @return Syslog 级别代码
     */
    func getLevel(): Int64

    /**
     * 设置事件的日志级别
     * 
     * @param level 新的级别代码
     */
    func setLevel(level: Int64): Unit

    /**
     * 获取事件来源主机
     * 
     * @return 来源主机名或IP地址
     */
    func getHost(): String

    /**
     * 设置事件来源主机
     * 
     * @param host 新的来源主机
     */
    func setHost(host: String): Unit

    /**
     * 检查主机名是否已从消息中剥离
     * 
     * @return true=主机名已从消息内容中移除
     */
    func isHostStrippedFromMessage(): Bool

    /**
     * 获取事件消息内容
     * 
     * @return 解析后的消息字符串
     */
    func getMessage(): String

    /**
     * 设置事件消息内容
     * 
     * @param message 新的消息内容
     */
    func setMessage(message: String): Unit
}

/**
 * 会话型 Syslog 服务器事件处理器接口
 */
public interface SyslogServerSessionEventHandlerIF <: SyslogServerEventHandlerIF {
    /**
     * 会话建立时触发
     * 
     * @param session 会话对象
     * @param syslogServer Syslog 服务器实例
     * @param socketAddress 客户端套接字地址
     */
    func sessionOpened(session: Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress): Unit

    /**
     * 处理接收到的 Syslog 事件
     * 
     * @param session 关联会话（可能为空）
     * @param syslogServer Syslog 服务器实例
     * @param socketAddress 客户端套接字地址
     * @param event Syslog 事件对象
     */
    func event(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, event: SyslogServerEventIF): Unit

    /**
     * 处理异常事件
     * 
     * @param session 关联会话（可能为空）
     * @param syslogServer Syslog 服务器实例
     * @param socketAddress 客户端套接字地址
     * @param exception 异常对象
     */
    func exception(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, exception: Exception): Unit

    /**
     * 会话关闭时触发
     * 
     * @param session 会话对象
     * @param syslogServer Syslog 服务器实例
     * @param socketAddress 客户端套接字地址
     * @param timeout 是否因超时关闭
     */
    func sessionClosed(session: Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, timeout: Bool): Unit
}

/**
 * 无会话型 Syslog 服务器事件处理器接口
 */
public interface SyslogServerSessionlessEventHandlerIF <: SyslogServerEventHandlerIF {
    /**
     * 处理接收到的 Syslog 事件
     * 
     * @param syslogServer Syslog 服务器实例
     * @param socketAddress 客户端套接字地址
     * @param event Syslog 事件对象
     */
    func event(syslogServer: SyslogServerIF, socketAddress: SocketAddress, event: SyslogServerEventIF): Unit

    /**
     * 处理异常事件
     * 
     * @param syslogServer Syslog 服务器实例
     * @param socketAddress 客户端套接字地址
     * @param exception 异常对象
     */
    func exception(syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, exception: Exception): Unit
}

/**
 * Syslog 服务器事件处理器基础接口
 */
public interface SyslogServerEventHandlerIF {
    /**
     * 初始化事件处理器
     * 
     * @param syslogServer 关联的 Syslog 服务器实例
     */
    func initialize(syslogServer: SyslogServerIF): Unit

    /**
     * 销毁事件处理器
     * 
     * @param syslogServer 关联的 Syslog 服务器实例
     */
    func destroy(syslogServer: SyslogServerIF): Unit
}

/**
 * 客户端会话对象
 */
public class Session {
    /**
     * 会话属性存储
     */
    private let attributes = HashMap<String, Object>()

    /**
     * 设置会话属性
     * 
     * @param name 属性名
     * @param value 属性值
     */
    public func setAttribute(name: String, value: Object): Unit {
        attributes.put(name, value)
    }

    /**
     * 获取会话属性
     * 
     * @param name 属性名
     * @return 属性值（可能为None）
     */
    public func getAttribute(name: String): ?Object {
        return attributes.get(name)
    }

    /**
     * 移除会话属性
     * 
     * @param name 属性名
     * @return 被移除的属性值（可能为空）
     */
    public func removeAttribute(name: String): ?Object {
        return attributes.remove(name)
    }
}