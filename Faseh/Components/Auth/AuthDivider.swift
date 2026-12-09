//
//  AuthDivider.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 10/12/26.
//

import SwiftUI

struct AuthDivider: View {
    var body: some View {
        HStack(spacing: AppSpacing.medium) {
            Rectangle()
                .fill(Color("LightBlue"))
                .frame(height: 1)

            Text("or")
                .font(AppTypography.body)
                .foregroundStyle(Color("SecondaryText"))

            Rectangle()
                .fill(Color("LightBlue"))
                .frame(height: 1)
        }
    }
}
