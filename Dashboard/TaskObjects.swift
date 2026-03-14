//
//  TaskObjects.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 08/11/23.
//

import Foundation
import SwiftUI

/*
 {"task_id":2477831,"asset_name":"Cabin -1","activity_name":"Cabin
 Checklist","start_date":"2023-11-08","group_name":"Housekeeper","timing":"02:00 -
 03:00","start_time":"02:00","end_time":"03:00","asset_address":"Prestige technology park III, 24th
 Floor","code":"2|1|17"
 */
class TaskActions {
    public static let PENDING = "pending_tasks"
    public static let MISSING = "missing_tasks"
    public static let COMPLETED = "completed_tasks"
    public static let DELAYED = "delayed_tasks"
    public static let ALERTS = "site_alerts"
    public static let VERIFY = "tasks_for_verification"
}

struct SingleTask: Decodable {
    let task_id: Int
    let asset_name: String
    let activity_name: String
    let start_date: String
    let group_name: String
    let timing: String
    let start_time: String
    let end_time: String
    let asset_address: String
    let code: String
}

/** pending tasks **/
struct GenericTasksRequests:Encodable {
    let site_id: String
    let user_token: String
    let action: String
}

struct GenericTasksResponse: Decodable {
    let tasks: [SingleTask]
    let status_code: Int
    let response_message: String
    let total: Int
}

struct SingleTaskView: View {
    var task: SingleTask
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26.0, style: .continuous)
                .fill(.white)
                .shadow(radius: /*@START_MENU_TOKEN@*/10/*@END_MENU_TOKEN@*/)
            VStack (alignment: .leading, content: {
                
                Text(task.start_date)
                    .opacity(/*@START_MENU_TOKEN@*/0.8/*@END_MENU_TOKEN@*/)
                    .padding(.bottom)
                
                Text(task.timing)
                    .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                    .padding(.bottom)
                
                Text(task.asset_name)
                    .foregroundColor(/*@START_MENU_TOKEN@*/.blue/*@END_MENU_TOKEN@*/)
                    .padding(.bottom)
                
                Text(task.asset_address)
                    .opacity(/*@START_MENU_TOKEN@*/0.8/*@END_MENU_TOKEN@*/)
                    .padding(.bottom)
                
                Text(task.group_name)
                    .opacity(/*@START_MENU_TOKEN@*/0.8/*@END_MENU_TOKEN@*/)
                
            })
            .padding()
            .shadow(radius: 10)
            .cornerRadius(16.0)
        }
    }
    
}
