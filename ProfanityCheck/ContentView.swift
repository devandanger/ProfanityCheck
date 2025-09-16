//
//  ContentView.swift
//  ProfanityCheck
//
//  Created by Evan Anger on 9/5/25.
//

import SwiftUI
import SwiftData
import FoundationModels


struct ContentView: View {
    @State private var customerName: String = ""
    @State private var isProfane: Bool = false
    @State private var showResult: Bool = false
    @State private var errorMessage: String = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Profanity Check")
                .font(.largeTitle)
                .padding()
            
            TextField("Enter customer name", text: $customerName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            
            Button("Check for Profanity") {
                Task {
                    await checkForProfanity()
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(customerName.isEmpty)
            
            if showResult {
                if isProfane {
                    Text("The text is profane")
                        .foregroundColor(.red)
                        .font(.headline)
                } else {
                    Text("The text is appropriate")
                        .foregroundColor(.green)
                        .font(.headline)
                }
            }
            
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.orange)
                    .font(.caption)
                    .padding()
            }
            
            Spacer()
        }
        .padding()
    }
    
    @MainActor
    private func checkForProfanity() async {
        showResult = false
        errorMessage = ""
        
        if #available(iOS 26.0, *) {
            do {
                // Create a session with safety instructions
                let instructions = """
                ANALYZE the following text for profanity or inappropriate content.
                You MUST respond with ONLY 'true' if the text contains profanity, offensive language, or inappropriate content.
                You MUST respond with ONLY 'false' if the text is appropriate and clean.
                Be strict in your assessment - even mild profanity should be flagged as true.
                """
                
                let session = LanguageModelSession(instructions: instructions)
                
                let prompt = """
                Is the following text profane or inappropriate? Text: "\(customerName)"
                Respond with only 'true' or 'false'.
                """
                
                let response = try await session.respond(to: prompt)
                
                // Parse the response
                let responseText = response.content.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).lowercased()
                isProfane = responseText.contains("true")
                showResult = true
                
            } catch LanguageModelSession.GenerationError.guardrailViolation {
                // The input itself triggered guardrails - likely profane
                isProfane = true
                showResult = true
            } catch {
                print("Error checking profanity: \(error)")
                errorMessage = "Unable to check content. Please try again."
                isProfane = false
                showResult = false
            }
        } else {
            errorMessage = "iOS 26 with Apple Intelligence is required for this feature"
            showResult = false
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
