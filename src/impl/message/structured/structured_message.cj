package syslog4cj.impl.message.structured

import std.collection.Map

// TODO 
public class StructuredSyslogMessage <: StructuredSyslogMessageIF {
    public init() {}

    public init(
        messageId: String,
        procId: String,
        structuredData: ?Map<String, Map<String, String>>,
        message: String
    ) {
    }
}
