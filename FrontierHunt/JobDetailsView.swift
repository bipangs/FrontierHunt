//
//  JobDetailsView.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 21/12/26.
//

import SwiftUI
import SwiftData

struct JobDetailsView: View {
    @Bindable var job: Job
    @State private var hardSkillsText = ""
    @State private var softSkillsText = ""
    
    
    var body: some View {
        Form{
            Section("Job"){
                TextField("Role", text: $job.role)
                TextField("Company", text: $job.company)
                TextField("Link", text: $job.link).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                if let url = URL(string: job.link), url.scheme != nil{
                    Link("Open Job Page", destination: url)
                }
            }
            
            Section("Requirements"){
                TextField("Hard Skills, separated by commas", text: $hardSkillsText, axis: .vertical)
                TextField("Soft Skills, separated by commas", text: $softSkillsText, axis: .vertical)
                TextField("Minimum Years of Experience", value: $job.minYearsExperience, format: .number).keyboardType(.numberPad)
                TextField("Process Notes", text: $job.processNotes, axis: .vertical)
            }
            
            Section("CV"){
                TextField("Which CV did you send?", text: $job.cvUsed)
            }
            
            Section("Stage"){
                Menu{
                    ForEach(Stage.allCases){
                        stage in Button(stage.title, systemImage: stage.symbol){
                            job.move(to: stage)
                        }.disabled(stage == job.stage)
                    }
                } label: {
                    Label(job.stage.title, systemImage: job.stage.symbol)
                }
            }
            
            Section("Progress"){
                if job.sortedSteps.isEmpty{
                    Text("No progress yet").foregroundStyle(.secondary)
                }
                ForEach(job.sortedSteps){
                    step in
                    HStack{
                        Label(step.stage.title, systemImage: step.stage.symbol)
                        Spacer()
                        Text(step.date, style: .date).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle(job.role.isEmpty ? job.company:job.role)
        .navigationBarTitleDisplayMode(.inline).onAppear{
            hardSkillsText = job.hardSkills.joined(separator: ",")
            softSkillsText = job.softSkills.joined(separator: ",")
        }.onChange(of: hardSkillsText){_, newValue in job.hardSkills = newValue.commaSeparatedList
        }.onChange(of: softSkillsText){_, newValue in job.softSkills = newValue.commaSeparatedList
        }
        
    }
}

#Preview{
    NavigationStack{
        JobDetailsView(job: Job(company: "BCA", role: "iOS Engineer")).modelContainer(for: Job.self, inMemory: true)
    }
}

