//
//  WeatherViewController.swift
//  power-weather
//
//  Created by Лев Шилов on 30.03.2026.
//

import UIKit
import SnapKit

final class WeatherViewController: UIViewController {

    private let viewModel = WeatherViewModel()

    // MARK: - Background

    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(red: 0.28, green: 0.52, blue: 0.90, alpha: 1.0).cgColor,
            UIColor(red: 0.16, green: 0.34, blue: 0.68, alpha: 1.0).cgColor,
        ]
        layer.locations = [0.0, 1.0]
        return layer
    }()

    // MARK: - Content

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = false
        sv.isHidden = true
        return sv
    }()

    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        return stack
    }()

    private let currentWeatherView = CurrentWeatherView()
    private let hourlyView = HourlyForecastView()
    private let dailyView = DailyForecastView()
    private let detailGrid = WeatherDetailGridView()

    // MARK: - Loading

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        return indicator
    }()

    // MARK: - Error

    private let errorContainer: UIView = {
        let view = UIView()
        view.isHidden = true
        return view
    }()

    private let errorImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "exclamationmark.triangle.fill")
        iv.tintColor = UIColor.white.withAlphaComponent(0.7)
        iv.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 44)
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.white.withAlphaComponent(0.9)
        label.font = .systemFont(ofSize: 16)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    private lazy var retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("  Повторить  ", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        button.layer.cornerRadius = 14
        button.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        return button
    }()

    private lazy var errorStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [errorImageView, errorLabel, retryButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .center
        stack.setCustomSpacing(24, after: errorLabel)
        return stack
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupHierarchy()
        setupConstraints()
        bindViewModel()
        viewModel.loadWeather()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Setup

    private func setupHierarchy() {
        view.layer.insertSublayer(gradientLayer, at: 0)

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        contentStack.addArrangedSubview(currentWeatherView)
        contentStack.addArrangedSubview(hourlyView)
        contentStack.addArrangedSubview(dailyView)
        contentStack.addArrangedSubview(detailGrid)
        contentStack.setCustomSpacing(28, after: currentWeatherView)

        view.addSubview(loadingIndicator)

        view.addSubview(errorContainer)
        errorContainer.addSubview(errorStack)
    }

    private func setupConstraints() {
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        contentStack.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(60)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(30)
            make.width.equalTo(scrollView).offset(-32)
        }

        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        errorContainer.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        errorStack.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(40)
        }

        retryButton.snp.makeConstraints { make in
            make.height.equalTo(48)
            make.width.greaterThanOrEqualTo(160)
        }
    }

    // MARK: - Binding

    private func bindViewModel() {
        viewModel.onStateChanged = { [weak self] state in
            self?.applyState(state)
        }
    }

    private func applyState(_ state: WeatherState) {
        switch state {
        case .loading:
            loadingIndicator.startAnimating()
            loadingIndicator.isHidden = false
            errorContainer.isHidden = true
            scrollView.isHidden = true

        case .loaded:
            loadingIndicator.stopAnimating()
            loadingIndicator.isHidden = true
            errorContainer.isHidden = true
            updateUI()
            if scrollView.isHidden {
                scrollView.alpha = 0
                scrollView.isHidden = false
                UIView.animate(withDuration: 0.4) { self.scrollView.alpha = 1 }
            }

        case .error(let message):
            loadingIndicator.stopAnimating()
            loadingIndicator.isHidden = true
            errorContainer.isHidden = false
            scrollView.isHidden = true
            errorLabel.text = message
        }
    }

    private func updateUI() {
        currentWeatherView.configure(
            city: viewModel.cityName,
            temperature: viewModel.currentTemp,
            condition: viewModel.conditionText,
            highLow: viewModel.highLowText
        )
        hourlyView.configure(with: viewModel.hourlyItems)
        dailyView.configure(with: viewModel.dailyItems)
        detailGrid.configure(
            feelsLike: viewModel.feelsLike,
            humidity: viewModel.humidity,
            wind: viewModel.windSpeed,
            uvIndex: viewModel.uvIndex
        )
        updateGradient()
    }

    private func updateGradient() {
        let colors: [CGColor] = viewModel.isDay
            ? [
                UIColor(red: 0.30, green: 0.55, blue: 0.92, alpha: 1.0).cgColor,
                UIColor(red: 0.18, green: 0.38, blue: 0.75, alpha: 1.0).cgColor,
            ]
            : [
                UIColor(red: 0.08, green: 0.12, blue: 0.28, alpha: 1.0).cgColor,
                UIColor(red: 0.04, green: 0.06, blue: 0.16, alpha: 1.0).cgColor,
            ]
        gradientLayer.colors = colors
    }

    @objc private func retryTapped() {
        viewModel.loadWeather()
    }
}
