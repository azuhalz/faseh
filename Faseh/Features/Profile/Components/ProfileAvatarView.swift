//
//  ProfileAvatarView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 12/12/26.
//

import SwiftUI
import PhotosUI

struct ProfileAvatarView: View {

    let image: UIImage?

    @Binding var selectedPhoto: PhotosPickerItem?

    var body: some View {
        PhotosPicker(
            selection: $selectedPhoto,
            matching: .images
        ) {
            ZStack(alignment: .bottomTrailing) {
                avatarImage

                Image(systemName: "pencil")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color("PrimaryBlue"))
                    .clipShape(Circle())
                    .overlay {
                        Circle()
                            .stroke(Color.white, lineWidth: 3)
                    }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Change profile photo")
    }

    private var avatarImage: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Circle()
                    .fill(Color("LightBlue"))
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.system(size: 76))
                            .foregroundStyle(Color("PrimaryBlue"))
                    }
            }
        }
        .frame(width: 160, height: 160)
        .clipShape(Circle())
    }
}

#Preview {
    ProfileAvatarView(
        image: nil,
        selectedPhoto: .constant(nil)
    )
}

