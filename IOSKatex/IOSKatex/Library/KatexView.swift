//
//  KatexView.swift
//  IOSKatex
//
//  用于在界面上展示 KaTeX 公式的 UIView。
//

import UIKit
import WebKit

/// 展示 KaTeX 公式的视图组件。
public final class KatexView: UIView {
    /// LaTeX 源码。
    public var latex: String = "" {
        didSet {
            guard latex != oldValue else { return }
            renderIfReady()
        }
    }

    /// 渲染选项。
    public var options = KatexOptions() {
        didSet { renderIfReady() }
    }

    /// 渲染完成回调。
    public var onRenderComplete: ((Result<KatexRenderSize, Error>) -> Void)?

    /// 内容尺寸（渲染完成后有效）。
    public private(set) var contentSize: CGSize = .zero

    private let webView: WKWebView
    private var isTemplateLoaded = false
    private var needsRender = false
    private var widthConstraint: NSLayoutConstraint?
    private var heightConstraint: NSLayoutConstraint?

    public override init(frame: CGRect) {
        webView = KatexRenderer.shared.makeWebView()
        super.init(frame: frame)
        commonInit()
    }

    public required init?(coder: NSCoder) {
        webView = KatexRenderer.shared.makeWebView()
        super.init(coder: coder)
        commonInit()
    }

    /// 设置公式并立即渲染。
    public func setLatex(_ latex: String, options: KatexOptions = KatexOptions()) {
        var resolvedOptions = options
        resolvedOptions.applyChemistryModeDefaults()
        self.options = resolvedOptions
        self.latex = latex
    }

    private func commonInit() {
        backgroundColor = .clear
        clipsToBounds = false

        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.clipsToBounds = false
        webView.scrollView.clipsToBounds = false
        addSubview(webView)

        widthConstraint = widthAnchor.constraint(equalToConstant: 44)
        heightConstraint = heightAnchor.constraint(equalToConstant: 44)
        widthConstraint?.priority = .required
        heightConstraint?.priority = .required

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor),
            widthConstraint!,
            heightConstraint!
        ].compactMap { $0 })

        setContentHuggingPriority(.required, for: .horizontal)
        setContentHuggingPriority(.required, for: .vertical)
        setContentCompressionResistancePriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .vertical)

        KatexRenderer.shared.load(into: webView) { [weak self] in
            self?.isTemplateLoaded = true
            if self?.needsRender == true {
                self?.renderIfReady()
            }
        }
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        if contentSize != .zero {
            webView.scrollView.contentSize = contentSize
        }
    }

    private func renderIfReady() {
        guard isTemplateLoaded, !latex.isEmpty else {
            needsRender = !latex.isEmpty
            return
        }
        needsRender = false

        KatexRenderer.shared.render(latex, options: options, in: webView) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let size):
                self.applyContentSize(size)
                self.onRenderComplete?(.success(size))
            case .failure(let error):
                if self.contentSize == .zero {
                    self.onRenderComplete?(.failure(error))
                }
            }
        }
    }

    private func applyContentSize(_ size: KatexRenderSize) {
        let targetWidth = size.width + 8
        let targetHeight = size.height + 8
        let paddedWidth = max(targetWidth, contentSize.width)
        let paddedHeight = max(targetHeight, contentSize.height)
        let newSize = CGSize(width: paddedWidth, height: paddedHeight)
        guard abs(newSize.width - contentSize.width) > 0.5
                || abs(newSize.height - contentSize.height) > 0.5 else {
            return
        }
        contentSize = newSize
        widthConstraint?.constant = paddedWidth
        heightConstraint?.constant = paddedHeight
        invalidateIntrinsicContentSize()
        setNeedsLayout()
        superview?.setNeedsLayout()
    }

    public override var intrinsicContentSize: CGSize {
        if contentSize == .zero {
            return CGSize(width: 44, height: 44)
        }
        return contentSize
    }
}
