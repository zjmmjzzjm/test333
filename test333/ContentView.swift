//
//  ContentView.swift
//  test333
//
//  Created by Ben on 2025/8/1.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            ThreeStagePullCalendar()
                .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

#Preview {
    ContentView()
}
