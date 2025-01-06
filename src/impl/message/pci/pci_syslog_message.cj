package syslog4cj.impl.message.pci

import syslog4cj.impl.message.AbstractSyslogMessage
import std.collection.Map
import std.time.DateTime

public class PCISyslogMessage <: AbstractSyslogMessage & PCISyslogMessageIF {
    public static let USER_ID = "userId"
    public static let EVENT_TYPE = "eventType"
    public static let DATE = "date"
    public static let TIME = "time"
    public static let STATUS = "status"
    public static let ORIGINATION = "origination"
    public static let AFFECTED_RESOURCE = "affectedResource"

    protected var userId = UNDEFINED // 10.3.1 "User Identification"
    protected var eventType = UNDEFINED // 10.3.2 "Type of event"
    protected var date = "" // 10.3.3 "Date and time" (date)
    protected var time = "" // 10.3.3 "Date and time" (time)
    protected var status = UNDEFINED // 10.3.4 "Success or failure indication"
    protected var origination = "" // 10.3.5 "Origination of Event"
    protected var affectedResource = UNDEFINED // 10.3.6 "Identity or name of affected data, system component, or resource"

    public init() {
        //
    }

    public init(message: PCISyslogMessageIF) {
        this.userId = message.getUserId()
        this.eventType = message.getEventType()
        this.date = message.getDate()
        this.time = message.getTime()
        this.status = message.getStatus()
        this.origination = message.getOrigination()
        this.affectedResource = message.getAffectedResource()
    }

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

    public init(userId: String, eventType: String, status: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType
        this.status = status
        this.affectedResource = affectedResource
    }

    public init(userId: String, eventType: String, status: String, origination: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType
        this.status = status
        this.origination = origination
        this.affectedResource = affectedResource
    }

    public init(userId: String, eventType: String, date: String, time: String, status: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType
        this.date = date
        this.time = time
        this.status = status
        this.affectedResource = affectedResource
    }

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

    public init(userId: String, eventType: String, date: DateTime, status: String, affectedResource: String) {
        this.userId = userId
        this.eventType = eventType

        let dateAndTime = generateDateAndTime(date)
        this.date = dateAndTime[0]
        this.time = dateAndTime[1]

        this.status = status
        this.affectedResource = affectedResource
    }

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

    public func getUserId() {
        if (this.userId.trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.userId
    }

    public func setUserId(userId: String) {
        this.userId = userId
    }

    public func getEventType() {
        if ((this.eventType).trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.eventType
    }

    public func setEventType(eventType: String) {
        this.eventType = eventType
    }

    public func getDate() {
        if ((this.date).trimAscii().isEmpty()) {
            let dateNow = generateDate()

            return dateNow
        }

        return this.date
    }

    public func setDate(date: String) {
        this.date = date
    }

    public func setDate(date: DateTime) {
        let d = generateDateAndTime(date)

        this.date = d[0]
        this.time = d[1]
    }

    public func getTime() {
        if ((this.time).trimAscii().isEmpty()) {
            let timeNow = generateTime()

            return timeNow
        }

        return this.time
    }

    public func setTime(time: String) {
        this.time = time
    }

    public func getStatus() {
        if ((this.status).trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.status
    }

    public func setStatus(status: String) {
        this.status = status
    }

    public func getOrigination() {
        if ((this.origination).trimAscii().isEmpty()) {
            let originationHere = generateLocalHostName()

            return originationHere
        }

        return this.origination
    }

    public func setOrigination(origination: String) {
        this.origination = origination
    }

    public func getAffectedResource() {
        if ((this.affectedResource).trimAscii().isEmpty()) {
            return UNDEFINED
        }

        return this.affectedResource
    }

    public func setAffectedResource(affectedResource: String) {
        this.affectedResource = affectedResource
    }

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
