import UIKit

protocol NoteDetailDelegate: AnyObject {
    func didSaveNote()
}

class NoteDetailViewController: UIViewController {
    
    private var titleTextField: UITextField!
    private var contentTextView: UITextView!
    private var dateLabel: UILabel!
    private var characterCountLabel: UILabel!
    
    var note: Note?
    var isEditingMode = false
    weak var delegate: NoteDetailDelegate?
    
    private let maxCharacters = 5000
    
    override func viewDidLoad() {
        super.viewDidLoad()
        createUI()
        setupUI()
        configureWithNote()
        setupKeyboardHandling()
    }
    
    private func createUI() {
        view.backgroundColor = .systemBackground
        
        titleTextField = UITextField()
        titleTextField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleTextField)
        
        dateLabel = UILabel()
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dateLabel)
        
        characterCountLabel = UILabel()
        characterCountLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(characterCountLabel)
        
        contentTextView = UITextView()
        contentTextView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentTextView)
        
        NSLayoutConstraint.activate([
            titleTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            dateLabel.topAnchor.constraint(equalTo: titleTextField.bottomAnchor, constant: 8),
            dateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            
            characterCountLabel.centerYAnchor.constraint(equalTo: dateLabel.centerYAnchor),
            characterCountLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            contentTextView.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 8),
            contentTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            contentTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            contentTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        view.endEditing(true)
    }
    
    private func setupUI() {
        title = isEditingMode ? "Edit Note" : "New Note"
        navigationItem.largeTitleDisplayMode = .never
        
        let saveButton = UIBarButtonItem(barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
        navigationItem.rightBarButtonItem = saveButton
        
        titleTextField.placeholder = "Note title"
        titleTextField.font = UIFont.boldSystemFont(ofSize: 20)
        titleTextField.borderStyle = .none
        titleTextField.delegate = self
        
        contentTextView.font = UIFont.systemFont(ofSize: 16)
        contentTextView.layer.cornerRadius = 8
        contentTextView.layer.borderWidth = 1
        contentTextView.layer.borderColor = UIColor.systemGray4.cgColor
        contentTextView.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        contentTextView.delegate = self
        
        dateLabel.textColor = .systemGray
        dateLabel.font = UIFont.systemFont(ofSize: 12)
        
        characterCountLabel.textColor = .systemGray
        characterCountLabel.font = UIFont.systemFont(ofSize: 12)
        characterCountLabel.textAlignment = .right
        
        updateCharacterCount()
    }
    
    private func configureWithNote() {
        if let note = note {
            titleTextField.text = note.title
            contentTextView.text = note.content
            dateLabel.text = "Last updated: \(note.formattedUpdatedAt)"
        } else {
            dateLabel.text = "New note"
            contentTextView.text = ""
        }
        updateCharacterCount()
    }
    
    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    private func updateCharacterCount() {
        let count = contentTextView.text.count
        characterCountLabel.text = "\(count)/\(maxCharacters)"
        characterCountLabel.textColor = count > maxCharacters ? .systemRed : .systemGray
    }
    
    @objc private func saveTapped() {
        guard let title = titleTextField.text, !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            showAlert(title: "Error", message: "Please enter a title for your note.")
            return
        }
        
        let content = contentTextView.text ?? ""
        
        if content.count > maxCharacters {
            showAlert(title: "Error", message: "Content exceeds maximum character limit.")
            return
        }
        
        if isEditingMode, var existingNote = note {
            existingNote.title = title.trimmingCharacters(in: .whitespaces)
            existingNote.content = content
            existingNote.updatedAt = Date()
            DataManager.shared.updateNote(existingNote)
        } else {
            let newNote = Note(
                title: title.trimmingCharacters(in: .whitespaces),
                content: content
            )
            DataManager.shared.saveNote(newNote)
        }
        
        delegate?.didSaveNote()
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        
        let keyboardHeight = keyboardFrame.height
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: keyboardHeight, right: 0)
        
        contentTextView.contentInset = contentInsets
        contentTextView.scrollIndicatorInsets = contentInsets
    }
    
    @objc private func keyboardWillHide(notification: Notification) {
        contentTextView.contentInset = .zero
        contentTextView.scrollIndicatorInsets = .zero
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension NoteDetailViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        contentTextView.becomeFirstResponder()
        return true
    }
}

extension NoteDetailViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        updateCharacterCount()
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let newLength = currentText.count + text.count - range.length
        return newLength <= maxCharacters + 100
    }
}
