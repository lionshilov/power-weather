//
//  WeatherDetailGridView.swift
//  power-weather
//
//  Created by Лев Шилов on 30.03.2026.
//

import UIKit
import SnapKit

final class WeatherDetailGridView: UIView {

    private let feelsLikeCard = DetailCard(title: "ОЩУЩАЕТСЯ", icon: "thermometer.medium")
    private let humidityCard = DetailCard(title: "ВЛАЖНОСТЬ", icon: "drop.fill")
    private let windCard = DetailCard(title: "ВЕТЕР", icon: "wind")
    private let uvCard = DetailCard(title: "УФ-ИНДЕКС", icon: "sun.max.fill")

    override init(frame: CGRect) {
        super.init(frame: frame)

        let row1 = UIStackView(arrangedSubviews: [feelsLikeCard, humidityCard])
        row1.axis = .horizontal
        row1.spacing = 12
        row1.distribution = .fillEqually

        let row2 = UIStackView(arrangedSubviews: [windCard, uvCard])
        row2.axis = .horizontal
        row2.spacing = 12
        row2.distribution = .fillEqually

        let mainStack = UIStackView(arrangedSubviews: [row1, row2])
        mainStack.axis = .vertical
        mainStack.spacing = 12
        addSubview(mainStack)

        mainStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(feelsLike: String, humidity: String, wind: String, uvIndex: String) {
        feelsLikeCard.setValue(feelsLike)
        humidityCard.setValue(humidity)
        windCard.setValue(wind)
        uvCard.setValue(uvIndex)
    }
}

// MARK: - DetailCard

private final class DetailCard: UIView {

    private let iconView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = UIColor.white.withAlphaComponent(0.6)
        iv.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 12)
        iv.setContentHuggingPriority(.required, for: .horizontal)
        return iv
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.6)
        return label
    }()

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 32, weight: .regular)
        label.textColor = .white
        return label
    }()

    init(title: String, icon: String) {
        super.init(frame: .zero)

        backgroundColor = UIColor.white.withAlphaComponent(0.15)
        layer.cornerRadius = 15

        iconView.image = UIImage(systemName: icon)
        titleLabel.text = title

        let headerStack = UIStackView(arrangedSubviews: [iconView, titleLabel])
        headerStack.axis = .horizontal
        headerStack.spacing = 4
        headerStack.alignment = .center

        let mainStack = UIStackView(arrangedSubviews: [headerStack, valueLabel])
        mainStack.axis = .vertical
        mainStack.spacing = 10
        addSubview(mainStack)

        mainStack.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(16)
            make.trailing.bottom.lessThanOrEqualToSuperview().inset(16)
        }

        snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(110)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setValue(_ value: String) {
        valueLabel.text = value
    }
}
