//
//  KatexOptions.swift
//  IOSKatex
//
//  KaTeX 渲染选项，对应前端 katex.render / katex.renderToString 的 options。
//

import Foundation

/// KaTeX 渲染输出格式。
public enum KatexOutput: String {
    case html
    case mathml
    case htmlAndMathml
}

/// 化学内容渲染模式，由调用方选择。
public enum KatexChemistryMode {
    /// 默认模式，不使用化学扩展。
    case none
    /// mhchem 文本模式：使用 `\ce{}`、`\pu{}`（与 KaTeX 前端一致）。
    case mhchemText
    /// SVG 结构式模式：使用 `\includegraphics` 加载本地苯环等结构图。
    case structureSVG
}

/// KaTeX 渲染配置，与前端 `KatexOptions` 对齐。
public struct KatexOptions {
    /// 是否以 display mode 渲染（块级公式）。
    public var displayMode: Bool
    /// 化学渲染模式。
    public var chemistryMode: KatexChemistryMode
    /// 输出格式。
    public var output: KatexOutput
    /// display 模式下 tag 是否显示在左侧。
    public var leqno: Bool
    /// display 模式下是否左对齐。
    public var fleqn: Bool
    /// 遇到不支持命令时是否抛出错误。
    public var throwOnError: Bool
    /// `throwOnError` 为 false 时的错误颜色。
    public var errorColor: String
    /// 自定义宏。
    public var macros: [String: String]
    /// 最小规则厚度（em）。
    public var minRuleThickness: Double?
    /// 颜色是否受 `\color` 等命令影响。
    public var colorIsTextColor: Bool
    /// 最大展开次数。
    public var maxExpand: Int?
    /// 最大尺寸（pt）。
    public var maxSize: Int?
    /// 严格模式。
    public var strict: Bool
    /// 是否信任输入（启用 `\includegraphics` 等命令）。
    public var trust: Bool

    public init(
        displayMode: Bool = false,
        chemistryMode: KatexChemistryMode = .none,
        output: KatexOutput = .htmlAndMathml,
        leqno: Bool = false,
        fleqn: Bool = false,
        throwOnError: Bool = true,
        errorColor: String = "#cc0000",
        macros: [String: String] = [:],
        minRuleThickness: Double? = nil,
        colorIsTextColor: Bool = false,
        maxExpand: Int? = nil,
        maxSize: Int? = nil,
        strict: Bool = false,
        trust: Bool = false
    ) {
        self.displayMode = displayMode
        self.chemistryMode = chemistryMode
        self.output = output
        self.leqno = leqno
        self.fleqn = fleqn
        self.throwOnError = throwOnError
        self.errorColor = errorColor
        self.macros = macros
        self.minRuleThickness = minRuleThickness
        self.colorIsTextColor = colorIsTextColor
        self.maxExpand = maxExpand
        self.maxSize = maxSize
        self.strict = strict
        self.trust = trust
        self.applyChemistryModeDefaults()
    }

    /// mhchem 文本模式预设（`\ce{}`）。
    public static func chemistryText(displayMode: Bool = false) -> KatexOptions {
        KatexOptions(displayMode: displayMode, chemistryMode: .mhchemText)
    }

    /// SVG 结构式模式预设（`\includegraphics`）。
    public static func chemistryStructure(displayMode: Bool = true) -> KatexOptions {
        KatexOptions(displayMode: displayMode, chemistryMode: .structureSVG)
    }

    /// 根据 `chemistryMode` 自动设置 `trust` 等选项。
    public mutating func applyChemistryModeDefaults() {
        switch chemistryMode {
        case .none, .mhchemText:
            break
        case .structureSVG:
            trust = true
        }
    }

    /// 转为可注入 JavaScript 的字典。
    func toJavaScriptDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "displayMode": displayMode,
            "output": output.rawValue,
            "leqno": leqno,
            "fleqn": fleqn,
            "throwOnError": throwOnError,
            "errorColor": errorColor,
            "colorIsTextColor": colorIsTextColor,
            "strict": strict,
            "trust": trust
        ]

        if !macros.isEmpty {
            dict["macros"] = macros
        }
        if let minRuleThickness {
            dict["minRuleThickness"] = minRuleThickness
        }
        if let maxExpand {
            dict["maxExpand"] = maxExpand
        }
        if let maxSize {
            dict["maxSize"] = maxSize
        }

        return dict
    }
}
