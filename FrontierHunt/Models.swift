//
//  Models.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 20/12/26.
//

import Foundation
import SwiftData

enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1,0,0)
    static var models: [any PersistentModel.Type]{
        [Job.self, ProgressStep.self]
    }
}

extension SchemaV1 {
    
    @Model
    final class Job{
        var company: String = ""
        var role: String = ""
        var hardSkills: [String] = []
        var softSkills: [String] = []
        var minYearsExperience: Int? = nil
        var processNotes: String = ""
        var link: String = ""
        
        var cvUsed: String = ""
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        
        var stageRaw: Int = Stage.notApplied.rawValue
        var linkTypeRaw: String = LinkType.other.rawValue
        
        @Relationship(deleteRule: .cascade, inverse: \ProgressStep.job)
        var steps: [ProgressStep]? = []
        
        init(company: String="", role: String="", link: String="") {
            self.company = company
            self.role = role
            self.link = link
            self.linkTypeRaw = LinkType.detect(from: link).rawValue
        }
        
        var stage: Stage {
            get {Stage(rawValue: stageRaw) ?? .notApplied}
            set {stageRaw = newValue.rawValue}
        }
        var linkType: LinkType {
            get {LinkType(rawValue: linkTypeRaw) ?? .other}
            set {linkTypeRaw = newValue.rawValue}
        }
        var sortedSteps: [ProgressStep]{
            (steps ?? []).sorted {$0.date < $1.date}
        }
        
        func move(to newStage: Stage, on date: Date = .now, note:String = "", proof: Data? = nil) {
            stage = newStage
            updatedAt = date
            let step = ProgressStep(stage: newStage, date: date, note: note, proof: proof)
            if steps == nil { steps = [] }
            steps?.append(step)
        }
        
        func apply(_ details: JobDetails) {
            if !details.company.isEmpty {company = details.company}
            if !details.role.isEmpty { role  = details.role }
            if !details.hardSkills.isEmpty { hardSkills  = details.hardSkills }
            if !details.softSkills.isEmpty { softSkills  = details.softSkills }
            if let years = details.minYearsExperience { minYearsExperience = years}
            if !details.processNotes.isEmpty { processNotes  = details.processNotes }
            linkType = details.linkType
            updatedAt = .now
        }
    }
    
    @Model
    final class ProgressStep {
        var stageRaw: Int = Stage.applied.rawValue
        var date: Date = Date.now
        var note: String = ""
        
        @Attribute(.externalStorage)
        var proof: Data? = nil
        var job: Job?
        
        init(stage: Stage, date: Date, note: String, proof: Data? = nil) {
            self.stageRaw = stage.rawValue
            self.date = date
            self.note = note
            self.proof = proof
        }
        
        var stage: Stage{
            Stage(rawValue: stageRaw) ?? .applied
        }
    }
}

typealias Job = SchemaV2.Job
typealias ProgressStep = SchemaV2.ProgressStep
typealias CVProfile = SchemaV2.CVProfile
typealias CVEntry = SchemaV2.CVEntry

enum SchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2,0,0)
    static var models: [any PersistentModel.Type]{
        [Job.self, ProgressStep.self, CVProfile.self, CVEntry.self]
    }
}

extension SchemaV2 {
    @Model
    final class Job{
        var company: String = ""
        var role: String = ""
        var hardSkills: [String] = []
        var softSkills: [String] = []
        var minYearsExperience: Int? = nil
        var processNotes: String = ""
        var link: String = ""
        
        var cvUsed: String = ""
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        
        var stageRaw: Int = Stage.notApplied.rawValue
        var linkTypeRaw: String = LinkType.other.rawValue
        
        @Relationship(deleteRule: .cascade, inverse: \ProgressStep.job)
        var steps: [ProgressStep]? = []
        
        init(company: String="", role: String="", link: String="") {
            self.company = company
            self.role = role
            self.link = link
            self.linkTypeRaw = LinkType.detect(from: link).rawValue
        }
        
        var stage: Stage {
            get {Stage(rawValue: stageRaw) ?? .notApplied}
            set {stageRaw = newValue.rawValue}
        }
        var linkType: LinkType {
            get {LinkType(rawValue: linkTypeRaw) ?? .other}
            set {linkTypeRaw = newValue.rawValue}
        }
        var sortedSteps: [ProgressStep]{
            (steps ?? []).sorted {$0.date < $1.date}
        }
        
        func move(to newStage: Stage, on date: Date = .now, note:String = "", proof: Data? = nil) {
            stage = newStage
            updatedAt = date
            let step = ProgressStep(stage: newStage, date: date, note: note, proof: proof)
            if steps == nil { steps = [] }
            steps?.append(step)
        }
        
        func apply(_ details: JobDetails) {
            if !details.company.isEmpty {company = details.company}
            if !details.role.isEmpty { role  = details.role }
            if !details.hardSkills.isEmpty { hardSkills  = details.hardSkills }
            if !details.softSkills.isEmpty { softSkills  = details.softSkills }
            if let years = details.minYearsExperience { minYearsExperience = years}
            if !details.processNotes.isEmpty { processNotes  = details.processNotes }
            linkType = details.linkType
            updatedAt = .now
        }
    }
    
    @Model
    final class ProgressStep {
        var stageRaw: Int = Stage.applied.rawValue
        var date: Date = Date.now
        var note: String = ""
        
        @Attribute(.externalStorage)
        var proof: Data? = nil
        var job: Job?
        
        init(stage: Stage, date: Date, note: String, proof: Data? = nil) {
            self.stageRaw = stage.rawValue
            self.date = date
            self.note = note
            self.proof = proof
        }
        
        var stage: Stage{
            Stage(rawValue: stageRaw) ?? .applied
        }
    }
    
    @Model
    final class CVProfile{
        var fullName: String = ""
        var headline: String = ""
        var summary: String = ""
        var skills: [String] = []
        
        @Relationship(deleteRule: .cascade, inverse: \CVEntry.profile)
        var entries: [CVEntry]? = []
        
        init(fullName: String = "", headline: String = "", summary: String = "", skills: [String] = []) {
            self.fullName = fullName
            self.headline = headline
            self.summary = summary
            self.skills = skills
        }
    }
    
    @Model
    final class CVEntry{
        var kindRaw: String = CVEntryKind.experience.rawValue
        var title: String = ""
        var organization: String = ""
        var startDate: Date = Date.now
        var endDate: Date? = nil
        var bulletPoints: [String] = []
        var profile: CVProfile?
        
        init(kind: CVEntryKind, title: String, organization: String, startDate: Date, endDate: Date? = nil, bulletPoints: [String]) {
            self.kind = kind
            self.title = title
            self.organization = organization
            self.startDate = startDate
            self.endDate = endDate
            self.bulletPoints = bulletPoints
        }
        
        var kind: CVEntryKind{
            get {CVEntryKind(rawValue: kindRaw) ?? .experience}
            set {kindRaw = newValue.rawValue}
        }
    }
}


enum FrontierHuntMigrationPlan: SchemaMigrationPlan{
    static var schemas: [any VersionedSchema.Type] {[SchemaV1.self, SchemaV2.self]}
    static var stages: [MigrationStage] {[MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)]}
}
