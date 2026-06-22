//
//  KatexError.swift
//  IOSKatex
//

import Foundation

/// KaTeX 渲染错误。
public enum KatexError: LocalizedError {
    case parseError(String)
    case resourceNotFound(String)
    case javaScriptError(String)
    case invalidResponse

    public var errorDescription: String? {
        switch self {
        case .parseError(let message):
            return "KaTeX 解析错误: \(message)"
        case .resourceNotFound(let name):
            return "KaTeX 资源未找到: \(name)"
        case .javaScriptError(let message):
            return "KaTeX JavaScript 错误: \(message)"
        case .invalidResponse:
            return "KaTeX 返回了无效响应"
        }
    }
}
