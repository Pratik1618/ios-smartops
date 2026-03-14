//
//  ContentView.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 28/10/23.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        if !Globals.isLoggedIn() {
            LoginView()
        } else {
            DashboardView()
        }
    }
}

#Preview {
    ContentView()
}
