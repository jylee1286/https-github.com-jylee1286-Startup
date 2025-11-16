//
//  ProfileView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

struct ProfileView: View {
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Profile")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.appDeepGreen)

                Text("Your personal space")
                    .font(.subheadline)
                    .foregroundColor(.appEarthBrown)

                Spacer()
            }
            .padding()
        }
    }
}

#Preview {
    ProfileView()
}
