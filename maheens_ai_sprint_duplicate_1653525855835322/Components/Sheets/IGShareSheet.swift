//
//  IGShareSheet.swift
//  Project Dolly
//
//  Full-featured share sheet with search, contacts grid, and share actions
//

import SwiftUI

struct IGShareSheet: View {
    let contacts: [IGShareContact]
    let shareActions: [IGShareAction]
    @State private var isScrolling = false
    @State private var searchText = ""
    
    var filteredContacts: [IGShareContact] {
        if searchText.isEmpty {
            return contacts
        } else {
            return contacts.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16))
                
                TextField("Search", text: $searchText)
                    .font(.system(size: 16))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemGray5))
            .cornerRadius(100)
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 16)
            
            // Contacts list
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 20) {
                    ForEach(filteredContacts) { contact in
                        IGShareContactRow(contact: contact)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)
            
            // Bottom sharing actions
            VStack(spacing: 0) {
                // Divider above actions
                Rectangle()
                    .fill(Color.secondary.opacity(0.25))
                    .frame(height: 0.5)
                
                // Sharing actions
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 24) {
                        ForEach(shareActions) { action in
                            IGShareActionButton(action: action)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }
            }
            .background(Color(.systemBackground))
        }
        .background(Color(.systemBackground))
    }
}

struct IGShareContactRow: View {
    let contact: IGShareContact
    
    var body: some View {
        VStack(spacing: 8) {
            // Profile image
            BundleImage(name: contact.profileImageUrl)
                .scaledToFill()
                .frame(width: 80, height: 80)
                .clipShape(Circle())
            
            Text(contact.name)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 98, height: 102)
    }
}

struct IGShareActionButton: View {
    let action: IGShareAction
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color(.systemGray5))
                    .frame(width: 56, height: 56)
                
                IGIcon.icon(action.iconName, size: 20)
                    .foregroundColor(.primary)
            }
            
            Text(action.title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 60)
    }
}

