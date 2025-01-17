package syslog4cj.impl

import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import std.collection.ArrayList

/**
 * AbstractSyslogConfigIF配置接口
 */
public interface AbstractSyslogConfigIF <: SyslogConfigIF {

    // public Class getSyslogWriterClass()

    /**
     * 创建 Syslog Writer
     * @return Syslog Writer 实例
     */
    func createSyslogWriter(): ?AbstractSyslogWriter

    /**
     * 获取 BackLog 处理器列表
     * @return BackLog 处理器列表
     */
    func getBackLogHandlers(): ArrayList<SyslogBackLogHandlerIF>

    /**
     * 获取消息修改器列表
     * @return 消息修改器列表
     */
    func getMessageModifiers(): ArrayList<SyslogMessageModifierIF>

    /**
     * 获取分割消息的开始文本
     * @return 分割消息的开始文本
     */
    func getSplitMessageBeginText(): Array<Byte>

    /**
     * 设置分割消息的开始文本
     * @param beginText 分割消息的开始文本
     */
    func setSplitMessageBeginText(beginText: Array<Byte>): Unit

    /**
     * 获取分割消息的结束文本
     * @return 分割消息的结束文本
     */
    func getSplitMessageEndText(): Array<Byte>

    /**
     * 设置分割消息的结束文本
     * @param endText 分割消息的结束文本
     */
    func setSplitMessageEndText(endText: Array<Byte>): Unit

    /**
     * 是否使用线程
     * @return 是否使用线程
     */
    func isThreaded(): Bool

    /**
     * 设置是否使用线程
     * @param threaded 是否使用线程
     */
    func setThreaded(threaded: Bool): Unit

    /**
     * 获取线程循环间隔
     * @return 线程循环间隔
     */
    func getThreadLoopInterval(): Duration

    /**
     * 设置线程循环间隔
     * @param threadLoopInterval 线程循环间隔
     */
    func setThreadLoopInterval(threadLoopInterval: Int64): Unit

    /**
     * 获取最大关闭等待时间
     * @return 最大关闭等待时间
     */
    func getMaxShutdownWait(): Int64

    /**
     * 设置最大关闭等待时间
     * @param maxShutdownWait 最大关闭等待时间
     */
    func setMaxShutdownWait(maxShutdownWait: Int64): Unit

    /**
     * 获取写入重试次数
     * @return 写入重试次数
     */
    func getWriteRetries(): Int64

    /**
     * 设置写入重试次数
     * @param writeRetries 写入重试次数
     */
    func setWriteRetries(writeRetries: Int64): Unit

    /**
     * 获取最大队列大小
     * @return 最大队列大小
     */
    func getMaxQueueSize(): Int64

    /**
     * 设置最大队列大小
     * @param maxQueueSize 最大队列大小
     */
    func setMaxQueueSize(maxQueueSize: Int64): Unit
}
