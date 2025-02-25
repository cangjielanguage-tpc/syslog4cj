package syslog4cj.server.common

/**
 * SyslogServerIF 提供了所有 Syslog 服务器实现的公共接口。
 */
public interface SyslogServerIF {
    /**
     * 初始化 Syslog 服务器，设置协议和配置。
     *
     * @param protocol 要使用的协议（如 UDP 或 TCP）。
     * @param config 配置接口，包含服务器的配置信息。
     */
    func initialize(protocol: String, config: SyslogServerConfigIF): Unit

    /**
     * 获取当前 Syslog 服务器使用的协议。
     * @return 返回服务器的协议名称（例如，UDP、TCP）
     */
    func getProtocol(): String

    /**
     * 获取当前 Syslog 服务器的配置对象。
     * @return 返回 SyslogServerConfigIF 类型的配置对象
     */
    func getConfig(): ?SyslogServerConfigIF

    /**
     * 启动 Syslog 服务器的运行任务。
     */
    func run(): Unit

    /**
     * 获取与该服务器实例相关联的线程。
     * @return 返回当前服务器实例的线程对象。
     */
    func getThread(): ?Future<Unit>

    /**
     * 设置与该服务器实例相关联的线程。
     * @param thread 要设置的线程对象。
     */
    func setThread(thread: Future<Unit>): Unit

    /**
     * 停止并关闭 Syslog 服务器。
     * 该方法将关闭服务器并清理所有资源。
     */
    func shutdown(): Unit
}
