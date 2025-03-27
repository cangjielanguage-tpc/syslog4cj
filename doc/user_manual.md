# Syslog4cj 用户手册

## 简介
Syslog4cj 是一个用于处理系统日志（Syslog）的库，它提供了丰富的功能和灵活的配置选项，支持多种系统日志协议，如 TCP、UDP 等。通过该库，开发者能够方便地在应用程序中实现系统日志的记录、传输和处理，同时还支持一些高级特性，如添加序号、哈希处理、自定义配置以及结构化日志记录等。

## 基本用法
### 获取实例
展示了如何获取一个基于 TCP 协议的 Syslog 实例。Syslog.getInstance("tcp") 尝试获取一个使用 TCP 协议的 Syslog 实例，之后使用 warn 方法记录一条警告级别的日志消息。
```
// 获取基于 TCP 协议的 Syslog 实例
let syslog = Syslog.getInstance("tcp").getOrThrow()
// 记录一条警告级别的日志消息
syslog.warn("Log Message")
```

### 设置主机，并登录
先获取一个基于 TCP 协议的 Syslog 实例，然后通过 getConfig() 方法获取该实例的配置对象，接着使用 setHost 和 setPort 方法分别设置 Syslog 服务器的主机地址和端口号。最后使用 info 方法记录一条信息级别的日志消息。
```
// 获取基于 TCP 协议的 Syslog 实例,并设置主机、端口
let syslog = Syslog.getInstance("tcp").getOrThrow()
syslog.getconfig().setHost(host)
syslog.getConfig().setPort(port)
// 记录一条信息级别的日志消息
syslog.info("Log Message")
```

### 序号
通过 addMessageModifier 方法添加一个 SequentialSyslogMessageModifier 消息修饰器，该修饰器会为每条日志消息添加一个序号。然后记录一条带有序号的信息级别的日志消息。
```
let syslog = Syslog.getInstance("UDP").getOrThrow()
// 添加一个默认的序号消息修饰器，用于为日志消息添加序号
syslog.getConfig().addMessageModifier(SequentialSyslogMessageModifier.createDefault())
syslog.info("Message with a serial number appended")
```

### SHA256哈希
添加一个 HashSyslogMessageModifier 消息修饰器，该修饰器使用 SHA256 算法对日志消息进行哈希处理。然后记录一条经过哈希处理的信息级别的日志消息
```
let syslog = Syslog.getInstance("UDP").getOrThrow()
// 添加一个使用 SHA256 算法的哈希消息修饰器
syslog.getConfig().addMessageModifier(HashSyslogMessageModifier.createSHA256())
syslog.info("Hash'd message")
```

### 自定义系统日志实现
创建一个自定义的系统日志配置对象 MyVeryOwnCustomUdpSyslogConfig，然后使用创建一个名为 customUdp 的自定义 Syslog 实例，并将自定义配置对象传入。最后，获取该自定义实例并记录一条信息级别的日志消息。
```
var config = MyVeryOwnCustomUdpSyslogConfig();
Syslog.createInstance("customUdp",config)
Syslog.getInstance("customUdp").getOrThrow().info("Log Message")
```

### 创建PCISyslog消息
创建一个 PCISyslogMessage 对象，该对象用于创建符合 PCI DSS 审计日志要求的消息，需要传入应用程序 ID、用户 ID、操作类型、操作结果等信息。
```
let message = PCISyslogMessage("appId","jsmith","login","success","jsmith")
Syslog.getInstance("udp").getOrThrow().info(message)
```

### 基于TCP SSL的系统日志
创建一个 TlsTCPNetSyslogConfig 配置对象，该配置对象用于配置基于 TCP SSL 的系统日志。创建实例，并记录一条使用 SSL 加密的测试日志消息。
```
let config = TlsTCPNetSyslogConfig()
Syslog.createInstance("tls", config).getOrThrow()
Syslog.getInstance("tls").getOrThrow().info("Test SSL Log Message")
```

### 同时发送至多种系统日志协议
创建一个 MultipleSyslogConfig 配置对象，该对象用于配置同时使用多种系统日志协议。使用 addProtocol 方法添加 TCP 和 UDP 协议。然后创建实例，并记录一条测试日志消息，该消息会同时通过 TCP 和 UDP 协议发送。
```
let config = MultipleSyslogConfig()
config.addProtocol("tcp")
config.addProtocol("udp")
Syslog.createInstance("multiple",config);
// 记录一条测试日志消息，该消息会同时通过 TCP 和 UDP 协议发送
Syslog.getInstance("multiple").getOrThrow().info("Multiple Test Log Message")

```

### 结构化系统日志 - 使用StructuredSyslogMessage实例
创建一个嵌套的 HashMap 用于存储结构化数据。然后创建一个 StructuredSyslogMessage 对象，传入消息 ID、空字符串（可能用于特定标识）、结构化数据和消息内容，并记录该结构化日志消息。
```
let syslog = Syslog.getInstance("udp").getOrThrow()
let mapin = HashMap<String, String>()
mapin.put("keyin","value")
let map = HashMap<String, HashMap<String, String>>()
map.put("key",mapin)
let message = StructuredSyslogMessage("msgId", "", map, "my message")
syslog.info(message)
```

### 结构化系统日志 - 将所有日志记录设置为“udp”协议
获取基于 UDP 协议的 Syslog 实例，通过 setUseStructuredData(true) 方法将该实例的日志记录设置为使用结构化数据。
```
let syslog = Syslog.getInstance("udp").getOrThrow()
// 设置该实例的日志记录使用结构化数据
syslog.getConfig().setUseStructuredData(true)
syslog.info("Structured Test Log Message"))
```
