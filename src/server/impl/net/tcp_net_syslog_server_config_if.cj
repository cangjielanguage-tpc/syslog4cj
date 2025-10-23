package syslog4cj.server.impl.net

import syslog4cj.server.common.SyslogServerConfigIF

public const MAX_ACTIVE_SOCKETS_BEHAVIOR_REJECT: Byte = 1
public const MAX_ACTIVE_SOCKETS_BEHAVIOR_BLOCK: Byte = 0

/**
 * TCP 网络 Syslog 服务器配置接口
 */
public interface TCPNetSyslogServerConfigIF <: SyslogServerConfigIF {
    /**
     * 获取连接超时时间（毫秒）
     * 
     * @return 超时时间（默认：0，表示无限等待）
     */
    func getTimeout(): Int64

    /**
     * 设置连接超时时间（毫秒）
     * 
     * @param timeout 新的超时时间
     */
    func setTimeout(timeout: Int64): Unit

    /**
     * 获取连接队列大小
     * 
     * @return 等待连接队列的最大长度
     */
    func getBacklog(): Int64

    /**
     * 设置连接队列大小
     * 
     * @param backlog 新的队列长度
     */
    func setBacklog(backlog: Int64): Unit

    /**
     * 获取最大活动连接数
     * 
     * @return 允许的最大并发连接数
     */
    func getMaxActiveSockets(): Int64

    /**
     * 设置最大活动连接数
     * 
     * @param maxActiveSockets 新的最大连接数
     */
    func setMaxActiveSockets(maxActiveSockets: Int64): Unit

    /**
     * 获取连接数超限处理策略
     * 
     * @return 处理策略代码
     */
    func getMaxActiveSocketsBehavior(): Byte

    /**
     * 设置连接数超限处理策略
     * 
     * @param maxActiveSocketsBehavior 新的处理策略
     */
    func setMaxActiveSocketsBehavior(maxActiveSocketsBehavior: Byte): Unit
}