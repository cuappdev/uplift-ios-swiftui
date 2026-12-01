//
//  MainView.swift
//  Uplift
//
//  Created by Vin Bui on 12/25/23.
//  Copyright © 2023 Cornell AppDev. All rights reserved.
//

import SwiftUI

/// The app's entry point view.
struct MainView: View {

    // MARK: - Properties
    @EnvironmentObject private var viewModel: ViewModel // NOTE: MainViewModel is EnvironmentObject for now (many screens need it)
    @StateObject private var profileViewModel = ProfileView.ViewModel() // NOTE: We only need to drill this to few screens so using @StateObject & @ObservedObject pattern
    @StateObject private var homeViewModel = HomeView.ViewModel() // NOTE: We only need to drill this to few screens so using @StateObject & @ObservedObject pattern
    // shared so prs logged from the workout summary show up on profile right away
    @StateObject private var recordsViewModel = PersonalRecordsView.ViewModel()
    @State private var selectedTab: Screen = .home
    @ObservedObject var workoutViewModel: WorkoutInProgressView.ViewModel
    @Namespace private var workoutNamespace
    @StateObject var tabBarProp = TabBarProperty()

    // MARK: - UI

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                switch selectedTab {
                case .home:
                    HomeView(popUpGiveaway: $viewModel.popUpGiveaway, viewModel: homeViewModel)
                case .classes:
                    ClassesView()
                        .environmentObject(tabBarProp)
                case .profile:
                    Group {
                        if viewModel.isSkipped {
                            EmptyLoginView()
                        } else {
                            ProfileView(viewModel: profileViewModel, recordsViewModel: recordsViewModel)
                                .environmentObject(tabBarProp)
                        }
                    }
                    .environmentObject(viewModel) // MainViewModel
                }
            }
            .overlay(alignment: .bottom) {
                bottomOverlay
            }

            if viewModel.popUpGiveaway {
                Constants.Colors.gray04
                    .opacity(0.4)
                    .ignoresSafeArea(.all)

                GiveawayPopup(
                    didClickSubmit: $viewModel.didClickSubmit,
                    instagram: $viewModel.instagram,
                    netID: $viewModel.netID,
                    popUpGiveaway: $viewModel.popUpGiveaway,
                    submitSuccessful: $viewModel.submitSuccessful
                )
                .padding(.horizontal, 20)
                .transition(.scale(scale: 0.5, anchor: .bottom))
                .transition(.opacity)
                .alert(isPresented: $viewModel.showGiveawayErrorAlert) {
                    Alert(
                        title: Text("Unable to enter giveaway"),
                        message: Text("Something went wrong.")
                    )
                }
            }
        }
        .background(Color.white)
        .animation(Constants.WorkoutInProgress.expandAnimation, value: workoutViewModel.isExpanded)
        .animation(Constants.WorkoutInProgress.expandAnimation, value: workoutViewModel.isSummaryExpanded)
        .showModal($workoutViewModel.showsQuickStart) {
            QuickStartWorkoutModal(onStart: startQuickStart, onDismiss: dismissQuickStart)
        }
        .onChange(of: viewModel.didClickSubmit) { didClickSubmit in
            if didClickSubmit {
                viewModel.enterGiveaway()
            }
        }
    }

    private var bottomOverlay: some View {
        ZStack(alignment: .bottom) {
            VStack {
                if !viewModel.isSkipped {
                    WorkoutCheckInView(
                        profileViewModel: profileViewModel,
                        homeViewModel: homeViewModel,
                        workoutViewModel: workoutViewModel
                    )
                    .environmentObject(viewModel) // MainViewModel
                    .padding(.bottom, 13)
                    .padding(.horizontal, 10)
                    .opacity(showsWorkoutCheckIn ? 1 : 0)
                    .allowsHitTesting(showsWorkoutCheckIn)
                }

                if !tabBarProp.hidden {
                    VStack(spacing: 0) {
                        if showsWorkoutBar {
                            MinimizedWorkoutBar(viewModel: workoutViewModel, namespace: workoutNamespace)
                                .transition(.hideOnRemoval)
                                .zIndex(1)
                        }

                        tabBar
                    }
                    .transition(.move(edge: .bottom))
                }
            }

            if workoutViewModel.isExpanded {
                WorkoutInProgressView(viewModel: workoutViewModel, namespace: workoutNamespace)
                    .ignoresSafeArea(edges: .bottom)
                    .transition(.hideOnRemoval)
            } else if workoutViewModel.isSummaryExpanded, let summaryViewModel = workoutViewModel.summaryViewModel {
                WorkoutSummaryView(
                    viewModel: summaryViewModel,
                    recordsViewModel: recordsViewModel,
                    namespace: workoutNamespace,
                    onMinimize: workoutViewModel.minimizeSummary,
                    onClose: workoutViewModel.closeSummary
                )
                .id(ObjectIdentifier(summaryViewModel))
                .ignoresSafeArea(.container, edges: .bottom)
                .personalRecordCelebration(recordsViewModel)
                .transition(.hideOnRemoval)
            }
        }
        .onChange(of: viewModel.sessionState) { _ in
            recordsViewModel.reload()
        }
    }

    private var tabBar: some View {
        HStack {
            Spacer()

            tabItem(for: .home)

            Spacer()

            tabItem(for: .classes)

            Spacer()

            tabItem(for: .profile)

            Spacer()
        }
        .frame(height: Constants.Padding.tabBarHeight)
        .background(Constants.Colors.yellow)
        .ignoresSafeArea(.all)
    }

    @ViewBuilder
    private func tabItem(for screen: Screen) -> some View {
        switch screen {
        case .home:
            Button {
                selectedTab = .home
            } label: {
                tabItemView(
                    icon: selectedTab == .home ? Constants.Images.dumbbellSolid : Constants.Images.dumbbellOutline,
                    name: "Home"
                )
            }
        case .classes:
            Button {
                selectedTab = .classes
            } label: {
                tabItemView(
                    icon: selectedTab == .classes ? Constants.Images.whistleSolid : Constants.Images.whistleOutline,
                    name: "Classes"
                )
            }
        case .profile:
            Button {
                selectedTab = .profile
            } label: {
                tabItemView(
                    icon: selectedTab == .profile ? Constants.Images.profileSolid : Constants.Images.profileOutline,
                    name: "Profile"
                )
            }
        }
    }

    private func tabItemView(icon: Image, name: String) -> some View {
        VStack {
            icon
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)

            Text(name)
                .font(Constants.Fonts.h3)
        }
        .foregroundStyle(Constants.Colors.black)
    }

    // MARK: - Helpers

    private var showsWorkoutBar: Bool {
        !viewModel.isSkipped && workoutViewModel.showsMinimizedBar
    }

    private var showsWorkoutCheckIn: Bool {
        viewModel.showWorkoutCheckIn && !workoutViewModel.isExpanded
    }

    private func startQuickStart() {
        Task {
            withAnimation(.easeInOut(duration: 0.3)) {
                workoutViewModel.quickStart()
            }

            try? await Task.sleep(for: .seconds(Constants.WorkoutInProgress.expandDelay))
            workoutViewModel.isExpanded = true
        }
    }

    private func dismissQuickStart() {
        Task {
            withAnimation(.easeInOut(duration: 0.3)) {
                workoutViewModel.showsQuickStart = false
            }
        }
    }

}

extension MainView {

    /// An enumeration to keep track of which tab the user is currently on.
    private enum Screen {
        case home
        case classes
        case profile
    }

}

final class TabBarProperty: ObservableObject {
    @Published var hidden: Bool = false
}

#Preview {
    MainView(workoutViewModel: WorkoutInProgressView.ViewModel())
        .environmentObject(MainView.ViewModel())
}
