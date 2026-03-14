//
//  AssetView.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 30/10/23.
//

import Foundation
import SwiftUI

struct AssetsView: View {
    
    @State var assets: [Asset] = [Asset(id: 0, name: "loading", address: "loading", is_working: 0)]
    @State var assetsLoaded = false
    
    
    
    var body: some View {
        ScrollView {
            ForEach(0..<assets.count, id: \.self, content: { index in
                SingleAsset(asset: assets[index])
            })
        }
        .onAppear {
            Task {
                await fetchAssetLists()
            }
        }
    }
        	
    
    
    func fetchAssetLists() async {
        guard let url = URL(string: Globals.API_URL) else {
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body1 = SiteAssetRequest(site_id: Globals.getSiteId())
        guard let encoded = try? JSONEncoder().encode(body1) else {
            print("Failed to encode asset reqiest")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.upload(for: request , from: encoded)
            print(data)
            let decoded = try JSONDecoder().decode(SiteAssetsResponse.self, from: data)
            if (decoded.status_code == 200) {
                var customList = decoded.assets
                print(customList)
                assets = customList
                assetsLoaded.toggle()
            }
        } catch {
            print("assets fetching failed")
        }
    }
}

struct SingleAsset: View {
    
    var asset: Asset
    
    var body: some View {
        VStack(alignment: .leading, content: {
            Text(asset.name)
                .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
            Text(asset.address)
                .foregroundColor(.gray)
            if asset.is_working == 0 {
                Text("Is working: NO")
                    .foregroundColor(.red)
            } else {
                Text ("Is working: YES")
                    .foregroundColor(.green)
            }
        })
        .padding()
        .shadow(radius: /*@START_MENU_TOKEN@*/10/*@END_MENU_TOKEN@*/)
    }
}
struct SiteAssetRequest: Encodable {
    let site_id: String
    let action: String = "site_assets"
}

struct SiteAssetsResponse: Decodable {
    let assets: [Asset]
    let status_code: Int
    let response_message: String
}

struct Asset: Decodable {
    let id: Int
    let name: String
    let address: String
    let is_working: Int
}

#Preview {
    AssetsView()
}
