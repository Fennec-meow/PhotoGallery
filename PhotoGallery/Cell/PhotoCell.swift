import UIKit

final class PhotoCell: UICollectionViewCell {
    
    // MARK: Public Property
    
    static let identifier = "PhotoCell"
    
    // MARK: Private Property
    
    private lazy var ui: UI = {
        let ui = createUI()
        layout(ui)
        return ui
    }()
    
    // MARK: Constructor
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        ui.imageView.image = nil
    }
}

// MARK: - Public Methods

extension PhotoCell {
    
    func configure(with photo: Photo) {
        ImageLoader.shared.loadImage(
            from: photo.file.fullPath
        ) { [weak self] image in
            
            self?.ui.imageView.image = image
        }
    }
}

// MARK: - Private Methods

private extension PhotoCell {
    
    func setupUI() {
        _ = ui
    }
}

// MARK: - UI Configuring

private extension PhotoCell {
    
    struct UI {
        let imageView: UIImageView
    }
    
    func createUI() -> UI {
        
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.layer.cornerRadius = 12
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        
        contentView.addSubview(imageView)
        
        return UI(
            imageView: imageView
        )
    }
    
    func layout(_ ui: UI) {
        NSLayoutConstraint.activate([
            
            ui.imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            ui.imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            ui.imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            ui.imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
}
