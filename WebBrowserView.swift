//
//  WebBrowserView.swift
//  SmartOps
//
//  Created by I Smart Facitech PVT LTD on 30/10/23.
//


import Foundation
import WebKit
import SwiftUI

struct WebBrowserView: View {
    @Binding var url: String
    
    var body: some View {
        VStack {
            MyWebView(url: URL(string: url)!)
        }
    }
}

struct MyWebView: UIViewRepresentable {
    
    var url: URL
    
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    func makeUIView(context: Context) -> some WKWebView {
        return WKWebView()
    }
    
    func updateUIView(_ uiView: UIViewType, context: Context) {
        uiView.navigationDelegate = context.coordinator
        
        let request = URLRequest(url: url)
        uiView.load(request)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        let parent: MyWebView
        
        init(parent: MyWebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            
            if #available(iOS 14.5, *) {
                if navigationAction.shouldPerformDownload {
                    decisionHandler(.download)
                    print("downloading from nav action")
                } else {
                    decisionHandler(.allow)
                    print("allowing form nav action")
                }
            } else {
                print("download not supported")
            }
            
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if navigationResponse.canShowMIMEType {
                decisionHandler(.allow)
                print("allowing from nav response")
            } else {
                if #available(iOS 14.5, *) {
                    decisionHandler(.download)
                    print("downloading from nav response")
                } else {
                    print("download decision not supported")
                }
            }
        }
        
    }
}
