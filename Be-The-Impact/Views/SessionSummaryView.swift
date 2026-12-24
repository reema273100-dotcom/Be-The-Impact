//
//  SessionSummaryView.swift
//
//
//  Created by Lujain on 13/07/1448 AH.
//

import SwiftUI

struct SessionSummaryView: View {
    
    @State private var viewModel = SessionSummaryViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 48))
                    .foregroundStyle(.green)
                    .padding(.bottom, 8)
                
                Text("Great work!")
                    .font(.system(size: 26))
                    .fontWeight(.black)
                
                Text("Kata session complete")
                    .foregroundStyle(Color(red: 161/255, green: 161/255, blue: 166/255))
                    .font(.system(size: 14))
                
                // MARK: - Session Summary
                
                Text("Session summary")
                    .font(.system(size: 17))
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 16)
                    .padding(.bottom, 4)
                
                HStack {
                    
                    VStack {
                        Text("\(viewModel.summary.movements)")
                            .font(.system(size: 26))
                            .fontWeight(.black)
                        
                        Text("Movements")
                            .font(.system(size: 12))
                            .foregroundStyle(
                                Color(red: 161/255, green: 161/255, blue: 166/255)
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 76)
                    .background(Color(red: 28/255, green: 28/255, blue: 30/255))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    VStack {
                        Text("\(viewModel.summary.repetitions)")
                            .font(.system(size: 26))
                            .fontWeight(.black)
                        
                        Text("Repetitions")
                            .font(.system(size: 12))
                            .foregroundStyle(
                                Color(red: 161/255, green: 161/255, blue: 166/255)
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 76)
                    .background(Color(red: 28/255, green: 28/255, blue: 30/255))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    VStack {
                        Text("\(viewModel.summary.corrections)")
                            .font(.system(size: 26))
                            .fontWeight(.black)
                        
                        Text("Corrections")
                            .font(.system(size: 12))
                            .foregroundStyle(
                                Color(red: 161/255, green: 161/255, blue: 166/255)
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 76)
                    .background(Color(red: 28/255, green: 28/255, blue: 30/255))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                // MARK: - Focus for Next Time
                
                VStack(alignment: .leading, spacing: 10) {
                    
                    Text("Focus for next time")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(viewModel.summary.focusPoints.joined(separator: "\n"))
                        .multilineTextAlignment(.leading)
                        .lineSpacing(4)
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Divider()
                        .padding(.vertical, 2)
                    
                    NavigationLink {
                        feedbackView()
                    } label: {
                        
                        HStack {
                            Text("View feedback")
                                .font(.system(size: 15, weight: .semibold))
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                        .foregroundStyle(.primary)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 28/255, green: 28/255, blue: 30/255))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // MARK: - Session Saved
                
                HStack {
                    Image(systemName: "checkmark.circle")
                    
                    Text("Session saved")
                }
                .foregroundStyle(Color(red: 161/255, green: 161/255, blue: 166/255))
                .font(.system(size: 13))
                .padding(.top, 8)
                
                Spacer()
                
                // MARK: - Buttons
                
                Button("Done") {
                    
                }
                .foregroundColor(.black)
                .bold()
                .frame(width: 353, height: 54)
                .background(Color(red: 1, green: 212/255, blue: 0))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                Button("Practise again") {
                    
                }
                .foregroundColor(.white)
                .bold()
                .frame(width: 353, height: 54)
                .background(Color(red: 44/255, green: 44/255, blue: 46/255))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 12)
            .background(
                Color(red: 16/255, green: 17/255, blue: 19/255)
                    .ignoresSafeArea()
            )
        }
    }
}
// MARK: - Preview

#Preview {
    SessionSummaryView()
        .preferredColorScheme(.dark)
}
