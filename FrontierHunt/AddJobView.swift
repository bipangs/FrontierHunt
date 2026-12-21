//
//  AddJobView.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 21/12/26.
//

import SwiftUI
import SwiftData

struct AddJobView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var link = ""
    @State private var company = ""
    @State private var role = ""
    @State private var stage:Stage = .notApplied
    
    var body: some View {
        NavigationStack{
            Form{
                Section("Link"){
                    TextField("Paste job link", text: $link).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                Section("Job"){
                    TextField("Role", text: $role)
                    TextField("Company", text: $company)
                }
                Section("Stage"){
                    Picker("Stage", selection: $stage){
                        ForEach(Stage.allCases){
                            stage in Label(stage.title, systemImage: stage.symbol).tag(stage)
                        }
                    }
                }
            }.navigationTitle("New Job").navigationBarTitleDisplayMode(.inline).toolbar{
                ToolbarItem(placement: .cancellationAction){
                    Button("Cancel"){dismiss()}
                }
                ToolbarItem(placement: .confirmationAction){
                    Button("Save", action: save).disabled(role.isEmpty && company.isEmpty)
                }
            }
        }
    }
    
    private func save(){
        let job = Job(company: company, role: role, link: link)
        context.insert(job)
        if stage != .notApplied{
            job.move(to: stage)
        }
        dismiss()
    }
}

#Preview {
    AddJobView()
}
