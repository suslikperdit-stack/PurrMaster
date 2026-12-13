import SwiftUI
import SceneKit

struct ContentView: View {
    @StateObject private var ctrl = Cat3DController()
    @State private var catIndex = 0
    @State private var unlocked = 1
    @State private var love = 0
    @State private var theme: RoomTheme = .livingRoom
    @State private var mode: InteractionMode = .pet
    @State private var hearts: [UUID] = []
    
    var currentCat: CatBreed { allCats[catIndex] }
    
    var body: some View {
        ZStack {
            SceneView(scene: ctrl.scene, options: [.autoenablesDefaultLighting])
                .ignoresSafeArea()
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { val in
                            switch mode {
                            case .pet:
                                ctrl.petCat(dx: val.translation.width, dy: val.translation.height)
                                addLove(1, step: 12)
                            case .laser:
                                ctrl.moveLaser(dx: val.translation.width, dy: val.translation.height)
                                addLove(1, step: 15)
                            case .rotate:
                                ctrl.rotateCat(by: Float(val.translation.width) * 0.002)
                            }
                        }
                        .onEnded { _ in
                            if mode == .laser {
                                ctrl.pounceAtLaser()
                                addLove(15, step: 1)
                            } else {
                                ctrl.stopAction()
                            }
                        }
                )
                .onAppear {
                    ctrl.setTheme(theme)
                    ctrl.loadCat(currentCat)
                }
            
            ForEach(hearts, id: \.self) { _ in
                Text("❤️")
                    .font(.system(size: 34))
                    .offset(x: CGFloat.random(in: -70...70), y: -60)
            }
            
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(currentCat.title)
                            .font(.caption).fontWeight(.bold).foregroundColor(.orange)
                        Spacer()
                        Picker("Фон", selection: $theme) {
                            ForEach(RoomTheme.allCases) { t in Text(t.rawValue).tag(t) }
                        }
                        .pickerStyle(.segmented).frame(width: 195)
                        .onChange(of: theme) { ctrl.setTheme($0) }
                    }
                    Text(currentCat.name).font(.title2).fontWeight(.heavy)
                    Text(currentCat.storyText).font(.caption).foregroundColor(.secondary)
                    ProgressView(value: Double(min(love, currentCat.requiredLove)), total: Double(currentCat.requiredLove))
                        .tint(.pink)
                    HStack {
                        Text("Доверие: \(love) / \(currentCat.requiredLove)")
                            .font(.caption2).fontWeight(.semibold)
                        Spacer()
                        if unlocked > catIndex + 1 {
                            Text("Открыт новый кот! ✨").font(.caption2).foregroundColor(.green).fontWeight(.bold)
                        }
                    }
                }
                .padding(14).background(.ultraThinMaterial).cornerRadius(20).padding(.horizontal)
                
                Spacer()
                
                VStack(spacing: 10) {
                    Picker("Режим", selection: $mode) {
                        ForEach(InteractionMode.allCases) { m in Text(m.rawValue).tag(m) }
                    }
                    .pickerStyle(.segmented)
                    
                    Button(action: {
                        ctrl.feedCat()
                        addLove(30, step: 1)
                    }) {
                        Label("Покормить рыбкой (+30)", systemImage: "fish.fill")
                            .font(.subheadline).fontWeight(.bold).frame(maxWidth: .infinity)
                            .padding(.vertical, 10).background(Color.orange).foregroundColor(.white).cornerRadius(14)
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(allCats) { cat in
                                let ok = cat.id < unlocked
                                Button(action: {
                                    if ok {
                                        catIndex = cat.id
                                        love = 0
                                        ctrl.loadCat(cat)
                                    }
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: ok ? "pawprint.fill" : "lock.fill")
                                        Text(ok ? cat.name : "Закрыто").font(.caption).fontWeight(.bold)
                                    }
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(catIndex == cat.id ? Color.pink : Color.secondary.opacity(0.15))
                                    .foregroundColor(catIndex == cat.id ? .white : (ok ? .primary : .gray))
                                    .cornerRadius(12)
                                }
                                .disabled(!ok)
                            }
                        }
                    }
                }
                .padding(14).background(.ultraThinMaterial).cornerRadius(22).padding(.horizontal).padding(.bottom, 8)
            }
        }
    }
    
    private func addLove(_ pts: Int, step: Int) {
        love += pts
        if love % step == 0 {
            let id = UUID()
            withAnimation(.easeOut(duration: 0.7)) { hearts.append(id) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { hearts.removeAll { $0 == id } }
        }
        if love >= currentCat.requiredLove && unlocked == catIndex + 1 && unlocked < allCats.count {
            unlocked += 1
        }
    }
}
