package syslog4cj.impl.message.modifier.mac

import crypto.digest.*
import std.sync.ReentrantMutex
import encoding.base64.*

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifier

/**
 * MacSyslogMessageModifier is an implementation of SyslogMessageModifierIF
 * that provides support for Java Cryptographic signed hashes (HmacSHA1, etc.)
 * <p/>
 * <p>Syslog4j is licensed under the Lesser GNU Public License v2.1.  A copy
 * of the LGPL license is available in the META-INF folder in all
 * distributions of Syslog4j and in the base directory of the "doc" ZIP.</p>
 *
 * @author &lt;syslog4j@productivity.org&gt;
 * @version $Id: MacSyslogMessageModifier.java,v 1.5 2010/10/28 05:10:57 cvs Exp $
 */
public class MacSyslogMessageModifier <: AbstractSyslogMessageModifier {
    protected var config: ?MacSyslogMessageModifierConfig = None
    protected var hmac:?HMAC = None
    protected let lock = ReentrantMutex()

    public init(config: MacSyslogMessageModifierConfig){
        super(config)
        this.config = config

        try {
            this.hmac = HMAC(config.getKey().getOrThrow(), config.getAlgorithm().getOrThrow())

        } catch (e: CryptoException) {
            throw SyslogRuntimeException(e.toString())
        } 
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
        synchronized (lock) {
            var messageBytes = message.toArray()

            var buffer = StringBuilder(message)

            this.hmac.getOrThrow().write(messageBytes)
            var macBytes = this.hmac.getOrThrow().finish()

            var macString = toBase64String(macBytes)

            buffer.append(this.config.getOrThrow().getPrefix())
            buffer.append(macString)
            buffer.append(this.config.getOrThrow().getSuffix())

            return buffer.toString()
        }
    }

    public func verify(message: String, base64Signature: String) {
        var signature = fromBase64String(base64Signature).getOrThrow()

        return verify(message, signature)
    }

    public func verify(message: String, signature: Array<UInt8>) {
        synchronized (lock) {
            var messageBytes = message.toArray()
            this.hmac.getOrThrow().write(messageBytes)
            var macBytes = this.hmac.getOrThrow().finish()

            return macBytes == signature
        }
    }
}
