package syslog4cj.impl.message.modifier.hash

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifier
import crypto.digest.*
import std.crypto.digest.*
import encoding.base64.*

/**
 * 为 Syslog 消息添加哈希摘要的修饰器\n
 * 在日志消息末尾附加指定算法的哈希值（Base64 编码），用于消息完整性验证。
 */
public class HashSyslogMessageModifier <: AbstractSyslogMessageModifier {
    /**
     * 哈希算法配置
     */
    protected let config: HashSyslogMessageModifierConfig

    /**
     * 创建 MD5 哈希修饰器（默认配置）
     */
    public static func createMD5() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createMD5())
    }

    /**
     * 创建 SHA-1 哈希修饰器（默认配置）
     */
    public static func createSHA1() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA1())
    }

    /**
     * 创建 SHA-160 哈希修饰器（默认配置）
     */
    public static func createSHA160() {
        return createSHA1()
    }

    /**
     * 创建 SHA-256 哈希修饰器（默认配置）
     */
    public static func createSHA256() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA256())
    }

    /**
     * 创建 SHA-384 哈希修饰器（默认配置）
     */
    public static func createSHA384() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA384())
    }

    /**
     * 创建 SHA-512 哈希修饰器（默认配置）
     */
    public static func createSHA512() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA512())
    }

    /**
     * 创建自定义配置的哈希修饰器
     * 
     * @param config 哈希算法配置
     */
    public HashSyslogMessageModifier(config: HashSyslogMessageModifierConfig) {
        super(config)
        this.config = config
    }

    /**
     * 获取当前配置的哈希算法对应的消息摘要实例
     * 
     * @return 消息摘要实例
     * @throws SyslogRuntimeException 不支持的哈希算法类型
     */
    protected func obtainMessageDigest(): Digest {
        let hash = getConfig().getHashAlgorithm()
        return match {
            case hash == HashType.MD5 => MD5()
            case hash == HashType.SHA1 => SHA1()
            case hash == HashType.SHA256 => SHA256()
            case hash == HashType.SHA384 => SHA384()
            case hash == HashType.SHA512 => SHA512()
            case _ => throw SyslogRuntimeException("Unknow HashType: ${hash}")
        }
    }

    /**
     * 获取当前配置
     * 
     * @return 哈希算法配置实例
     */
    public func getConfig() {
        return this.config
    }

     /**
     * 修改日志消息：附加哈希摘要
     * 
     * @param syslog Syslog实例
     * @param facility 设施类型
     * @param level 日志级别
     * @param message 原始日志消息
     * @return 附加哈希摘要后的消息（格式：原始消息 + 前缀 + Base64(哈希) + 后缀）
     */
    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String) {
        let messageBytes = message.toArray()
        let digestInstance = obtainMessageDigest()
        let digestBytes = digest(digestInstance, messageBytes)
        let digestString = toBase64String(digestBytes)

        return message + getConfig().getPrefix() + digestString + getConfig().getSuffix()
    }

    /**
     * 验证消息完整性（Base64哈希版本）
     * 
     * @param message 原始日志消息（不含哈希部分）
     * @param base64Hash Base64编码的哈希值
     * @return 验证结果（true=哈希匹配）
     */
    public func verify(message: String, base64Hash: String){
        let hash = fromBase64String(base64Hash).getOrThrow()
        return verify(message, hash)
    }

    /**
     * 验证消息完整性（原始字节哈希版本）
     * 
     * @param message 原始日志消息（不含哈希部分）
     * @param hash 原始哈希字节数组
     * @return 验证结果（true=哈希匹配）
     */
    public func verify(message: String, hash: Array<Byte>){
        let messageBytes = message.toArray()
        let digestInstance = obtainMessageDigest()
        let digestBytes = digest(digestInstance, messageBytes)
        return digestBytes == hash
    }
}
