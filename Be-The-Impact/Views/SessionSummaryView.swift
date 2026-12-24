//
//  Summary.swift
//  
//
//  Created by Lujain on 13/07/1448 AH.
//

import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
        
        VStack(spacing: 10) {
        Image(systemName:"checkmark.circle")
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
        HStack{
            VStack{
                Text("21")
                    .font(.system(size: 26))
                       .fontWeight(.black)
                Text("Movements")
                    .font(.system(size: 12))
                    .foregroundStyle(
                        Color(red: 161/255, green: 161/255, blue: 166/255)
                    )
            }.frame(maxWidth: .infinity)
                .frame(height: 76)
                .background(Color(red: 28/255, green: 28/255, blue: 30/255))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            
            VStack{
                Text("2")
                    .font(.system(size: 26))
                       .fontWeight(.black)
                Text("Repetitions")
                    .font(.system(size: 12))
                    .foregroundStyle(
                        Color(red: 161/255, green: 161/255, blue: 166/255)
                    )
            }.frame(maxWidth: .infinity)
                .frame(height: 76)
                .background(Color(red: 28/255, green: 28/255, blue: 30/255))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            
            VStack{
                Text("6")
                    .font(.system(size: 26))
                       .fontWeight(.black)
                Text("Corrections")
                    .font(.system(size: 12))
                    .foregroundStyle(
                        Color(red: 161/255, green: 161/255, blue: 166/255)
                    )
            }.frame(maxWidth: .infinity)
                .frame(height: 76)
                .background(Color(red: 28/255, green: 28/255, blue: 30/255))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        
        VStack(alignment: .leading, spacing: 6) {
            Text("Focus for next time")
                .bold()
                .font(.system(size: 17))
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("""
                During stance one
                You stood correctly at the beginning,
                looked in the right direction.
                """)
                .multilineTextAlignment(.leading)
                .lineSpacing(4)
                .font(.system(size: 15))
                .foregroundStyle(.secondary)

//            Text("Front knee alignment")
//                .font(.system(size: 15))
//                .foregroundStyle(.secondary)
//            Divider()
//                .padding(.vertical, 4)
            HStack {
                Text("View feedback")
                    .font(.system(size: 15))
                    .fontWeight(.semibold)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 16))
            }
        }.padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(red: 28/255, green: 28/255, blue: 30/255))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        
        HStack{
            Image(systemName:"checkmark.circle")
            Text("Session saved")
        }.foregroundStyle(Color(red: 161/255, green: 161/255, blue: 166/255))
            .font(.system(size: 13))
            .padding(.top, 8)
        Spacer()

        
        
        // MARK: - Buttons
        //
        
        Button("Done"){
            
        }
        .foregroundColor(Color.black)
        .bold()
        .frame(width: 353,height: 54)
        .background(Color(red: 1, green: 212/255, blue: 0))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        
        Button("Practise again"){
            
        }.foregroundColor(Color.white)
            .bold()
        .frame(width: 353,height: 54)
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

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}

#Playground {
    _ = 1 + 2
}
