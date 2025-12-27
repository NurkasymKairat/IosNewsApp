import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)
    case networkUnavailable
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received from server"
        case .decodingError:
            return "Failed to parse server response"
        case .serverError(let message):
            return "Server error: \(message)"
        case .networkUnavailable:
            return "Network unavailable. Please check your connection."
        }
    }
}

class NetworkManager {
    
    static let shared = NetworkManager()
    
    private let baseURL = "https://api.currentsapi.services/v1"
    private let apiKey = "YG0ZOPkpbWuCyM7XnpoUStaEjN38c8a8_Xakl1Vmt4K6fW1g"
    private let session: URLSession
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: configuration)
    }
    
    func fetchLatestNews(completion: @escaping (Result<[Article], NetworkError>) -> Void) {
        let settings = AppSettings.shared
        let language = settings.language.rawValue
        let region = settings.region.rawValue
        
        let urlString = "\(baseURL)/latest-news?apiKey=\(apiKey)&language=\(language)&country=\(region)"
        
        performRequest(urlString: urlString, completion: completion)
    }
    
    func searchNews(query: String, completion: @escaping (Result<[Article], NetworkError>) -> Void) {
        let settings = AppSettings.shared
        let language = settings.language.rawValue
        
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            completion(.failure(.invalidURL))
            return
        }
        
        let urlString = "\(baseURL)/search?apiKey=\(apiKey)&keywords=\(encodedQuery)&language=\(language)"
        
        performRequest(urlString: urlString, completion: completion)
    }
    
    func fetchNewsByCategory(category: String, completion: @escaping (Result<[Article], NetworkError>) -> Void) {
        let settings = AppSettings.shared
        let language = settings.language.rawValue
        let region = settings.region.rawValue
        
        let urlString = "\(baseURL)/latest-news?apiKey=\(apiKey)&language=\(language)&country=\(region)&category=\(category)"
        
        performRequest(urlString: urlString, completion: completion)
    }
    
    private func performRequest(urlString: String, completion: @escaping (Result<[Article], NetworkError>) -> Void) {
        guard let url = URL(string: urlString) else {
            DispatchQueue.main.async {
                completion(.failure(.invalidURL))
            }
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    if (error as NSError).code == NSURLErrorNotConnectedToInternet {
                        completion(.failure(.networkUnavailable))
                    } else {
                        completion(.failure(.serverError(error.localizedDescription)))
                    }
                }
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                guard (200...299).contains(httpResponse.statusCode) else {
                    DispatchQueue.main.async {
                        completion(.failure(.serverError("HTTP \(httpResponse.statusCode)")))
                    }
                    return
                }
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }
            
            do {
                let decoder = JSONDecoder()
                let response = try decoder.decode(NewsResponse.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(response.news))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError))
                }
            }
        }
        
        task.resume()
    }
    
    func downloadImage(from urlString: String, completion: @escaping (Data?) -> Void) {
        guard let url = URL(string: urlString) else {
            DispatchQueue.main.async {
                completion(nil)
            }
            return
        }
        
        let task = session.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if error != nil {
                    completion(nil)
                    return
                }
                completion(data)
            }
        }
        
        task.resume()
    }
}

class ImageCache {
    static let shared = ImageCache()
    
    private let cache = NSCache<NSString, NSData>()
    
    private init() {
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024
    }
    
    func getImage(forKey key: String) -> Data? {
        return cache.object(forKey: key as NSString) as Data?
    }
    
    func setImage(_ data: Data, forKey key: String) {
        cache.setObject(data as NSData, forKey: key as NSString, cost: data.count)
    }
    
    func removeImage(forKey key: String) {
        cache.removeObject(forKey: key as NSString)
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}
