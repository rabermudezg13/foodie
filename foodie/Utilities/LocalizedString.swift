//
//  LocalizedString.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation

extension String {
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    func localized(with arguments: CVarArg...) -> String {
        return String(format: self.localized, arguments: arguments)
    }
}


