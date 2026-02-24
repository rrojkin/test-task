//
//  NetworkManager.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/19/26.
//

import Foundation

final class NetworkManager {
    
    private var page = 1
    
    func loadNext(count: Int = 30, completion: @escaping (Result<[Photo], Error>) -> Void) {
        let urlString = "https://api.unsplash.com/photos?page=\(page)&per_page=\(count)"
        guard let url = URL(string: urlString) else {
            completion(.failure(URLError(.badURL)))
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("Client-ID \(getKey())", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let http = response as? HTTPURLResponse else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }
            
            guard (200...299).contains(http.statusCode) else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }
            
            guard let data = data else {
                completion(.failure(URLError(.zeroByteResource)))
                return
            }
            
            do {
                let photos = try JSONDecoder().decode([Photo].self, from: data)
                self.page += 1
                completion(.success(photos))
            } catch {
                completion(.failure(error))
            }
            
        }.resume()
    }
    
    private func getKey() -> String {
        guard let accessKey = Bundle.main.object(
            forInfoDictionaryKey: "UNSPLASH_ACCESS_KEY"
        ) as? String else {
            fatalError("Missing API key")
        }
        return accessKey
    }
}

