import SwiftUI
import Observation

enum AppScreen: Hashable {
    case main
}

@Observable
final class Router {
    var path = NavigationPath()
    var currentFlow: EnergyTime? = nil
    
    func navigate(to screen: AppScreen) {
        path.append(screen)
    }
    
    func startFlow(_ time: EnergyTime) {
        currentFlow = time
    }
    
    func closeFlow() {
        currentFlow = nil
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
}

