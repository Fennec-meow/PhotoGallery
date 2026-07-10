import UIKit

final class EmptyStateView: UIView {
    
    // MARK: Public Property
    
    var retryAction: (() -> Void)?
    
    // MARK: Private Property
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        imageView.image = UIImage(named: "logoError")
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .ypGrey
        
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        
        label.text = "Нет подключения к интернету"
        label.textAlignment = .center
        label.font = .regular18
        label.numberOfLines = 0
        
        return label
    }()
    
    private lazy var retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        button.setTitle("Повторить", for: .normal)
        button.addTarget(
            self,
            action: #selector(retryTapped),
            for: .touchUpInside
        )
        
        return button
    }()
    
    // MARK: Constructor
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Private Methods

private extension EmptyStateView {
    
    func setupUI() {
        
        backgroundColor = .ypWhite
        
        addSubview(imageView)
        addSubview(titleLabel)
        addSubview(retryButton)
        
        NSLayoutConstraint.activate([
            
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -60),
            imageView.heightAnchor.constraint(equalToConstant: 70),
            imageView.widthAnchor.constraint(equalToConstant: 70),
            
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            
            retryButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            retryButton.centerXAnchor.constraint(equalTo: centerXAnchor)
        ])
    }
    
    @objc
    func retryTapped() {
        retryAction?()
    }
}
