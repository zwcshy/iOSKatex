//
//  KatexRenderer.swift
//  IOSKatex
//
//  基于 WKWebView + 本地 KaTeX 资源的公式渲染引擎。
//

import Foundation
import WebKit

/// 渲染尺寸结果。
public struct KatexRenderSize {
    public let width: CGFloat
    public let height: CGFloat
}

/// KaTeX 渲染引擎，封装 WKWebView 与 JavaScript 桥接。
public final class KatexRenderer: NSObject {
    public static let shared = KatexRenderer()

    private let webView: WKWebView
    private var isReady = false
    private var pendingCompletions: [() -> Void] = []
    private let queue = DispatchQueue(label: "com.ioskatex.renderer")

    private override init() {
        let configuration = WKWebViewConfiguration()
        configuration.suppressesIncrementalRendering = true

        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()

        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.backgroundColor = .clear
        if #available(iOS 11.0, *) {
            webView.scrollView.contentInsetAdjustmentBehavior = .never
        }

        loadTemplate()
    }

    /// 供 `KatexView` 复用的 WebView 实例。
    func makeWebView() -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.isScrollEnabled = false
        view.scrollView.bounces = false
        view.scrollView.backgroundColor = .clear
        if #available(iOS 11.0, *) {
            view.scrollView.contentInsetAdjustmentBehavior = .never
        }
        return view
    }

    /// 加载本地 KaTeX HTML 模板。
    func load(into webView: WKWebView, completion: (() -> Void)? = nil) {
        let directory = KatexBundle.resourceDirectoryURL
        let template = KatexBundle.templateURL

        if let completion {
            let token = ObjectAssociationToken()
            token.completion = completion
            objc_setAssociatedObject(webView, &AssociatedKeys.loadCompletion, token, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }

        webView.navigationDelegate = self
        webView.loadFileURL(template, allowingReadAccessTo: directory)
    }

    /// 将 LaTeX 渲染为 HTML 字符串。
    public func renderToString(
        _ latex: String,
        options: KatexOptions = KatexOptions(),
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        whenReady { [weak self] in
            guard let self else { return }
            self.evaluate(
                function: "renderMathToString",
                latex: latex,
                options: options,
                webView: self.webView
            ) { result in
                switch result {
                case .success(let payload):
                    if let html = payload["html"] as? String {
                        completion(.success(html))
                    } else if let error = payload["error"] as? String {
                        completion(.failure(KatexError.parseError(error)))
                    } else {
                        completion(.failure(KatexError.invalidResponse))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }

    /// 在指定 WebView 中渲染公式并返回内容尺寸。
    func render(
        _ latex: String,
        options: KatexOptions = KatexOptions(),
        in webView: WKWebView,
        completion: @escaping (Result<KatexRenderSize, Error>) -> Void
    ) {
        evaluate(
            function: "renderMath",
            latex: latex,
            options: options,
            webView: webView
        ) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let payload):
                if let size = self.parseRenderSize(from: payload) {
                    completion(.success(size))
                    if payload["needsRemeasure"] as? Bool == true {
                        self.scheduleRemeasure(in: webView, completion: completion)
                    }
                } else if let error = payload["error"] as? String {
                    completion(.failure(KatexError.parseError(error)))
                } else {
                    completion(.failure(KatexError.invalidResponse))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    private func parseRenderSize(from payload: [String: Any]) -> KatexRenderSize? {
        guard let success = payload["success"] as? Bool, success,
              let width = payload["width"] as? Double,
              let height = payload["height"] as? Double else {
            return nil
        }
        return KatexRenderSize(width: CGFloat(width), height: CGFloat(height))
    }

    private func scheduleRemeasure(
        in webView: WKWebView,
        completion: @escaping (Result<KatexRenderSize, Error>) -> Void
    ) {
        let delays: [TimeInterval] = [0.05, 0.15, 0.35]
        for delay in delays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                webView.evaluateJavaScript("remeasureMathSync()") { value, _ in
                    guard let payload = value as? [String: Any],
                          let size = self.parseRenderSize(from: payload) else {
                        return
                    }
                    completion(.success(size))
                }
            }
        }
    }

    // MARK: - Private

    private func loadTemplate() {
        load(into: webView)
    }

    private func whenReady(_ block: @escaping () -> Void) {
        queue.async {
            if self.isReady {
                DispatchQueue.main.async(execute: block)
            } else {
                self.pendingCompletions.append(block)
            }
        }
    }

    private func markReady() {
        queue.async {
            self.isReady = true
            let completions = self.pendingCompletions
            self.pendingCompletions.removeAll()
            DispatchQueue.main.async {
                completions.forEach { $0() }
            }
        }
    }

    private func jsonString(from value: Any) -> String? {
        let object: Any
        if value is String {
            object = [value]
        } else if JSONSerialization.isValidJSONObject(value) {
            object = value
        } else {
            return nil
        }

        guard let data = try? JSONSerialization.data(withJSONObject: object),
              var json = String(data: data, encoding: .utf8) else {
            return nil
        }

        if value is String, json.count >= 2 {
            json.removeFirst()
            json.removeLast()
        }
        return json
    }

    private func evaluate(
        function: String,
        latex: String,
        options: KatexOptions,
        webView: WKWebView,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        guard let latexJSON = jsonString(from: latex),
              let optionsJSON = jsonString(from: options.toJavaScriptDictionary()) else {
            completion(.failure(KatexError.invalidResponse))
            return
        }

        let script = "\(function)(\(latexJSON), \(optionsJSON));"
        webView.evaluateJavaScript(script) { value, error in
            if let error {
                completion(.failure(KatexError.javaScriptError(error.localizedDescription)))
                return
            }
            if let payload = value as? [String: Any] {
                completion(.success(payload))
            } else {
                completion(.failure(KatexError.invalidResponse))
            }
        }
    }
}

// MARK: - WKNavigationDelegate

extension KatexRenderer: WKNavigationDelegate {
    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if webView === self.webView {
            markReady()
        }

        if let token = objc_getAssociatedObject(webView, &AssociatedKeys.loadCompletion) as? ObjectAssociationToken,
           let completion = token.completion {
            objc_setAssociatedObject(webView, &AssociatedKeys.loadCompletion, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            completion()
        }
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        if let token = objc_getAssociatedObject(webView, &AssociatedKeys.loadCompletion) as? ObjectAssociationToken,
           let completion = token.completion {
            objc_setAssociatedObject(webView, &AssociatedKeys.loadCompletion, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            completion()
        }
    }
}

// MARK: - Associated Object Helpers

private enum AssociatedKeys {
    static var loadCompletion = "katexLoadCompletion"
}

private final class ObjectAssociationToken {
    var completion: (() -> Void)?
}
