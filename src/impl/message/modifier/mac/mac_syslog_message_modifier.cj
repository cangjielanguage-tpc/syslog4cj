package syslog4cj.impl.message.modifier.mac

import crypto.digest.*
import std.sync.ReentrantMutex
import encoding.base64.*
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifier

/**
 * 基于 HMAC 的 Syslog 消息认证修饰器\n
 * 为日志消息添加消息认证码（MAC），提供消息完整性和真实性验证，
 * 防止日志在传输过程中被篡改。
 */
public class MacSyslogMessageModifier <: AbstractSyslogMessageModifier {
    /**
     * HMAC 算法配置
     */
    protected let config: MacSyslogMessageModifierConfig
    
    /**
     * HMAC 计算实例
     */
    protected let hmac: HMAC
    
    /**
     * 线程安全互斥锁（HMAC 实例通常非线程安全）
     */
    protected let lock = ReentrantMutex()

    /**
     * 使用指定配置创建修饰器
     * 
     * @param config HMAC 算法和密钥配置
     */
    public init(config: MacSyslogMessageModifierConfig) {
        super(config)
        this.config = config
        this.hmac = HMAC(config.getKey(), config.getAlgorithm())
    }

    /**
     * 创建 HMAC-SHA1 修饰器（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacSHA1(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA1(key))
    }

    /**
     * 创建 HMAC-SHA1 修饰器（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacSHA1(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA1(base64Key))
    }

    /**
     * 创建 HMAC-SHA256 修饰器（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacSHA256(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA256(key))
    }

    /**
     * 创建 HMAC-SHA256 修饰器（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacSHA256(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA256(base64Key))
    }

    /**
     * 创建 HMAC-SHA512 修饰器（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacSHA512(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA512(key))
    }

    /**
     * 创建 HMAC-SHA512 修饰器（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacSHA512(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacSHA512(base64Key))
    }

    /**
     * 创建 HMAC-MD5 修饰器（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacMD5(key: Array<UInt8>) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacMD5(key))
    }

    /**
     * 创建 HMAC-MD5 修饰器（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacMD5(base64Key: String) {
        return MacSyslogMessageModifier(MacSyslogMessageModifierConfig.createHmacMD5(base64Key))
    }

    /**
     * 获取当前配置
     * 
     * @return HMAC算法配置实例
     */
    public func getConfig() {
        return this.config
    }

    /**
     * 修改日志消息：附加HMAC认证码
     * 
     * @param syslog Syslog实例
     * @param facility 设施类型
     * @param level 日志级别
     * @param message 原始日志消息
     * @return 附加HMAC后的消息（格式：原始消息 + 前缀 + Base64(MAC) + 后缀）
     * 
     * @note 线程安全：使用互斥锁保护HMAC计算过程
     */
    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String) {
        // 加锁确保线程安全（HMAC实例通常非线程安全）
        synchronized(lock) {
            let messageBytes = message.toArray()
            let buffer = StringBuilder(message)
            
            // 计算消息认证码
            this.hmac.write(messageBytes)
            let macBytes = this.hmac.finish()
            this.hmac.reset()  // 重置HMAC状态
            
            // 转换为Base64字符串
            let macString = toBase64String(macBytes)
            
            // 组合最终消息
            buffer.append(this.config.getPrefix())
            buffer.append(macString)
            buffer.append(this.config.getSuffix())
            return buffer.toString()
        }
    }

    /**
     * 验证消息完整性（Base64 MAC版本）
     * 
     * @param message 原始日志消息（不含MAC部分）
     * @param base64Signature Base64编码的MAC值
     * @return 验证结果（true=MAC匹配）
     * 
     * @note 线程安全：使用互斥锁保护HMAC计算过程
     */
    public func verify(message: String, base64Signature: String) {
        let signature = fromBase64String(base64Signature).getOrThrow()
        return verify(message, signature)
    }

    /**
     * 验证消息完整性（原始字节MAC版本）
     * 
     * @param message 原始日志消息（不含MAC部分）
     * @param signature 原始MAC字节数组
     * @return 验证结果（true=MAC匹配）
     * 
     * @note 线程安全：使用互斥锁保护HMAC计算过程
     */
    public func verify(message: String, signature: Array<UInt8>) {
        synchronized(lock) {
            let messageBytes = message.toArray()
            
            // 重新计算MAC
            this.hmac.write(messageBytes)
            let macBytes = this.hmac.finish()
            this.hmac.reset()  // 重置HMAC状态
            
            // 比较MAC值
            return macBytes == signature
        }
    }
}