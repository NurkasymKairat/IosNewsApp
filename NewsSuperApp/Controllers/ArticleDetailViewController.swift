import UIKit
import SafariServices

class ArticleDetailViewController: UIViewController {
    
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var articleImageView: UIImageView!
    private var titleLabel: UILabel!
    private var authorLabel: UILabel!
    private var dateLabel: UILabel!
    private var categoryLabel: UILabel!
    private var descriptionLabel: UILabel!
    private var readMoreButton: UIButton!
    
    var article: Article?
    private var isSaved = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        createUI()
        setupUI()
        configureWithArticle()
        updateSaveButton()
    }
    
    private func createUI() {
        view.backgroundColor = .systemBackground
        
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        articleImageView = UIImageView()
        articleImageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(articleImageView)
        
        titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        authorLabel = UILabel()
        authorLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(authorLabel)
        
        dateLabel = UILabel()
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(dateLabel)
        
        categoryLabel = UILabel()
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(categoryLabel)
        
        descriptionLabel = UILabel()
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(descriptionLabel)
        
        readMoreButton = UIButton(type: .system)
        readMoreButton.translatesAutoresizingMaskIntoConstraints = false
        readMoreButton.addTarget(self, action: #selector(readMoreTapped), for: .touchUpInside)
        contentView.addSubview(readMoreButton)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            articleImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            articleImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            articleImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            articleImageView.heightAnchor.constraint(equalToConstant: 200),
            
            titleLabel.topAnchor.constraint(equalTo: articleImageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            authorLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            authorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            authorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            dateLabel.topAnchor.constraint(equalTo: authorLabel.bottomAnchor, constant: 8),
            dateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            categoryLabel.centerYAnchor.constraint(equalTo: dateLabel.centerYAnchor),
            categoryLabel.leadingAnchor.constraint(equalTo: dateLabel.trailingAnchor, constant: 12),
            
            descriptionLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 16),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            readMoreButton.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 24),
            readMoreButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            readMoreButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            readMoreButton.heightAnchor.constraint(equalToConstant: 50),
            readMoreButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
    }
    
    private func setupUI() {
        title = "Article"
        navigationItem.largeTitleDisplayMode = .never
        
        articleImageView.contentMode = .scaleAspectFill
        articleImageView.clipsToBounds = true
        articleImageView.layer.cornerRadius = 12
        articleImageView.backgroundColor = .systemGray5
        
        titleLabel.numberOfLines = 0
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        
        authorLabel.textColor = .systemGray
        authorLabel.font = UIFont.systemFont(ofSize: 14)
        
        dateLabel.textColor = .systemGray
        dateLabel.font = UIFont.systemFont(ofSize: 14)
        
        categoryLabel.textColor = .systemBlue
        categoryLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        
        descriptionLabel.numberOfLines = 0
        descriptionLabel.font = UIFont.systemFont(ofSize: 16)
        descriptionLabel.textColor = .label
        
        readMoreButton.setTitle("Read Full Article", for: .normal)
        readMoreButton.setTitleColor(.white, for: .normal)
        readMoreButton.backgroundColor = .systemBlue
        readMoreButton.layer.cornerRadius = 12
        readMoreButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        
        let shareButton = UIBarButtonItem(barButtonSystemItem: .action, target: self, action: #selector(shareArticle))
        let saveButton = UIBarButtonItem(image: UIImage(systemName: "bookmark"), style: .plain, target: self, action: #selector(toggleSaveArticle))
        navigationItem.rightBarButtonItems = [shareButton, saveButton]
    }
    
    private func configureWithArticle() {
        guard let article = article else { return }
        
        titleLabel.text = article.title
        authorLabel.text = "By \(article.safeAuthor)"
        dateLabel.text = article.formattedDate
        categoryLabel.text = article.categoryString
        descriptionLabel.text = article.safeDescription
        
        if let imageURLString = article.image, !imageURLString.isEmpty {
            loadImage(from: imageURLString)
        } else {
            articleImageView.image = UIImage(systemName: "newspaper.fill")
            articleImageView.tintColor = .systemGray3
            articleImageView.contentMode = .scaleAspectFit
        }
        
        isSaved = DataManager.shared.isArticleSaved(article)
    }
    
    private func loadImage(from urlString: String) {
        if let cachedData = ImageCache.shared.getImage(forKey: urlString),
           let image = UIImage(data: cachedData) {
            articleImageView.image = image
            return
        }
        
        NetworkManager.shared.downloadImage(from: urlString) { [weak self] data in
            guard let self = self, let data = data, let image = UIImage(data: data) else {
                self?.articleImageView.image = UIImage(systemName: "newspaper.fill")
                self?.articleImageView.tintColor = .systemGray3
                return
            }
            
            ImageCache.shared.setImage(data, forKey: urlString)
            self.articleImageView.image = image
        }
    }
    
    private func updateSaveButton() {
        let imageName = isSaved ? "bookmark.fill" : "bookmark"
        if let saveButton = navigationItem.rightBarButtonItems?.last {
            saveButton.image = UIImage(systemName: imageName)
        }
    }
    
    @objc private func readMoreTapped() {
        guard let article = article, let url = URL(string: article.url) else { return }
        
        let safariVC = SFSafariViewController(url: url)
        safariVC.preferredControlTintColor = .systemBlue
        present(safariVC, animated: true)
    }
    
    @objc private func shareArticle() {
        guard let article = article else { return }
        
        let shareText = "\(article.title)\n\n\(article.url)"
        let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        
        if let popover = activityVC.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.first
        }
        
        present(activityVC, animated: true)
    }
    
    @objc private func toggleSaveArticle() {
        guard let article = article else { return }
        
        if isSaved {
            DataManager.shared.removeArticle(withId: article.id)
            isSaved = false
            showToast(message: "Article removed from saved")
        } else {
            DataManager.shared.saveArticle(article)
            isSaved = true
            showToast(message: "Article saved!")
        }
        
        updateSaveButton()
    }
    
    private func showToast(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            alert.dismiss(animated: true)
        }
    }
}
