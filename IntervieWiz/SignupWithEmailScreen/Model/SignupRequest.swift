//
//  SignupRequest.swift
//  IntervieWiz
//
//  Created by Anand Singh on 16/11/25.
//

import Foundation
struct SignUpRequest: Codable {
    let fullName: String
    let email: String
    let password: String
}
