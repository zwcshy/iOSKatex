//
//  ViewController.swift
//  IOSKatex
//

import UIKit

class ViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let stackView = UIStackView()
    private let titleLabel = UILabel()

    private struct FormulaExample {
        let title: String
        let latex: String
        let options: KatexOptions

        init(title: String, latex: String, options: KatexOptions = KatexOptions()) {
            self.title = title
            self.latex = latex
            self.options = options
        }
    }

    private struct FormulaSection {
        let name: String
        let examples: [FormulaExample]
    }

    private let sections: [FormulaSection] = [
        FormulaSection(name: "数学", examples: [
            FormulaExample(title: "行内公式", latex: "E = mc^2", options: KatexOptions(displayMode: false)),
            FormulaExample(title: "分数", latex: "\\frac{a}{b}", options: KatexOptions(displayMode: false)),
            FormulaExample(title: "求和", latex: "\\sum_{i=1}^{n} i = \\frac{n(n+1)}{2}", options: KatexOptions(displayMode: true)),
            FormulaExample(title: "积分", latex: "\\int_{0}^{\\infty} e^{-x^2}\\, dx = \\frac{\\sqrt{\\pi}}{2}", options: KatexOptions(displayMode: true)),
        ]),
        FormulaSection(name: "物理", examples: [
            FormulaExample(title: "牛顿第二定律", latex: "F = ma", options: KatexOptions(displayMode: false)),
            FormulaExample(title: "动能定理", latex: "E_k = \\frac{1}{2}mv^2", options: KatexOptions(displayMode: true)),
            FormulaExample(title: "万有引力定律", latex: "F = G\\frac{m_1 m_2}{r^2}", options: KatexOptions(displayMode: true)),
            FormulaExample(title: "理想气体状态方程", latex: "PV = nRT", options: KatexOptions(displayMode: false)),
            FormulaExample(title: "欧姆定律", latex: "V = IR", options: KatexOptions(displayMode: false)),
            FormulaExample(title: "德布罗意波长", latex: "\\lambda = \\frac{h}{p} = \\frac{h}{mv}", options: KatexOptions(displayMode: true)),
            FormulaExample(title: "洛伦兹力", latex: "\\vec{F} = q\\vec{E} + q\\vec{v} \\times \\vec{B}", options: KatexOptions(displayMode: true)),
            FormulaExample(title: "麦克斯韦方程（高斯定律）", latex: "\\nabla \\cdot \\vec{E} = \\frac{\\rho}{\\varepsilon_0}", options: KatexOptions(displayMode: true)),
            FormulaExample(title: "薛定谔方程", latex: "i\\hbar\\frac{\\partial \\Psi}{\\partial t} = \\hat{H}\\Psi", options: KatexOptions(displayMode: true)),
            FormulaExample(title: "爱因斯坦质能方程", latex: "E = mc^2", options: KatexOptions(displayMode: true)),
        ]),
        FormulaSection(name: "化学 · mhchem 文本", examples: [
            FormulaExample(title: "水", latex: "\\ce{H2O}", options: .chemistryText()),
            FormulaExample(title: "二氧化碳", latex: "\\ce{CO2}", options: .chemistryText()),
            FormulaExample(title: "硫酸", latex: "\\ce{H2SO4}", options: .chemistryText()),
            FormulaExample(title: "苯", latex: "\\ce{C6H6}", options: .chemistryText(displayMode: true)),
            FormulaExample(title: "苯胺", latex: "\\ce{C6H5-NH2}", options: .chemistryText(displayMode: true)),
            FormulaExample(title: "苯甲酸", latex: "\\ce{C6H5-COOH}", options: .chemistryText(displayMode: true)),
            FormulaExample(title: "氢气燃烧", latex: "\\ce{2H2 + O2 -> 2H2O}", options: .chemistryText(displayMode: true)),
            FormulaExample(title: "水的电离", latex: "\\ce{H2O <=> H+ + OH-}", options: .chemistryText(displayMode: true)),
            FormulaExample(title: "苯的硝化反应", latex: "\\ce{C6H6 + HNO3 -> C6H5-NO2 + H2O}", options: .chemistryText(displayMode: true)),
            FormulaExample(title: "苯的溴代反应", latex: "\\ce{C6H6 + Br2 -> C6H5-Br + HBr}", options: .chemistryText(displayMode: true)),
            FormulaExample(title: "溶解度积", latex: "K_{sp} = \\ce{[Ag+][Cl-]}", options: .chemistryText(displayMode: true)),
        ]),
        FormulaSection(name: "芳香烃 · 结构式 SVG", examples: [
            FormulaExample(
                title: "苯",
                latex: "\\includegraphics[height=2em, alt=苯环]{benzene.svg}\\quad \\mathrm{C_6H_6}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "甲苯",
                latex: "\\includegraphics[height=2em, alt=甲苯]{toluene.svg}\\quad \\mathrm{C_6H_5CH_3}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "苯酚",
                latex: "\\includegraphics[height=2em, alt=苯酚]{phenol.svg}\\quad \\mathrm{C_6H_5OH}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "苯胺",
                latex: "\\includegraphics[height=2em, alt=苯胺]{aniline.svg}\\quad \\mathrm{C_6H_5NH_2}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "溴苯",
                latex: "\\includegraphics[height=2em, alt=溴苯]{bromobenzene.svg}\\quad \\mathrm{C_6H_5Br}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "硝基苯",
                latex: "\\includegraphics[height=2em, alt=硝基苯]{nitrobenzene.svg}\\quad \\mathrm{C_6H_5NO_2}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "萘",
                latex: "\\includegraphics[height=2em, alt=萘]{naphthalene.svg}\\quad \\mathrm{C_{10}H_8}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "苯甲酸",
                latex: "\\includegraphics[height=2em, alt=苯甲酸]{benzoic-acid.svg}\\quad \\mathrm{C_6H_5COOH}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "苯的硝化反应",
                latex: "\\includegraphics[height=1.6em]{benzene.svg} + \\mathrm{HNO_3} \\xrightarrow{\\mathrm{H_2SO_4}} \\includegraphics[height=1.6em]{nitrobenzene.svg} + \\mathrm{H_2O}",
                options: .chemistryStructure()
            ),
            FormulaExample(
                title: "苯的溴代反应",
                latex: "\\includegraphics[height=1.6em]{benzene.svg} + \\mathrm{Br_2} \\xrightarrow{\\mathrm{FeBr_3}} \\includegraphics[height=1.6em]{bromobenzene.svg} + \\mathrm{HBr}",
                options: .chemistryStructure()
            ),
        ]),
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupUI()
        loadExamples()
    }

    private func setupUI() {
        titleLabel.text = "IOSKatex Demo (KaTeX \(KatexBundle.version))"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .leading

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(stackView)
        stackView.addArrangedSubview(titleLabel)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -16),
            stackView.widthAnchor.constraint(greaterThanOrEqualTo: scrollView.widthAnchor, constant: -32)
        ])
    }

    private func loadExamples() {
        for section in sections {
            stackView.addArrangedSubview(makeSectionHeader(section.name))
            for example in section.examples {
                let card = makeExampleCard(
                    title: example.title,
                    latex: example.latex,
                    options: example.options
                )
                stackView.addArrangedSubview(card)
            }
        }
    }

    private func makeSectionHeader(_ title: String) -> UIView {
        let label = UILabel()
        label.text = title
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .black
        return label
    }

    private func makeExampleCard(title: String, latex: String, options: KatexOptions) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor(white: 0.96, alpha: 1)
        card.layer.cornerRadius = 8
        card.clipsToBounds = false

        let nameLabel = UILabel()
        nameLabel.text = title
        nameLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        nameLabel.textColor = .darkGray

        let sourceLabel = UILabel()
        sourceLabel.text = latex
        if #available(iOS 13.0, *) {
            sourceLabel.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        } else {
            sourceLabel.font = UIFont(name: "Menlo-Regular", size: 12) ?? UIFont.systemFont(ofSize: 12)
        }
        sourceLabel.textColor = .gray
        sourceLabel.numberOfLines = 0

        let katexView = KatexView()
        katexView.setLatex(latex, options: options)
        katexView.onRenderComplete = { [weak card, weak katexView] result in
            if case .failure(let error) = result {
                print("[KatexView] \(title) 渲染失败: \(error.localizedDescription)")
            }
            if case .success = result {
                card?.layoutIfNeeded()
                katexView?.superview?.layoutIfNeeded()
            }
        }

        [nameLabel, sourceLabel, katexView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview($0)
        }

        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),

            sourceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            sourceLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),

            katexView.topAnchor.constraint(equalTo: sourceLabel.bottomAnchor, constant: 8),
            katexView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            katexView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),

            card.trailingAnchor.constraint(equalTo: katexView.trailingAnchor, constant: 12),
            card.trailingAnchor.constraint(greaterThanOrEqualTo: nameLabel.trailingAnchor, constant: 12),
            card.trailingAnchor.constraint(greaterThanOrEqualTo: sourceLabel.trailingAnchor, constant: 12)
        ])

        return card
    }
}
