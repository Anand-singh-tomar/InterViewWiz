//
//  FireStoreHelper.swift
//  IntervieWiz
//
//  Created by Anand Singh on 19/12/25.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore


final class FirestoreService {
    
    static let shared = FirestoreService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    var userId: String {
        guard let uid = Auth.auth().currentUser?.uid else {
            fatalError("User not authenticated")
        }
        return uid
    }
    
    // MARK: - Create / Update
    func set<T: Encodable>(
        _ data: T,
        at path: String
    ) async throws {
        try db.document(path).setData(from: data)
    }
    
    func update(
        _ data: [String: Any],
        at path: String
    ) async throws {
        try await db.document(path).updateData(data)
    }
    
    // MARK: - Fetch Single
    func get<T: Decodable>(
        _ type: T.Type,
        from path: String
    ) async throws -> T {
        try await db.document(path).getDocument(as: T.self)
    }
    
    // MARK: - Fetch Collection
    func getCollection<T: Decodable>(
        _ type: T.Type,
        from path: String,
        query: ((Query) -> Query)? = nil
    ) async throws -> [T] {
        
        var ref: Query = db.collection(path)
        if let query = query {
            ref = query(ref)
        }
        
        let snapshot = try await ref.getDocuments()
        return snapshot.documents.compactMap {
            try? $0.data(as: T.self)
        }
    }
    
    // MARK: - Add Document
    func add<T: Encodable>(
        _ data: T,
        to path: String
    ) async throws -> String {
        let ref = try await db.collection(path).addDocument(from: data)
        return ref.documentID
    }
    
}
