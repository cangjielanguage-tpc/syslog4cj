package syslog4cj.server.impl

import syslog4cj.constants.*
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerConfigIF
import syslog4cj.server.common.SyslogServerEventHandlerIF
import std.reflect.ClassTypeInfo
import std.reflect.TypeInfo
import std.collection.ArrayList
import std.time.DateTimeFormat

/**
 * 抽象 Syslog 服务器配置基类
 */
public abstract class AbstractSyslogServerConfig <: SyslogServerConfigIF {

    // public func getSyslogServerClass(): ClassTypeInfo
    /**
     * 创建 Syslog 服务器实例（抽象方法）
     */
    public func createSyslogServer(): SyslogServerIF

    /**
     * 服务器关闭等待时间
    */
    protected var shutdownWait = SERVER_SHUTDOWN_WAIT_DEFAULT
    
    /**
     * 事件处理器列表
     */
    protected var eventHandlers: ArrayList<SyslogServerEventHandlerIF> = ArrayList<SyslogServerEventHandlerIF>()
    
    /**
     * 是否使用结构化数据格式
     */
    protected var useStructuredData: Bool = USE_STRUCTURED_DATA_DEFAULT
    
    /**
     * 日期时间格式化器（可选）
     */
    protected var dateTimeFormatter: ?DateTimeFormat = None

    /**
     * 获取服务器关闭等待时间
     * 
     * @return 关闭等待时间（毫秒）
     */
    public func getShutdownWait(): Int64 {
        return this.shutdownWait
    }

    /**
     * 设置服务器关闭等待时间
     * 
     * @param shutdownWait 新的关闭等待时间（毫秒）
     */
    public func setShutdownWait(shutdownWait: Int64) {
        this.shutdownWait = shutdownWait
    }

    /**
     * 获取事件处理器列表
     * 
     * @return 事件处理器列表
     */
    public func getEventHandlers(): ArrayList<SyslogServerEventHandlerIF> {
        return this.eventHandlers
    }

    /**
     * 添加事件处理器
     * 
     * @param eventHandler 新的事件处理器
     */
    public func addEventHandler(eventHandler: SyslogServerEventHandlerIF) {
        this.eventHandlers.append(eventHandler)
    }

    /**
     * 在指定位置插入事件处理器
     * 
     * @param pos 插入位置索引
     * @param eventHandler 新的事件处理器
     */
    public func insertEventHandler(pos: Int64, eventHandler: SyslogServerEventHandlerIF) {
        this.eventHandlers.insert(pos, eventHandler)
    }

    /**
     * 移除指定事件处理器
     * 
     * @param eventHandler 要移除的事件处理器
     */
    public func removeEventHandler(eventHandler: SyslogServerEventHandlerIF) {
        for (i in 0..eventHandlers.size) {
            if (TypeInfo.of(eventHandlers[i]) == TypeInfo.of(eventHandler)) {
                this.eventHandlers.remove(i)
                break
            }
        }
    }

    /**
     * 移除所有事件处理器
     */
    public func removeAllEventHandlers() {
        this.eventHandlers.clear()
    }

    /**
     * 检查是否使用结构化数据格式
     * 
     * @return true=使用 RFC 5424 结构化数据
     */
    public func isUseStructuredData(): Bool {
        return useStructuredData
    }

    /**
     * 设置是否使用结构化数据格式
     * 
     * @param useStructuredData 是否使用结构化数据
     */
    public func setUseStructuredData(useStructuredData: Bool) {
        this.useStructuredData = useStructuredData
    }

    /**
     * 获取日期时间格式化器
     * 
     * @return 日期时间格式化器（可能为空）
     */
    public func getDateTimeFormatter(): ?DateTimeFormat {
        return dateTimeFormatter
    }

    /**
     * 设置日期时间格式化器
     * 
     * @param dateTimeFormatter 新的日期时间格式化器
     */
    public func setDateTimeFormatter(dateTimeFormatter: DateTimeFormat) {
        this.dateTimeFormatter = dateTimeFormatter
    }

}
