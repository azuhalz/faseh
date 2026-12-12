//
//  ProfileMenuRow.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 12/12/26.
//

import SwiftUI

struct ProfileMenuRow: View {

    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.large) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Color("PrimaryBlue"))
                    .frame(width: 32)

                Text(title)
                    .font(AppTypography.button)
                    .foregroundStyle(Color("DarkNavy"))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color("SecondaryText"))
            }
            .frame(height: 68)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack {
        ProfileMenuRow(
            title: "Personal Information",
            icon: "person.fill",
            action: {}
        )

        ProfileMenuRow(
            title: "Change Password",
            icon: "lock.fill",
            action: {}
        )
    }
    .padding()
}
