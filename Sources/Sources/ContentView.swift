import SwiftUI
import SceneKit

struct ContentView: View {
    @StateObject private var ctrl = Cat3DController()
    @State private var catIndex = 0
    @State private var unlockedIds: Set<Int> = [0]
    @State private var coins: Int = 50
    @State private var hunger: Float = 0.65
    @State private var loveMap: [Int: Int] = [0: 0]
    
    @State private var theme: RoomTheme = .cozyRoom
    @State private var pose: CatPose = .sitting
    @State private var mode: InteractionMode = .pet
    @State private var isPurring = false
    
    let incomeTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    var currentCat: CatBreed { allCats[catIndex] }
    var currentLove: Int { loveMap[catIndex] ?? 0 }
    var totalIncome: Int {
        allCats.filter { unlockedIds.contains($0.id) }.reduce(0) { $0 + $1.incomePerSec }
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                SceneView(scene: ctrl.scene, options: [.autoenablesDefaultLighting])
                    .ignoresSafeArea()
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { val in
                                switch mode {
                                case .pet:
                                    let purring = ctrl.petCat(dx: val.translation.width, dy: val.translation.height)
                                    isPurring = purring
                                    if purring && hunger > 0.1 {
                                        loveMap[catIndex] = min(currentCat.maxLove, currentLove + 1)
                                    }
                                case .laser:
                                    ctrl.moveLaser(at: val.location, in: geo.size)
                                    if hunger > 0.15 {
                                        loveMap[catIndex] = min(currentCat.maxLove, currentLove + 1)
                                    }
                                case .rotate:
                                    ctrl.rotateCat(by: Float(val.translation.width) * 0.002)
                                }
                            }
                            .onEnded { _ in
                                isPurring = false
                                if mode == .laser {
                                    ctrl.pounceAtLaser()
                                    loveMap[catIndex] = min(currentCat.maxLove, currentLove + 12)
                                } else {
                                    ctrl.stopAction()
                                }
                            }
                    )
                    .onAppear {
                        ctrl.setTheme(theme)
                        ctrl.loadCat(currentCat, pose: pose)
                        ctrl.updateBowl(hungerRatio: hunger)
                    }
                    .onReceive(incomeTimer) { _ in
                        let multiplier = hunger > 0.2 ? 1.0 : 0.25
                        coins += max(1, Int(Double(totalIncome) * multiplier))
                        hunger = max(0.0, hunger - 0.015)
                        ctrl.updateBowl(hungerRatio: hunger)
                    }


                VStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("\(coins) (+\(totalIncome)/с)", systemImage: "fish.circle.fill")
                                .font(.subheadline).fontWeight(.heavy).foregroundColor(.orange)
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
                            if isPurring {
                                Text("Муррр... 💕").font(.caption).fontWeight(.bold).foregroundColor(.pink)
                            }
                        }
                        
                        HStack(spacing: 6) {
                            Text("Сытость:").font(.caption2).foregroundColor(.secondary)
                            ProgressView(value: Double(hunger), total: 1.0).tint(.green)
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
                        .onChange(of: pose) { ctrl.loadCat(currentCat, pose: $0) }
                        
                        Picker("Режим", selection: $mode) {
                            ForEach(InteractionMode.allCases) { m in Text(m.rawValue).tag(m) }
                        }
                        .pickerStyle(.segmented)
                        
                        let foodCost = max(15, totalIncome * 3)
                        Button(action: {
                            if coins >= foodCost {
                                coins -= foodCost
                                hunger = min(1.0, hunger + 0.45)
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
                                            ctrl.loadCat(cat, pose: pose)
                                        } else if canBuy {
                                            coins -= cat.cost
                                            unlockedIds.insert(cat.id)
                                            catIndex = cat.id
                                            loveMap[cat.id] = 0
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


