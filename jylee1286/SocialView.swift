//
//  SocialView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

struct SocialView: View {
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Social")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.appDeepGreen)

                Text("Connect with your community")
                    .font(.subheadline)
                    .foregroundColor(.appEarthBrown)

                Spacer()
            }
            .padding()
        }
    }
}

#Preview {
    SocialView()
}
