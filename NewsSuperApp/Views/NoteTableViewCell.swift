import UIKit

class NoteTableViewCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var contentPreviewLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var iconImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        contentPreviewLabel.text = nil
        dateLabel.text = nil
    }
    
    private func setupUI() {
        iconImageView.image = UIImage(systemName: "note.text")
        iconImageView.tintColor = .systemOrange
        iconImageView.contentMode = .scaleAspectFit
        
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.numberOfLines = 1
        
        contentPreviewLabel.font = UIFont.systemFont(ofSize: 14)
        contentPreviewLabel.textColor = .secondaryLabel
        contentPreviewLabel.numberOfLines = 2
        
        dateLabel.font = UIFont.systemFont(ofSize: 12)
        dateLabel.textColor = .systemGray
    }
    
    func configure(with note: Note) {
        titleLabel.text = note.title
        contentPreviewLabel.text = note.contentPreview.isEmpty ? "No content" : note.contentPreview
        dateLabel.text = note.formattedUpdatedAt
    }
}
