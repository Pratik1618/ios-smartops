//
//  AlertsView.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 08/11/23.
//

import Foundation
import SwiftUI

struct AlertsView: View {
    @State var alertTasks: [SingleTask] = []
    @State var alertTasksLoaded = false
    @State var alertTasksTotal = 0
    
    var body: some View {
        ZStack {
            if alertTasksTotal > 0 {
                ScrollView {
                    ForEach(0..<alertTasks.count, id: \.self, content: { index in
                        SingleTaskView(task: alertTasks[index])
                    })
                }
            } else {
                Text("No Alerts found")
            }
        }
        .onAppear() {
            Task {
                await fetchTasks(action: TaskActions.ALERTS)
            }
        }
    }
        
    
    func fetchTasks(action: String) async {
        guard let url = URL(string: Globals.API_URL) else {
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = GenericTasksRequests(
            site_id: Globals.getSiteId(),
            user_token: Globals.getUserToken(),
            action: action
        )
        
        guard let encoded = try? JSONEncoder().encode(body) else {
            print("Failed to encode alert request")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.upload(for: request , from: encoded)
            print(data)
            let decoded = try JSONDecoder().decode(GenericTasksResponse.self, from: data)
            if (decoded.status_code == 200) {
                if(action == TaskActions.ALERTS) {
                    alertTasks = decoded.tasks
                    alertTasksTotal = decoded.total
                    alertTasksLoaded.toggle()
                    
                }
                
            }
        } catch {
            print("alerts fetching failed")
        }
    }
}
