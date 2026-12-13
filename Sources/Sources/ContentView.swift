import SwiftUI
import SpriteKit

struct ContentView: View {
    @StateObject private var ctrl = Cat3DController()
    @State private var catIndex = 0
    @State private var unlockedIds: Set<Int> = [0]
    @State private var coins: Int = 50
    @State private var hunger: Float = 0.70
    @State private var loveMap: [Int: Int] = [0: 0]
    
    @State private var theme: RoomTheme = .cozyRoom
    @State private var pose: CatPose = .sitting
    @State private var savedPoseBeforeLaser: CatPose? = nil
    @State private var mode: InteractionMode = .pet
    @State private var isPurring = false
    
    let incomeTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    var currentCat: CatBreed { allCats[catIndex] }
    var currentLove: Int { loveMap[catIndex] ?? 0 }
    var isHungry: Bool { hunger <= 0.15 }
    
    var totalIncome: Int {
        let base = allCats.filter { unlockedIds.contains($0.id) }.reduce(0) { $0 + $1.incomePerSec }
        return isHungry ? max(1, Int(Double(base) * 0.1)) : base
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                SpriteView(scene: ctrl.scene)
                    .ignoresSafeArea()
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { val in
                                switch mode {
                                case .pet:
                                    let purring = ctrl.petCat(dx: val.translation.width, dy: val.translation.height)
                                    isPurring = purring && !isHungry
                                    if isPurring {
                                        loveMap[catIndex] = min(currentCat.maxLove, currentLove + 1)
                                    }
                                case .laser:
                                    if pose == .sleeping || pose == .lying {
                                        savedPoseBeforeLaser = pose
                                        pose = .sitting
                                        ctrl.loadCat(currentCat, pose: .sitting)
                                    }
                                    ctrl.moveLaser(at: val.location, in: geo.size)
                                    if !isHungry {
                                        loveMap[catIndex] = min(currentCat.maxLove, currentLove + 1)
                                    }
                                case .rotate:
                                    ctrl.rotateCat(by: Float(val.translation.width))
                                }
                            }
                            .onEnded { _ in
                                isPurring = false
                                if mode == .laser {
                                    ctrl.pounceAtLaser()
                                    if !isHungry {
                                        loveMap[catIndex] = min(currentCat.maxLove, currentLove + 12)
                                    }
                                    if let restorePose = savedPoseBeforeLaser {
                                        savedPoseBeforeLaser = nil
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                                            if mode == .laser {
                                                pose = restorePose
                                                ctrl.loadCat(currentCat, pose: restorePose)
                                            }
                                        }
                                    }
                                } else {
                                    ctrl.stopAction()
                                }
                            }
                    )
                    .onAppear {
                        ctrl.setTheme(theme)
                        ctrl.loadCat(currentCat, pose: pose)
                        ctrl.updateBowl(hungerRatio: hunger)
                        ctrl.setHungry(isHungry)
                    }
                    .onReceive(incomeTimer) { _ in
                        coins += totalIncome
                        hunger = max(0.0, hunger - 0.005)
                        ctrl.updateBowl(hungerRatio: hunger)
                        ctrl.setHungry(isHungry)
                    }
                VStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("\(coins) (+\(totalIncome)/с)", systemImage: "fish.circle.fill")
                                .font(.subheadline).fontWeight(.heavy)
                                .foregroundColor(isHungry ? .red : .orange)
                            Spacer()
                            Picker("Фон", selection: $theme) {
                                ForEach(RoomTheme.allCases) { t in Text(t.rawValue).tag(t) }
                            }
                            .pickerStyle(.menu)
                            .onChange(of: theme) { ctrl.setTheme($0) }
                        }
                        
                        HStack {
                            Text(currentCat.name).font(.headline).fontWeight(.heavy)
                            Spacer()
                            if isHungry {
                                Text("ДЕБАФФ: Голоден! (-90% дохода)")
                                    .font(.caption2).fontWeight(.bold).foregroundColor(.red)
                            } else if isPurring {
                                Text("Муррр... 💕").font(.caption).fontWeight(.bold).foregroundColor(.pink)
                            }
                        }
                        
                        HStack(spacing: 6) {
                            Text("Сытость:").font(.caption2).foregroundColor(.secondary)
                            ProgressView(value: Double(hunger), total: 1.0)
                                .tint(isHungry ? .red : .green)
                        }
                        
                        HStack(spacing: 6) {
                            Text("Доверие:").font(.caption2).foregroundColor(.secondary)
                            ProgressView(value: Double(currentLove), total: Double(currentCat.maxLove)).tint(.pink)
                            Text("\(currentLove)/\(currentCat.maxLove)").font(.caption2).fontWeight(.bold)
                        }
                    }
                    .padding(12).background(.ultraThinMaterial).cornerRadius(18).padding(.horizontal)
                    
                    Spacer()
                    
                    VStack(spacing: 8) {
                        Picker("Поза", selection: $pose) {
                            ForEach(CatPose.allCases) { p in Text(p.rawValue).tag(p) }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: pose) {
                            savedPoseBeforeLaser = nil
                            ctrl.loadCat(currentCat, pose: $0)
                        }
                        
                        Picker("Режим", selection: $mode) {
                            ForEach(InteractionMode.allCases) { m in Text(m.rawValue).tag(m) }
                        }
                        .pickerStyle(.segmented)
                        
                        let baseIncome = allCats.filter { unlockedIds.contains($0.id) }.reduce(0) { $0 + $1.incomePerSec }
                        let foodCost = max(15, baseIncome * 3)
                        Button(action: {
                            if coins >= foodCost {
                                coins -= foodCost
                                hunger = min(1.0, hunger + 0.45)
                                ctrl.setHungry(isHungry)
                                ctrl.feedCat(hungerRatio: hunger)
                            }
                        }) {
                            Label("Насыпать корм (\(foodCost) монет)", systemImage: "bag.fill")
                                .font(.subheadline).fontWeight(.bold).frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(coins >= foodCost ? Color.orange : Color.gray.opacity(0.4))
                                .foregroundColor(.white).cornerRadius(12)
                        }
                        .disabled(coins < foodCost)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(allCats) { cat in
                                    let isUnlocked = unlockedIds.contains(cat.id)
                                    let prevLoveOk = cat.id == 0 || (loveMap[cat.id - 1] ?? 0) >= (allCats[cat.id - 1].maxLove / 2)
                                    let canBuy = !isUnlocked && coins >= cat.cost && prevLoveOk
                                    
                                    Button(action: {
                                        if isUnlocked {
                                            catIndex = cat.id
                                            savedPoseBeforeLaser = nil
                                            ctrl.loadCat(cat, pose: pose)
                                        } else if canBuy {
                                            coins -= cat.cost
                                            unlockedIds.insert(cat.id)
                                            catIndex = cat.id
                                            loveMap[cat.id] = 0
                                            savedPoseBeforeLaser = nil
                                            ctrl.loadCat(cat, pose: pose)
                                        }
                                    }) {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(cat.name).font(.caption2).fontWeight(.bold)
                                            if isUnlocked {
                                                Text("+\(cat.incomePerSec) монет/с").font(.system(size: 10)).foregroundColor(.green)
                                            } else if !prevLoveOk {
                                                Text("Нужно 50% доверия пред.").font(.system(size: 10)).foregroundColor(.orange)
                                            } else {
                                                Text("Купить: \(cat.cost) 🐟").font(.system(size: 10)).foregroundColor(canBuy ? .yellow : .gray)
                                            }
                                        }
                                        .padding(.horizontal, 10).padding(.vertical, 7)
                                        .background(catIndex == cat.id ? Color.pink : Color.secondary.opacity(0.18))
                                        .foregroundColor(catIndex == cat.id ? .white : .primary)
                                        .cornerRadius(10)
                                    }
                                }
                            }
                        }
                    }
                    .padding(12).background(.ultraThinMaterial).cornerRadius(20).padding(.horizontal).padding(.bottom, 6)
                }
            }
        }
    }
}
