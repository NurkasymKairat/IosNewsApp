import UIKit

class NewsTableViewCell: UITableViewCell {
    
    @IBOutlet weak var articleImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    
    private var currentImageURL: String?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        articleImageView.image = nil
        currentImageURL = nil
    }
    
    private func setupUI() {
        articleImageView.contentMode = .scaleAspectFill
        articleImageView.clipsToBounds = true
        articleImageView.layer.cornerRadius = 8
        articleImageView.backgroundColor = .systemGray5
        
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.numberOfLines = 2
        
        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 2
        
        authorLabel.font = UIFont.systemFont(ofSize: 12)
        authorLabel.textColor = .systemGray
        
        dateLabel.font = UIFont.systemFont(ofSize: 12)
        dateLabel.textColor = .systemGray
        
        categoryLabel.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        categoryLabel.textColor = .white
        categoryLabel.backgroundColor = .systemBlue
        categoryLabel.layer.cornerRadius = 4
        categoryLabel.clipsToBounds = true
        categoryLabel.textAlignment = .center
    }
    
    func configure(with article: Article) {
        titleLabel.text = article.title
        descriptionLabel.text = article.safeDescription
        authorLabel.text = article.safeAuthor
        dateLabel.text = article.formattedDate
        categoryLabel.text = "  \(article.categoryString)  "
        
        if let imageURL = article.image, !imageURL.isEmpty {
            loadImage(from: imageURL)
        } else {
            articleImageView.image = UIImage(systemName: "newspaper.fill")
            articleImageView.tintColor = .systemGray3
        }
    }
    
    private func loadImage(from urlString: String) {
        currentImageURL = urlString
        
        if let cachedData = ImageCache.shared.getImage(forKey: urlString),
           let image = UIImage(data: cachedData) {
            articleImageView.image = image
            return
        }
        
        articleImageView.image = UIImage(systemName: "photo")
        articleImageView.tintColor = .systemGray3
        
        NetworkManager.shared.downloadImage(from: urlString) { [weak self] data in
            guard let self = self,
                  self.currentImageURL == urlString,
                  let data = data,
                  let image = UIImage(data: data) else {
                return
            }
            
            ImageCache.shared.setImage(data, forKey: urlString)
            self.articleImageView.image = image
        }
    }
}
