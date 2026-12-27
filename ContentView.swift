import SwiftUI

private enum MenuTab: String, CaseIterable, Identifiable {
    case главная = "Главная"
    case визуал = "Визуал"
    case настройки = "Настройки"
    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .главная: return "square.grid.2x2.fill"
        case .визуал: return "eye.fill"
        case .настройки: return "slider.horizontal.3"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: MenuTab = .главная
    @State private var showMenu = true
    @State private var showInfo = false

    @State private var aimAssist = false
    @State private var fovCircle = true
    @State private var playerLabels = true
    @State private var showDistance = true
    @State private var showSkeleton = false
    @State private var compactMode = false
    @State private var animations = true

    @State private var fov: Double = 90
    @State private var opacity: Double = 95
    @State private var selectedTheme = "Фиолетовая"
    @State private var selectedProfile = "По умолчанию"

    private let violet = Color(red: 0.60, green: 0.36, blue: 1.0)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.055, green: 0.045, blue: 0.09), .black, Color(red: 0.10, green: 0.055, blue: 0.16)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            Circle()
                .fill(violet.opacity(0.15))
                .frame(width: 280, height: 280)
                .blur(radius: 90)
                .offset(x: 130, y: -320)

            if showMenu {
                menuPanel
                    .padding(.horizontal, 16)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) { showMenu = true }
                } label: {
                    Label("ОТКРЫТЬ МЕНЮ", systemImage: "square.grid.2x2.fill")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20).padding(.vertical, 15)
                        .background(violet.gradient, in: Capsule())
                }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showMenu)
        .alert("Демонстрационный режим", isPresented: $showInfo) {
            Button("Понятно", role: .cancel) {}
        } message: {
            Text("Это самостоятельный макет интерфейса. Переключатели меняют только состояние демонстрационного меню и не взаимодействуют с Standoff 2.")
        }
    }

    private var menuPanel: some View {
        VStack(spacing: 0) {
            header
            tabBar
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    switch selectedTab {
                    case .главная: homeContent
                    case .визуал: visualContent
                    case .настройки: settingsContent
                    }
                    footer
                }
                .padding(16)
            }
            .frame(maxHeight: 560)
        }
        .frame(maxWidth: 440)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(LinearGradient(colors: [violet.opacity(0.8), .white.opacity(0.08), violet.opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
        }
        .shadow(color: violet.opacity(0.22), radius: 30, y: 12)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(violet.gradient)
                Image(systemName: "bolt.fill").font(.system(size: 19, weight: .black)).foregroundStyle(.white)
            }
            .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 3) {
                Text("STANDOFF 2").font(.system(size: 16, weight: .black, design: .rounded)).tracking(1.1)
                Text("ПРЕМИУМ ПАНЕЛЬ  •  DEMO").font(.system(size: 9, weight: .bold)).tracking(1.3).foregroundStyle(violet)
            }
            Spacer()
            Circle().fill(Color.green).frame(width: 7, height: 7)
            Text("ГОТОВО").font(.system(size: 9, weight: .bold)).foregroundStyle(.green)
            Button {
                withAnimation { showMenu = false }
            } label: {
                Image(systemName: "xmark").font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 30, height: 30)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(17)
    }

    private var tabBar: some View {
        HStack(spacing: 6) {
            ForEach(MenuTab.allCases) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) { selectedTab = tab }
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: tab.symbol)
                        Text(tab.rawValue)
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.48))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background {
                        if selectedTab == tab {
                            RoundedRectangle(cornerRadius: 12).fill(violet.gradient)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 14)
    }

    private var homeContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("БЫСТРЫЙ ДОСТУП", subtitle: "Демонстрационные переключатели")
            featureRow("Помощник прицеливания", detail: "Макет настройки — без управления игрой", icon: "scope", isOn: $aimAssist)
            featureRow("Круг поля зрения", detail: "Отображение в демонстрационном интерфейсе", icon: "viewfinder", isOn: $fovCircle)
            featureRow("Подписи игроков", detail: "Пример настройки визуальных меток", icon: "person.text.rectangle", isOn: $playerLabels)
            HStack {
                Label("Профиль", systemImage: "person.crop.circle")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.75))
                Spacer()
                Menu {
                    ForEach(["По умолчанию", "Соревновательный", "Тренировка"], id: \.self) { profile in
                        Button(profile) { selectedProfile = profile }
                    }
                } label: {
                    HStack(spacing: 7) {
                        Text(selectedProfile)
                        Image(systemName: "chevron.down")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 9)
                    .background(.white.opacity(0.08), in: Capsule())
                }
            }
            .padding(13)
            .cardSurface()
        }
    }

    private var visualContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("ВИЗУАЛЬНЫЕ ПАРАМЕТРЫ", subtitle: "Настройки внешнего вида макета")
            featureRow("Показывать дистанцию", detail: "Пример переключателя", icon: "ruler", isOn: $showDistance)
            featureRow("Каркасная модель", detail: "Демонстрационный пункт меню", icon: "figure.stand", isOn: $showSkeleton)
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Поле зрения")
                    Spacer()
                    Text("\(Int(fov))°").foregroundStyle(violet).monospacedDigit()
                }
                .font(.system(size: 12, weight: .semibold))
                Slider(value: $fov, in: 40...140, step: 1).tint(violet)
                HStack {
                    Text("40°")
                    Spacer()
                    Text("140°")
                }.font(.system(size: 9, weight: .medium)).foregroundStyle(.white.opacity(0.4))
            }
            .padding(14).cardSurface()
        }
    }

    private var settingsContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("НАСТРОЙКИ МЕНЮ", subtitle: "Персонализация интерфейса")
            featureRow("Компактный режим", detail: "Уменьшенный вид панели", icon: "rectangle.compress.vertical", isOn: $compactMode)
            featureRow("Плавные анимации", detail: "Анимация переключения вкладок", icon: "sparkles", isOn: $animations)
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Прозрачность панели")
                    Spacer()
                    Text("\(Int(opacity))%").foregroundStyle(violet).monospacedDigit()
                }.font(.system(size: 12, weight: .semibold))
                Slider(value: $opacity, in: 40...100, step: 5).tint(violet)
            }.padding(14).cardSurface()

            HStack {
                Text("Цветовая тема").font(.system(size: 12, weight: .semibold))
                Spacer()
                Menu {
                    ForEach(["Фиолетовая", "Синяя", "Красная"], id: \.self) { theme in
                        Button(theme) { selectedTheme = theme }
                    }
                } label: {
                    Text(selectedTheme).font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                        .padding(.horizontal, 12).padding(.vertical, 9).background(.white.opacity(0.08), in: Capsule())
                }
            }.padding(14).cardSurface()

            Button {
                aimAssist = false; fovCircle = true; playerLabels = true
                showDistance = true; showSkeleton = false; compactMode = false
                animations = true; fov = 90; opacity = 95
                selectedTheme = "Фиолетовая"; selectedProfile = "По умолчанию"
            } label: {
                Label("Сбросить настройки", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(13)
                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 13))
            }.buttonStyle(.plain)
        }
    }

    private var footer: some View {
        VStack(spacing: 9) {
            Rectangle().fill(.white.opacity(0.08)).frame(height: 1)
            HStack {
                Text("HAWK PULL  •  UI CONCEPT")
                Spacer()
                Button { showInfo = true } label: {
                    Label("О проекте", systemImage: "info.circle")
                }
            }
            .font(.system(size: 9, weight: .bold)).tracking(0.7)
            .foregroundStyle(.white.opacity(0.42))
        }
        .padding(.top, 3)
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 10, weight: .black)).tracking(1.3).foregroundStyle(violet)
            Text(subtitle).font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.45))
        }
    }

    private func featureRow(_ title: String, detail: String, icon: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(violet)
                .frame(width: 34, height: 34)
                .background(violet.opacity(0.13), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 12, weight: .bold))
                Text(detail).font(.system(size: 9, weight: .medium)).foregroundStyle(.white.opacity(0.42))
            }
            Spacer(minLength: 4)
            Toggle("", isOn: isOn).labelsHidden().tint(violet).scaleEffect(0.82, anchor: .trailing)
        }
        .padding(12)
        .cardSurface()
    }
}

private struct CardSurface: ViewModifier {
    func body(content: Content) -> some View {
        content.background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.055), lineWidth: 1))
    }
}

private extension View {
    func cardSurface() -> some View { modifier(CardSurface()) }
}
