//
//  KatexBundle.swift
//  IOSKatex
//
//  管理从 KaTeX 前端库复制到工程内的静态资源。
//

import Foundation

/// KaTeX 静态资源访问。
public enum KatexBundle {
    /// KaTeX 资源根目录。
    /// Xcode 同步资源组会将 KaTeX 文件扁平化到 Bundle 根目录，因此这里返回 Bundle 根路径。
    public static var resourceDirectoryURL: URL {
        Bundle.main.bundleURL
    }

    /// HTML 模板路径。
    public static var templateURL: URL {
        if let template = Bundle.main.url(forResource: "katex-template", withExtension: "html") {
            return template
        }
        fatalError("katex-template.html 未找到，请运行 Scripts/copy-katex-assets.sh 复制 KaTeX 资源。")
    }

    /// KaTeX 版本号（与复制的 dist 资源一致）。
    public static let version = "0.17.0"
}
