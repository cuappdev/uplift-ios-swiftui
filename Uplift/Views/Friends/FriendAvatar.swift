//
//  FriendAvatar.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/4/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Kingfisher
import SwiftUI

struct FriendAvatar: View {

    // MARK: - Properties

    let friend: Friend
    var size = Constants.Friends.avatarSize

    // MARK: - UI

    var body: some View {
        Group {
            if let imageURL = friend.imageURL {
                KFImage(imageURL)
                    .placeholder { loadingPlaceholder }
                    .fade(duration: Constants.Friends.avatarFadeDuration)
                    .resizable()
                    .scaledToFill()
            } else {
                Constants.Images.profileEmpty
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }

    // only shows while a photo loads, so people with one don't flash the default
    private var loadingPlaceholder: some View {
        Circle()
            .fill(Constants.Colors.gray02)
    }

}

#Preview {
    FriendAvatar(friend: Friend(id: "1", encodedImage: nil, name: "Angela Chiang", netId: "ac123"))
}
