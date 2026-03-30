//
//  DailyForecastView.swift
//  power-weather
//
//  Created by Лев Шилов on 30.03.2026.
//

import UIKit
import SnapKit

final class DailyForecastView: UIView {

    // MARK: - UI

    private let headerIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "calendar")
        iv.tintColor = UIColor.white.withAlphaComponent(0.6)
        iv.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 11)
        iv.setContentHuggingPriority(.required, for: .horizontal)
        return iv
    }()

    private let headerTitle: UILabel = {
        let label = UILabel()
        label.text = "ПРОГНОЗ НА 3 ДНЯ"
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.6)
        return label
    }()

    private lazy var headerStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [headerIcon, headerTitle])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        return stack
    }()

    private let topSeparator: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        return view
    }()

    private let rowStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        return stack
    }()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.white.withAlphaComponent(0.15)
        layer.cornerRadius = 15
        clipsToBounds = true

        addSubview(headerStack)
        addSubview(topSeparator)
        addSubview(rowStack)

        headerStack.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.leading.equalToSuperview().offset(16)
        }

        topSeparator.snp.makeConstraints { make in
            make.top.equalTo(headerStack.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(0.5)
        }

        rowStack.snp.makeConstraints { make in
            make.top.equalTo(topSeparator.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with items: [DailyDisplayItem]) {
        rowStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard !items.isEmpty else { return }

        let overallLow = items.map(\.lowTemp).min() ?? 0
        let overallHigh = items.map(\.highTemp).max() ?? 0
        let range = max(Double(overallHigh - overallLow), 1)

        for (i, item) in items.enumerated() {
            let row = DailyRow()
            row.configure(
                item: item,
                lowFraction: Double(item.lowTemp - overallLow) / range,
                highFraction: Double(item.highTemp - overallLow) / range,
                isLast: i == items.count - 1
            )
            rowStack.addArrangedSubview(row)
        }
    }
}

// MARK: - DailyRow

private final class DailyRow: UIView {

    private let dayLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .medium)
        label.textColor = .white
        return label
    }()

    private let iconView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.tintColor = .white
        iv.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 18)
        return iv
    }()

    private let lowLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = UIColor.white.withAlphaComponent(0.6)
        label.textAlignment = .right
        return label
    }()

    private let barView = TemperatureBarView()

    private let highLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = .white
        label.textAlignment = .left
        return label
    }()

    private let bottomSeparator: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        return view
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(dayLabel)
        addSubview(iconView)
        addSubview(lowLabel)
        addSubview(barView)
        addSubview(highLabel)
        addSubview(bottomSeparator)

        snp.makeConstraints { make in
            make.height.equalTo(52)
        }

        dayLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(95)
        }

        iconView.snp.makeConstraints { make in
            make.leading.equalTo(dayLabel.snp.trailing).offset(4)
            make.centerY.equalToSuperview()
            make.width.equalTo(28)
        }

        lowLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
            make.width.equalTo(36)
        }

        highLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(36)
        }

        barView.snp.makeConstraints { make in
            make.leading.equalTo(lowLabel.snp.trailing).offset(8)
            make.trailing.equalTo(highLabel.snp.leading).offset(-8)
            make.centerY.equalToSuperview()
            make.height.equalTo(6)
        }

        bottomSeparator.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(item: DailyDisplayItem, lowFraction: Double, highFraction: Double, isLast: Bool) {
        dayLabel.text = item.dayName
        iconView.image = UIImage(systemName: item.iconName)
        lowLabel.text = "\(item.lowTemp)°"
        highLabel.text = "\(item.highTemp)°"
        barView.update(lowFraction: CGFloat(lowFraction), highFraction: CGFloat(highFraction))
        bottomSeparator.isHidden = isLast
    }
}

// MARK: - TemperatureBarView

private final class TemperatureBarView: UIView {

    private let fillView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 3
        view.clipsToBounds = true
        return view
    }()

    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor.systemTeal.cgColor,
            UIColor.systemGreen.cgColor,
            UIColor.systemYellow.cgColor,
            UIColor.systemOrange.cgColor,
        ]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        return layer
    }()

    private var lowFrac: CGFloat = 0
    private var highFrac: CGFloat = 1

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.white.withAlphaComponent(0.2)
        layer.cornerRadius = 3
        clipsToBounds = true

        addSubview(fillView)
        fillView.layer.addSublayer(gradientLayer)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func update(lowFraction: CGFloat, highFraction: CGFloat) {
        lowFrac = lowFraction
        highFrac = highFraction
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = bounds.width
        let h = bounds.height
        let x = w * lowFrac
        let fillWidth = max(w * (highFrac - lowFrac), h)
        fillView.frame = CGRect(x: x, y: 0, width: fillWidth, height: h)
        gradientLayer.frame = fillView.bounds
    }
}
