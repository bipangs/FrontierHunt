//
//  AddJobView.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 21/12/26.
//

import SwiftUI
import SwiftData
import VisionKit

struct AddJobView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    var provider: any JobDetailsProvider = LinkJobDetailsProvider()
    
    @State private var showingScanner = false
    @State private var link = ""
    @State private var company = ""
    @State private var role = ""
    @State private var stage:Stage = .notApplied
    @State private var hardSkills = ""
    @State private var softSkills = ""
    @State private var minYears: Int?
    @State private var ProcessNotes = ""
    
    @State private var isFetching = false
    @State private var message: String?
    
    
    var body: some View {
        NavigationStack{
            Form{
                Section("Link"){
                    TextField("Paste job link", text: $link)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    if DataScannerViewController.isSupported{
                        Button("Scan QR Code", systemImage: "qrcode.viewfinder"){
                            showingScanner=true
                        }
                    }
                    Button {
                        Task{await fetchDetails()}
                    } label: {
                        if isFetching {
                            HStack{
                                ProgressView()
                                Text("Fetching details...")
                            }
                        } else{
                            Label("Fetch details", systemImage: "sparkles")
                        }
                    }.disabled(link.isEmpty || isFetching)
                }
                Section("Job"){
                    TextField("Role", text: $role)
                    TextField("Company", text: $company)
                }
                
                Section("Requirements"){
                    TextField("Hard Skills, separated by commas", text: $hardSkills, axis: .vertical)
                    TextField("Soft Skills, separated by commas", text: $softSkills, axis: .vertical)
                    TextField("Minimum Years of Experience", value: $minYears, format: .number).keyboardType(.numberPad)
                    TextField("Process Notes", text: $ProcessNotes, axis: .vertical)
                }
                
                Section("Stage"){
                    Picker("Stage", selection: $stage){
                        ForEach(Stage.allCases){
                            stage in Label(
                                stage.title,
                                systemImage: stage.symbol
                            )
                            .tag(stage)
                        }
                    }
                }
            }.navigationTitle("New Job").navigationBarTitleDisplayMode(.inline).toolbar{
                ToolbarItem(placement: .cancellationAction){
                    Button("Cancel"){dismiss()}
                }
                ToolbarItem(placement: .confirmationAction){
                    Button("Save", action: save)
                        .disabled(role.isEmpty && company.isEmpty)
                }
            }.sheet(isPresented: $showingScanner){
                NavigationStack{
                    QRScannerView { code in
                        link = code
                        showingScanner = false
                        Task { await fetchDetails()}
                    }.ignoresSafeArea().navigationTitle("Scan QR Code").navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement: .cancellationAction){
                        Button("Cancel"){showingScanner = false}
                    }}
                }
            }
        }
    }
    
    private func fetchDetails() async {
        isFetching = true
        message = nil
        defer { isFetching = false }
        
        do{
            let details = try await provider.details(for: link)
            if let resolved = details.resolvedLink {link = resolved}
            if !details.role.isEmpty {role = details.role}
            if !details.company.isEmpty {company = details.company}
            if !details.hardSkills.isEmpty {hardSkills = details.hardSkills.joined(separator: ",")}
            if !details.softSkills.isEmpty {softSkills = details.softSkills.joined(separator: ",")}
            if let years = details.minYearsExperience {minYears = years}
            if !details.processNotes.isEmpty {
                ProcessNotes = details.processNotes
            }
            
            if details.linkType == .form {
                message = "Looks like a form. What role is this for?"
            }
        } catch {
            message = (error as? LocalizedError)?.errorDescription ??
            "Couldn't fetch the details. You can fill them in yourself."
        }
    }
    
    private func save(){
        let job = Job(company: company, role: role, link: link)
        job.hardSkills = hardSkills.commaSeparatedList
        job.softSkills = hardSkills.commaSeparatedList
        job.minYearsExperience = minYears
        job.processNotes = ProcessNotes
        context.insert(job)
        if stage != .notApplied{
            job.move(to: stage)
        }
        dismiss()
    }
}

private func list(from text: String)->[String]{
    text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces)
    }.filter{!$0.isEmpty}}

#Preview {
    AddJobView(provider: ManualJobDetailsProvider()).modelContainer(for: Job.self, inMemory: true)
}
