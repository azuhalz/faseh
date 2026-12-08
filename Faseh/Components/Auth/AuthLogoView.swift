//
//  AuthLogoView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct AuthLogoView: View {
    var body: some View {
        Image(systemName: "book")
            .font(.system(size: 104, weight: .regular))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(Color("PrimaryBlue"))
            .frame(height: 120)
            .accessibilityLabel("Faseh logo")
    }
}

#Preview {
    AuthLogoView()
}

