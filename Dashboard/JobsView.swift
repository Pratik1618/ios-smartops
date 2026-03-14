//
//  JobsView.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 08/11/23.
//

import Foundation
import SwiftUI

struct JobsView: View {
    
    @State var pendingTasks: [SingleTask] = []
    @State var pendingTasksLoaded = false
    @State var pendingTasksTotal = 0
    
    @State var missedTasks: [SingleTask] = []
    @State var missedTasksLoaded = false
    @State var missedTasksTotal = 0
    
    @State var completedTasks: [SingleTask] = []
    @State var completedTasksLoaded = false
    @State var completedTasksTotal = 0
    
    @State var delayedTasks: [SingleTask] = []
    @State var delayedTasksLoaded = false
    @State var delayedTasksTotal = 0
    
    var body: some View {
        if #available(iOS 15.0, *) {
            TabView {
                PendingTasksView(tasks: pendingTasks)
                    .tabItem {
                        Label("Todo", systemImage: "tray.and.arrow.down.fill")
                    }
                    .badge(pendingTasksTotal)
                
                MissedTasksView(tasks: missedTasks)
                    .tabItem {
                        Label("Missed", systemImage: "tray.and.arrow.down.fill")
                    }
                    .badge(missedTasksTotal)
                
                CompletedTasksView(tasks: completedTasks)
                    .tabItem {
                        Label("Finish", systemImage: "tray.and.arrow.down.fill")
                    }
                    .badge(completedTasksTotal)
                
                
                DelayedTasksView(tasks: delayedTasks)
                    .tabItem {
                        Label("Delay", systemImage: "tray.and.arrow.down.fill")
                    }
                    .badge(delayedTasksTotal)
            }
            .onAppear() {
                Task {
                    await fetchTasks(action:TaskActions.PENDING)
                    await fetchTasks(action:TaskActions.MISSING)
                    await fetchTasks(action:TaskActions.COMPLETED)
                    await fetchTasks(action:TaskActions.DELAYED)
                    
                }
            }
        }
        
        
    }
    
    func fetchTasks(action: String) async {
        let siteId = Globals.getSiteId()
        let token = Globals.getUserToken()

        if siteId.isEmpty {
            print("fetchTasks: no site selected (site_id is empty). Select a site in Dashboard first.")
            return
        }

        guard let url = URL(string: Globals.API_URL) else {
            print("fetchTasks: invalid API URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = GenericTasksRequests(
            site_id: siteId,
            user_token: token,
            action: action
        )
        
        guard let encoded = try? JSONEncoder().encode(body) else {
            print("fetchTasks: Failed to encode tasks request")
            return
        }

        do {
            let (data, _) = try await URLSession.shared.upload(for: request , from: encoded)
            if let responseString = String(data: data, encoding: .utf8) {
                print("fetchTasks(\(action)) response: \(responseString)")
            }

            let decoded = try JSONDecoder().decode(GenericTasksResponse.self, from: data)
            if decoded.status_code == 200 {
                switch action {
                case TaskActions.PENDING:
                    pendingTasks = decoded.tasks
                    pendingTasksTotal = decoded.total
                    pendingTasksLoaded = true
                case TaskActions.MISSING:
                    missedTasks = decoded.tasks
                    missedTasksTotal = decoded.total
                    missedTasksLoaded = true
                case TaskActions.COMPLETED:
                    completedTasks = decoded.tasks
                    completedTasksTotal = decoded.total
                    completedTasksLoaded = true
                case TaskActions.DELAYED:
                    delayedTasks = decoded.tasks
                    delayedTasksTotal = decoded.total
                    delayedTasksLoaded = true
                default:
                    break
                }
            } else {
                print("fetchTasks(\(action)): status_code=\(decoded.status_code) response_message=\(decoded.response_message)")
            }
        } catch {
            print("fetchTasks failed for action \(action): \(error)")
        }
    }
}

struct PendingTasksView: View {
    var tasks: [SingleTask] = []
    
    var body: some View {
        ScrollView {
            ForEach(tasks, id: \.task_id) { task in
                SingleTaskView(task: task)
            }
        }
    }
}

struct MissedTasksView: View {
    var tasks: [SingleTask] = []
    var body: some View {
        ScrollView {
            ForEach(tasks, id: \.task_id) { task in
                SingleTaskView(task: task)
            }
        }
    }
}

struct CompletedTasksView: View {
    var tasks: [SingleTask] = []
    var body: some View {
        ScrollView {
            ForEach(tasks, id: \.task_id) { task in
                SingleTaskView(task: task)
            }
        }
    }
}

struct DelayedTasksView: View {
    var tasks: [SingleTask] = []
    var body: some View {
        ScrollView {
            ForEach(tasks, id: \.task_id) { task in
                SingleTaskView(task: task)
            }
        }
    }
}

#Preview {
    JobsView()
}
