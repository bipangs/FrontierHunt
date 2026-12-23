//
//  ContentView.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 19/12/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [
        SortDescriptor(\Job.stageRaw, order: .reverse),
        SortDescriptor(\Job.updatedAt, order: .reverse)
    ])
    
    private var jobs: [Job]
    @State var showingAdd = false
    
    var body: some View {
        NavigationStack{
            List{
                ForEach(jobs){
                    job in
                    NavigationLink(value: job){
                        JobCard(job: job)
                    }
                }.onDelete(perform: delete)
            }.listStyle(.plain).navigationTitle("Frontier Hunt").navigationDestination(for: Job.self){ job in JobDetailsView(job: job)
            }.toolbar{
                Button("Add", systemImage: "plus"){
                    showingAdd=true
                }.sheet(isPresented: $showingAdd){AddJobView()}
            }.overlay{
                if jobs.isEmpty{
                    ContentUnavailableView("No hunts yet", systemImage: "binoculars", description: Text("Tap + to add your first job."))
                }
            }
        }
    }
    
    private func delete(at offsets: IndexSet){
        for index in offsets{
            context.delete(jobs[index])
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Job.self, inMemory: true)
}
