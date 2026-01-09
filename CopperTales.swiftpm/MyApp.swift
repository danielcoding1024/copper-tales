import SwiftUI
import SwiftData

@main
struct ChopperTalesApp: App {
    var placementSettings = CTPlacementSettings()
    
    init() {
        checkAndInitAchievements()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .environment(placementSettings)
        .modelContainer(for: CTAchievementModel.self)
    }
}

extension ChopperTalesApp {
    private func checkAndInitAchievements() {
        guard let modelContainer = try? ModelContainer(for: CTAchievementModel.self) else {
            return
        }
        
        let modelContext = modelContainer.mainContext
        
        do {
            let achievementCount = try modelContext.fetchCount(
                FetchDescriptor<CTAchievementModel>()
            )
            
            if achievementCount == 0 {
                seedAchievements(using: modelContext)
                
                Logger.log("Do not have achievement records. Prepare seeding...")
            }
            //      else {
            //        // Fetch and delete all existing records
            //        let achievements = try modelContext.fetch(FetchDescriptor<CTAchievementModel>())
            //        for achievement in achievements {
            //          Logger.log("Deleted all existing achievement records.")
            //          modelContext.delete(achievement)
            //        }
            //        try modelContext.save()
            //        
            //        Logger.log("Do not have achievement records. Prepare seeding...")
            //        seedAchievements(using: modelContext)
            //      }
        }
        catch {
            Logger.log("Error founded while checking and initializing achievement records.")
            print(error.localizedDescription)
        }
        
    }
    
    private func seedAchievements(using context: ModelContext) {
        let chunxi = CTAchievementModel(
            image: "ChunXiAchievement",
            title: "Master of Masquerade",
            content: "Switch all three opera face masks on ChunXi Grand Stage in the AR game.",
            isFinished: false,
            finishedAt: Date()
        )
        
        let yaohua = CTAchievementModel(
            image: "YaoHuaAchievement",
            title: "Bottoms Up Buff",
            content: "Make a cup of SiGuaSi and place it into your camera in the AR game.",
            isFinished: false,
            finishedAt: Date()
        )
        
        do {
            context.insert(yaohua)
            context.insert(chunxi)
            try context.save()
            Logger.log("Finish seeding achievement records.")
        }
        catch {
            Logger.log("Error founded while saving initial achievement records.")
            Logger.log(error.localizedDescription)
        }
    }
}
