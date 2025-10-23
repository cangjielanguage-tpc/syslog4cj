package syslog4cj.impl.message.modifier.mac

import crypto.digest.*
import encoding.base64.*
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifierConfig

/**
 * MAC（消息认证码）日志消息修饰器的配置类\n
 * 用于配置 MacSyslogMessageModifier 所需的算法和密钥，
 * 支持通过原始字节或Base64字符串设置密钥。
 */
public class MacSyslogMessageModifierConfig <: AbstractSyslogMessageModifierConfig {
    /**
     * MAC算法类型（如HMAC-SHA256）
     */
    protected var algorithm: HashType
    
    /**
     * MAC计算使用的密钥字节数组
     */
    protected var key: Array<UInt8>

    /**
     * 使用算法类型和原始密钥字节创建配置
     * 
     * @param algorithm MAC算法类型
     * @param keyBytes 原始密钥字节数组
     */
    public init(algorithm: HashType, keyBytes: Array<UInt8>) {
        this.algorithm = algorithm
        this.key = keyBytes
    }

    /**
     * 使用算法类型和Base64编码密钥创建配置
     * 
     * @param algorithm MAC算法类型
     * @param base64Key Base64编码的密钥字符串
     * @throws SyslogRuntimeException 当Base64解码失败时抛出
     */
    public init(algorithm: HashType, base64Key: String) {
        this(
            algorithm,
            fromBase64String(base64Key).getOrThrow {
                SyslogRuntimeException("key 解码失败")
            }
        )
    }

    /**
     * 创建HMAC-SHA1配置（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacSHA1(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.SHA1, key)
    }

    /**
     * 创建HMAC-SHA1配置（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacSHA1(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.SHA1, base64Key)
    }

    /**
     * 创建HMAC-SHA256配置（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacSHA256(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.SHA256, key)
    }

    /**
     * 创建HMAC-SHA256配置（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacSHA256(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.SHA256, base64Key)
    }

    /**
     * 创建HMAC-SHA512配置（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacSHA512(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.SHA512, key)
    }

    /**
     * 创建HMAC-SHA512配置（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacSHA512(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.SHA512, base64Key)
    }

    /**
     * 创建HMAC-MD5配置（原始密钥字节）
     * 
     * @param key 原始密钥字节数组
     */
    public static func createHmacMD5(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.MD5, key)
    }

    /**
     * 创建HMAC-MD5配置（Base64密钥）
     * 
     * @param base64Key Base64编码的密钥字符串
     */
    public static func createHmacMD5(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.MD5, base64Key);
    }

    /**
     * 获取当前配置的MAC算法类型
     * 
     * @return MAC算法类型
     */
    public func getAlgorithm() {
        return this.algorithm
    }

    /**
     * 获取当前配置的密钥字节数组
     * 
     * @return 密钥字节数组
     */
    public func getKey() {
        return this.key
    }

    /**
     * 设置新的密钥字节数组
     * 
     * @param key 新的密钥字节数组
     */
    public func setKey(key: Array<UInt8>) {
        this.key = key
    }
}