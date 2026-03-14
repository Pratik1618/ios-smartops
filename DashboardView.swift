//
//  DashboardView.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 30/10/23.
//

import Foundation
import CodeScanner
import SwiftUI
	
struct DashboardView : View {
    @State var showAssets = false
    @State var showJobs = false
    @State var showQRScan = false
    @State var showAlerts = false
    @State var showTaskVerify = false
    @State var showReports = false
    @State var sitePickerSelection = 0
    @State var sites: [Site] = [Site(id: 0, name: "None")]
    @State var sitesLoaded = false
    @State private var isLoggedIn = Globals.isLoggedIn()
    
    @State private var isShowingScanner = false
    @State private var scannedCode: String = ""
    
    @State var showAlert = false
    @State var alertMessage = "Some error occurred"
    @State var showChecklist = false
    
    var body: some View {
        if !isLoggedIn {
            ContentView()
        } else {
            NavigationView {
                
                ScrollView {
                    HStack {
                        Text("Hello " + Globals.getUserName())
                        Spacer()
                        
                        Button("Logout") {
                            Globals.resetData()
                            isLoggedIn = Globals.isLoggedIn()
                        }
                        .padding()
                        .background(Color.red)
                        .cornerRadius(10.0)
                        .foregroundColor(Color.white)
                        
                    }.padding()
                    
                    VStack(alignment: .leading) {
                        Text("Select a site")
                        Picker("Select site", selection: $sitePickerSelection) {
                            ForEach(0..<sites.count, id: \.self, content: { index in // <2>
                                Text(sites[index].name).tag(sites[index].id) // <3>
                            })
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .border(Color.blue)
                        .onAppear() {
                            Task {
                                await fetchSitesFromServer()
                            }
                        }
                        .onChange(of: sitePickerSelection) { _ in
                            print(sitePickerSelection)
                            Globals.saveData(key: Globals.SITE_ID_KEY, value: sitePickerSelection.description)
                            print("Site id: " + Globals.getSiteId())
                        }
                        
                    }.padding()
                    
                    Text("").padding()
                    HStack() {
                        Spacer()
                        
                        /**
                         Button(action: {
                         showAssets = true
                         }, label: {
                         DashboardNavigationLabel(navImageName: "assets", navTitle: "Assets")
                         }).sheet(isPresented: $showAssets, content: {
                         AssetsView()
                         })
                         **/
                        
                        NavigationLink {
                            AssetsView()
                        } label: {
                            DashboardNavigationLabel(navImageName: "assets", navTitle: "Assets")
                        }
                        
                        Spacer()
                        
                        
                        
                        NavigationLink {
                            JobsView()
                        } label: {
                            DashboardNavigationLabel(navImageName: "jobs", navTitle: "Jobs")
                        }
                        
                        Spacer()
                        
                        /**/
                        Button(action: {
                            showQRScan = true
                            isShowingScanner = true
                        }, label: {
                            DashboardNavigationLabel(navImageName: "qr_scan", navTitle: "QR Scan")
                        }).sheet(isPresented: $isShowingScanner, content: {
                            CodeScannerView(codeTypes: [.qr], simulatedData: "2|1|17", completion: handleScan)
                        })
                        /**/
                        
                        Spacer()
                    }
                    
                    Text("").padding()
                    
                    HStack() {
                        Spacer()
                        
                        NavigationLink {
                            AlertsView()
                        } label: {
                            DashboardNavigationLabel(navImageName: "alert", navTitle: "Alerts")
                        }
                        
                        Spacer()
                        
                        
                        NavigationLink {
                            TaskVerifyView()
                        } label: {
                            DashboardNavigationLabel(navImageName: "verify", navTitle: "Task verify")
                        }
                        
                        Spacer()
                        
                        NavigationLink {
                            WebBrowserView(url: .constant(Globals.getReportUrl()))
                        } label: {
                            DashboardNavigationLabel(navImageName: "report", navTitle: "Reports")
                        }
                        
                        
                        Spacer()
                    }
                    
                    Spacer()
                    Spacer()
                    NavigationLink(destination: ChecklistView(url: createUrlString(qrCode: scannedCode, taskId: "", isDelayed: "")), isActive: $showChecklist) { EmptyView() }
                }
                
                /**
                NavigationLink(destination:
                                ScrollView {
                    WebBrowserView(url: .constant(createUrlString(qrCode: scannedCode, taskId: "", isDelayed: "")))
                }
                 
                               
                               , isActive: $showChecklist, label: <#T##() -> View#>)
                 
                 **/
                
                 
            }
            .alert("Notification", isPresented: $showAlert) {
                // button
            } message: {
                Text(alertMessage)
            }
            .sheet(isPresented: $showChecklist, content: {
                WebBrowserView(url: .constant(createUrlString(qrCode: scannedCode, taskId: "", isDelayed: "")))
            })
        }
    }
    
    func handleScan(result: Result<ScanResult, ScanError>) {
        
        switch result {
        case .success(let result):
            scannedCode = result.string
            print("Qr code:  \(scannedCode)")
            showChecklist = true
            
        case .failure(let error):
            print("Scanning failed: \(error.localizedDescription)")
            alertMessage = "Invalid QR Code"
            showAlert = true
        }
        
        isShowingScanner = false
        showQRScan = false
        
    }
    
    func createUrlString(qrCode: String, taskId: String, isDelayed: String) -> String {
        let userToken = Globals.getUserToken()
        let url = Globals.WEB_URL + "checklist2.php?user_token=" + userToken + "&qrcode=" + qrCode + "&task_id=" + taskId + "&is_delayed=" + isDelayed;
        
        return url
    }
    
    func fetchSitesFromServer() async {
        guard let url = URL(string: Globals.API_URL) else {
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        
        
        let body1 = GetSite(user_token: Globals.getUserToken(), action: "user_sites")
        //request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
        //let encoded_data = try? JSONSerialization.data(withJSONObject: body, options: [])
        
        guard let encoded = try? JSONEncoder().encode(body1) else {
            print("Failed to encode sites request")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.upload(for: request , from: encoded)
            print(data)
            let decoded = try JSONDecoder().decode(GetSiteResponse.self, from: data)
            if (decoded.status_code == 200) {
                var customList = decoded.sites
                customList.insert(Site(id: 0, name: "None"), at:0)
                sites = customList
                if Globals.getSiteId().isEmpty {
                    if sites.count > 1 {
                        // Default to first loaded site (after None)
                        sitePickerSelection = sites[1].id
                        Globals.saveData(key: Globals.SITE_ID_KEY, value: String(sites[1].id))
                    } else {
                        sitePickerSelection = 0
                        Globals.saveData(key: Globals.SITE_ID_KEY, value: "0")
                    }
                } else {
                    if let currentSiteId = Int(Globals.getSiteId()) {
                        sitePickerSelection = currentSiteId
                    }
                }
                print(sites)
                sitesLoaded.toggle()
            }
        } catch {
            print("site fetching failed")
        }
    }
}

struct TempView: View {
    var body: some View {
            Text("QR Scanning...")
    }
}

struct DashboardNavigationLabel: View {
    var navImageName: String
    var navTitle: String
    var body: some View {
       
        
        VStack {
            Image(navImageName)
                .resizable(resizingMode: .stretch)
                .aspectRatio(contentMode: .fit)
                .padding()
            Text(navTitle)
                .foregroundColor(.red)
        }
    }
}

struct GetSite: Encodable {
    let user_token: String
    let action: String
}

struct Site: Decodable {
    let id: Int
    let name: String
}

struct GetSiteResponse: Decodable {
    let sites: [Site]
    let status_code: Int
    let response_message: String
}

struct ChecklistView: View {
    var url = ""
    var body: some View {
        WebBrowserView(url: .constant(url))
    }
}
#Preview {
    DashboardView()
}
