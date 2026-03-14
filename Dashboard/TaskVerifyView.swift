//
//  TaskVerifyView.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 08/11/23.
//

import Foundation
import SwiftUI

struct TaskVerifyView: View {
    @State var verifyTasks: [SingleTask] = []
    @State var verifyTasksLoaded = false
    @State var verifyTasksTotal = 0
    
    var body: some View {
        ZStack {
            if verifyTasksTotal > 0 {
                ScrollView {
                    ForEach(0..<verifyTasks.count, id: \.self, content: { index in
                        SingleTaskView(task: verifyTasks[index])
                    })
                }
            } else {
                Text("No Task found")
            }
        }
        .onAppear() {
            Task {
                await fetchTasks(action: TaskActions.VERIFY)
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
            print("Failed to encode verify task request")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.upload(for: request , from: encoded)
            print(data)
            let decoded = try JSONDecoder().decode(GenericTasksResponse.self, from: data)
            if (decoded.status_code == 200) {
                if(action == TaskActions.VERIFY) {
                    verifyTasks = decoded.tasks
                    verifyTasksTotal = decoded.total
                    verifyTasksLoaded.toggle()
                    
                }
                
            }
        } catch {
            print("task fetching failed")
        }
    }
}
