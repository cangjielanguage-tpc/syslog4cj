package syslog4cj.impl.message.modifier.mac

import crypto.digest.*
import std.sync.ReentrantMutex
import encoding.base64.*
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifier

public class MacSyslogMessageModifier <: AbstractSyslogMessageModifier {
    protected let config: MacSyslogMessageModifierConfig
    protected let hmac: HMAC
    protected let lock = ReentrantMutex()

    public init(config: MacSyslogMessageModifierConfig) {
        super(config)
        this.config = config
        this.hmac = HMAC(config.getKey(), config.getAlgorithm())
    }

    public static func createHmacSHA1(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA1(key))
    }

    public static func createHmacSHA1(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA1(base64Key))
    }

    public static func createHmacSHA256(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA256(key))
    }

    public static func createHmacSHA256(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA256(base64Key))
    }

    public static func createHmacSHA512(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA512(key))
    }

    public static func createHmacSHA512(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA512(base64Key))
    }

    public static func createHmacMD5(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacMD5(key))
    }

    public static func createHmacMD5(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacMD5(base64Key))
    }

    public func getConfig() {
        return this.config
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String) {
        synchronized(lock) {
            let messageBytes = message.toArray()
            let buffer = StringBuilder(message)
            this.hmac.write(messageBytes)
            let macBytes = this.hmac.finish()
            this.hmac.reset()
            let macString = toBase64String(macBytes)
            buffer.append(this.config.getPrefix())
            buffer.append(macString)
            buffer.append(this.config.getSuffix())
            return buffer.toString()
        }
    }

    public func verify(message: String, base64Signature: String) {
        let signature = fromBase64String(base64Signature).getOrThrow()
        return verify(message, signature)
    }

    public func verify(message: String, signature: Array<UInt8>) {
        synchronized(lock) {
            let messageBytes = message.toArray()
            this.hmac.write(messageBytes)
            let macBytes = this.hmac.finish()
            this.hmac.reset()
            return macBytes == signature
        }
    }
}
