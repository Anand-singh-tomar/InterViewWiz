//
//  UDHelper.swift
//  IntervieWiz
//
//  Created by Anand Singh on 16/11/25.
//

import Foundation
struct UDHelper {

    static func save(_ value: Any, forKey key: String) {
        UserDefaults.standard.set(value, forKey: key)
        UserDefaults.standard.synchronize()
    }

    static func getValue(forKey key: String) -> Any? {
        return UserDefaults.standard.value(forKey: key)
    }

    static func removeValue(forKey key: String) {
        UserDefaults.standard.removeObject(forKey: key)
    }

    static func clearAll() {
        if let bundle = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundle)
        }
    }
}
