package syslog4cj.impl.message.pci

import syslog4cj.impl.message.AbstractSyslogMessage
import std.collection.Map
import std.time.DateTime

/**
 * PCI DSS 合规日志消息实现类
 * <p>
 * 提供符合 PCI DSS 要求 10.3 的安全日志消息格式，
 * 包含所有必需字段的完整实现。
 */
public class PCISyslogMessage <: AbstractSyslogMessage & PCISyslogMessageIF {
    /**
     * 用户标识字段名常量（PCI 10.3.1）
     */
    public static let USER_ID = "userId"
    
    /**
     * 事件类型字段名常量（PCI 10.3.2）
     */
    public static let EVENT_TYPE = "eventType"
    
    /**
     * 日期字段名常量（PCI 10.3.3）
     */
    public static let DATE = "date"
    
    /**
     * 时间字段名常量（PCI 10.3.3）
     */
    public static let TIME = "time"
    
    /**
     * 状态字段名常量（PCI 10.3.4）
     */
    public static let STATUS = "status"
    
    /**
     * 来源字段名常量（PCI 10.3.5）
     */
    public static let ORIGINATION = "origination"
    
    /**
     * 资源字段名常量（PCI 10.3.6）
     */
    public static let AFFECTED_RESOURCE = "affectedResource"

    /**
     * 用户标识字段（PCI 10.3.1）
     */
    protected var userId = UNDEFINED
    
    /**
     * 事件类型字段（PCI 10.3.2）
     */
    protected var eventType = UNDEFINED
    
    /**
     * 日期字段（PCI 10.3.3）
     */
    protected var date = ""
    
    /**
     * 时间字段（PCI 10.3.3）
     */
    protected var time = ""
    
    /**
     * 状态字段（PCI 10.3.4）
     */
    protected var status = UNDEFINED
    
    /**
     * 来源字段（PCI 10.3.5）
     */
    protected var origination = ""
    
    /**
     * 资源字段（PCI 10.3.6）
     */
    protected var affectedResource = UNDEFINED

    /**
     * 创建空日志消息
     */
    public init() {
        //
    }

    /**
     * 从接口实现创建日志消息
     * 
     * @param message PCI日志消息接口实例
     */
    public init(message: PCISyslogMessageIF) {
        this.userId = message.getUserId()
        this.eventType = message.getEventType()
        this.date = message.getDate()
        this.time = message.getTime()
        this.status = message.getStatus()
        this.origination = message.getOrigination()
        this.affectedResource = message.getAffectedResource()
    }

    /**
     * 从字段映射创建日志消息
     * 
     * @param fields 字段名-值映射
     */
    public init(fields: Map<String, String>) {
        if (let Some(v) <- fields.get(USER_ID)) {
            this.userId = v
        }
        if (let Some(v) <- fields.get(EVENT_TYPE)) {
            this.eventType = v
        }
        if (let Some(v) <- fields.get(DATE)) {
            this.date = v
        }
        if (let Some(v) <- fields.get(TIME)) {
            this.time = v
        }
        if (let Some(v) <- fields.get(STATUS)) {
            this.status = v
        }
        if (let Some(v) <- fields.get(ORIGINATION)) {
            this.origination = v
        }
        if (let Some(v) <- fields.get(AFFECTED_RESOURCE)) {
            this.affectedResource = v
        }
        if (let Some(v) <- fields.get(USER_ID)) {
            this.userId = v
        }
    }

    /**
     * 创建基础日志消息（自动填充日期/时间/来源）
     * 
     * @param userId 用户标识
     * @param eventType 事件类型
     * @param status 操作状态
     * @param affectedResource 受影响资源
     */
    public init(userId: String, eventType: String, status: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType
        this.status = status
        this.affectedResource = affectedResource
    }

    /**
     * 创建带来源的日志消息（自动填充日期/时间）
     * 
     * @param userId 用户标识
     * @param eventType 事件类型
     * @param status 操作状态
     * @param origination 事件来源
     * @param affectedResource 受影响资源
     */
    public init(userId: String, eventType: String, status: String, origination: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType
        this.status = status
        this.origination = origination
        this.affectedResource = affectedResource
    }

    /**
     * 创建带自定义日期时间的日志消息（自动填充来源）
     * 
     * @param userId 用户标识
     * @param eventType 事件类型
     * @param date 日期（YYYY-MM-DD）
     * @param time 时间（HH:mm:ss）
     * @param status 操作状态
     * @param affectedResource 受影响资源
     */
    public init(userId: String, eventType: String, date: String, time: String, status: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType
        this.date = date
        this.time = time
        this.status = status
        this.affectedResource = affectedResource
    }

    /**
     * 创建完整日志消息（所有字段）
     * 
     * @param userId 用户标识
     * @param eventType 事件类型
     * @param date 日期（YYYY-MM-DD）
     * @param time 时间（HH:mm:ss）
     * @param status 操作状态
     * @param origination 事件来源
     * @param affectedResource 受影响资源
     */
    public init(userId: String, eventType: String, date: String, time: String, status: String, origination: String,
        affectedResource: String) {
        this.userId = userId
        this.eventType = eventType
        this.date = date
        this.time = time
        this.status = status
        this.origination = origination
        this.affectedResource = affectedResource
    }

    /**
     * 从DateTime创建日志消息（自动填充来源）
     * 
     * @param userId 用户标识
     * @param eventType 事件类型
     * @param date 日期时间对象
     * @param status 操作状态
     * @param affectedResource 受影响资源
     */
    public init(userId: String, eventType: String, date: DateTime, status: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType

        let dateAndTime = generateDateAndTime(date)
        this.date = dateAndTime[0]
        this.time = dateAndTime[1]

        this.status = status
        this.affectedResource = affectedResource
    }

    /**
     * 从DateTime创建完整日志消息
     * 
     * @param userId 用户标识
     * @param eventType 事件类型
     * @param date 日期时间对象
     * @param status 操作状态
     * @param origination 事件来源
     * @param affectedResource 受影响资源
     */
    public init(userId: String, eventType: String, date: DateTime, status: String, origination: String,
        affectedResource: String) {
        this.userId = userId
        this.eventType = eventType

        let dateAndTime = generateDateAndTime(date)
        this.date = dateAndTime[0]
        this.time = dateAndTime[1]

        this.status = status
        this.origination = origination
        this.affectedResource = affectedResource
    }

    /**
     * 获取用户标识（PCI 10.3.1）
     * 
     * @return 用户标识（若未设置返回 UNDEFINED）
     */
    public func getUserId() {
        if (this.userId.trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.userId
    }

    /**
     * 设置用户标识
     * 
     * @param userId 新的用户标识
     */
    public func setUserId(userId: String) {
        this.userId = userId
    }

    /**
     * 获取事件类型（PCI 10.3.2）
     * 
     * @return 事件类型（若未设置返回 UNDEFINED）
     */
    public func getEventType() {
        if ((this.eventType).trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.eventType
    }

    /**
     * 设置事件类型
     * 
     * @param eventType 新的事件类型
     */
    public func setEventType(eventType: String) {
        this.eventType = eventType
    }

    /**
     * 获取事件日期（PCI 10.3.3）
     * 
     * @return 格式为 "YYYY-MM-DD" 的日期字符串（若未设置返回当前日期）
     */
    public func getDate() {
        if ((this.date).trimAscii().isEmpty()) {
            let dateNow = generateDate()

            return dateNow
        }

        return this.date
    }

    /**
     * 设置日期（字符串格式）
     * 
     * @param date 格式为 "YYYY-MM-DD" 的日期字符串
     */
    public func setDate(date: String) {
        this.date = date
    }

    /**
     * 设置日期（DateTime对象）
     * 
     * @param date 日期时间对象
     */
    public func setDate(date: DateTime) {
        let d = generateDateAndTime(date)

        this.date = d[0]
        this.time = d[1]
    }

    /**
     * 获取事件时间（PCI 10.3.3）
     * 
     * @return 格式为 "HH:mm:ss" 的时间字符串（若未设置返回当前时间）
     */
    public func getTime() {
        if ((this.time).trimAscii().isEmpty()) {
            let timeNow = generateTime()

            return timeNow
        }

        return this.time
    }

    /**
     * 设置时间
     * 
     * @param time 格式为 "HH:mm:ss" 的时间字符串
     */
    public func setTime(time: String) {
        this.time = time
    }

    /**
     * 获取操作状态（PCI 10.3.4）
     * 
     * @return 状态标识（若未设置返回 UNDEFINED）
     */
    public func getStatus() {
        if ((this.status).trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.status
    }

    /**
     * 设置操作状态
     * 
     * @param status 新的状态标识
     */
    public func setStatus(status: String) {
        this.status = status
    }

    /**
     * 获取事件来源（PCI 10.3.5）
     * 
     * @return 来源标识（若未设置返回本地主机名）
     */
    public func getOrigination() {
        if ((this.origination).trimAscii().isEmpty()) {
            let originationHere = generateLocalHostName()

            return originationHere
        }

        return this.origination
    }

    /**
     * 设置事件来源
     * 
     * @param origination 新的来源标识
     */
    public func setOrigination(origination: String) {
        this.origination = origination
    }

    /**
     * 获取受影响资源（PCI 10.3.6）
     * 
     * @return 资源标识（若未设置返回 UNDEFINED）
     */
    public func getAffectedResource() {
        if ((this.affectedResource).trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.affectedResource
    }

    /**
     * 设置受影响资源
     * 
     * @param affectedResource 新的资源标识
     */
    public func setAffectedResource(affectedResource: String) {
        this.affectedResource = affectedResource
    }

    /**
     * 生成符合 PCI 标准的日志消息
     * 
     * @return 格式化后的完整日志消息
     * 
     * @note 格式：<用户ID>|<事件类型>|<日期>|<时间>|<状态>|<来源>|<资源>
     */
    public func createMessage() {
        let sb = StringBuilder()

        let delimiter = getDelimiter()
        let replace = getReplaceDelimiter()

        sb.append(replaceDelimiter(USER_ID, getUserId(), delimiter, replace))
        sb.append(delimiter)
        sb.append(replaceDelimiter(EVENT_TYPE, getEventType(), delimiter, replace))
        sb.append(delimiter)
        sb.append(replaceDelimiter(DATE, getDate(), delimiter, replace))
        sb.append(delimiter)
        sb.append(replaceDelimiter(TIME, getTime(), delimiter, replace))
        sb.append(delimiter)
        sb.append(replaceDelimiter(STATUS, getStatus(), delimiter, replace))
        sb.append(delimiter)
        sb.append(replaceDelimiter(ORIGINATION, getOrigination(), delimiter, replace))
        sb.append(delimiter)
        sb.append(replaceDelimiter(AFFECTED_RESOURCE, getAffectedResource(), delimiter, replace))

        return sb.toString()
    }
}