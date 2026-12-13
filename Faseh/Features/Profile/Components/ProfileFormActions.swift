//
//  ProfileFormActions.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 13/12/26.
//

import SwiftUI

struct ProfileFormActions: View {
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.small) {
            AppButton(style: .outline, action: onCancel) {
                Text("Cancel")
            }

            AppButton(style: .primary, action: onSave) {
                Text("Save")
            }
        }
    }
}
