//
//  JobCard.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 21/12/26.
//

import SwiftUI
import SwiftData

struct JobCard: View {
    let job:Job
    var body: some View {
        VStack(alignment: .leading, spacing: 4){
            Text(job.role).font(.headline)
            Text(job.company).font(.subheadline).foregroundStyle(.secondary)
            Label(job.stage.title, systemImage: job.stage.symbol).font(.caption).foregroundStyle(.tint).padding(.top, 4)
        }.padding(.vertical, 4)
    }
}

#Preview {
    let container = try! ModelContainer(for: Job.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let job = Job(company: "Bank Central Asia", role: "iOS Engineer")
    container.mainContext.insert(job)
    return JobCard(job: job).modelContainer(container)
}
