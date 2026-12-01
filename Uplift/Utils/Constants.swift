//
//  Constants.swift
//  Uplift
//
//  Created by Vin Bui on 11/26/23.
//  Copyright © 2023 Cornell AppDev. All rights reserved.
//

import SwiftUI

/// Constants used in Uplift's design system such as colors, fonts, etc.
struct Constants {

    /// Colors used in Uplift's design system.
    enum Colors {
        // Primary
        static let black = Color(red: 34/255, green: 34/255, blue: 34/255)
        static let lightYellow = Color(red: 252/255, green: 245/255, blue: 164/255)
        static let white = Color.white
        static let yellow = Color(red: 248/255, green: 231/255, blue: 28/255)

        // Accent
        static let blue = Color(red: 19/255, green: 149/255, blue: 254/255)
        static let closed = Color(red: 240/255, green: 125/255, blue: 125/255)
        static let open = Color(red: 100/255, green: 194/255, blue: 112/255)
        static let orange = Color(red: 254/255, green: 143/255, blue: 19/255)
        static let purple = Color(red: 56/255, green: 19/255, blue: 254/255)
        static let red = Color(red: 254/255, green: 19/255, blue: 19/255)
        static let seafoam = Color(red: 19/255, green: 254/255, blue: 215/255)
        static let turquoise = Color(red: 74/255, green: 210/255, blue: 242/255)

        // Gray
        static let lightGray = Color(red: 248/255, green: 250/255, blue: 250/255)
        static let gray00 = Color(red: 239/255, green: 241/255, blue: 244/255)
        static let gray01 = Color(red: 229/255, green: 236/255, blue: 237/255)
        static let gray02 = Color(red: 209/255, green: 213/255, blue: 218/255)
        static let gray03 = Color(red: 161/255, green: 165/255, blue: 166/255)
        static let gray04 = Color(red: 112/255, green: 112/255, blue: 112/255)
        static let gray05 = Color(red: 115/255, green: 131/255, blue: 144/255)

        // Others
        static let dropdownSelectColor = Color(red: 202/255, green: 214/255, blue: 224/255)
        static let giveawayBgColor = Color(red: 34/255, green: 36/255, blue: 42/255)
    }

    /// Facility names in Uplift.
    enum FacilityNames {
        static let hnhFitness = "HNH Fitness Center"
        static let hnhPool = "HNH Pool"
        static let hnhBowling = "HNH Bowling"
        static let hnhCourt1 = "HNH Court 1"
        static let hnhCourt2 = "HNH Court 2"
        static let morrFitness = "Morrison Fitness Center"
        static let noyesFitness = "Noyes Fitness Center"
        static let noyesCourt = "Noyes Court"
        static let teagleDown = "Teagle Down Fitness Center"
        static let teagleUp = "Teagle Up Fitness Center"
        static let teaglePool = "Teagle Pool"
    }

    /// Fonts used in Uplift's design system.
    enum Fonts {
        // H Headers
        static let h0 = Font.custom("Montserrat-Bold", size: 36)
        static let h1 = Font.custom("Montserrat-Bold", size: 24)
        static let h2 = Font.custom("Montserrat-Bold", size: 16)
        static let h3 = Font.custom("Montserrat-Bold", size: 14)
        static let h4 = Font.custom("Montserrat-Bold", size: 12)

        // F Headers
        static let f1 = Font.custom("Montserrat-Medium", size: 24)
        static let f2 = Font.custom("Montserrat-Medium", size: 16)
        static let f2Light = Font.custom("Montserrat-Light", size: 16)
        static let f2Regular = Font.custom("Montserrat-Regular", size: 16)
        static let f3 = Font.custom("Montserrat-Medium", size: 14)
        static let f4 = Font.custom("Montserrat-Medium", size: 12)

        // S Headers
        static let s1 = Font.custom("BebasNeue-Regular", size: 48)
        static let s2 = Font.custom("BebasNeue-Regular", size: 32)
        static let s3 = Font.custom("BebasNeue-Regular", size: 24)

        // Body
        static let bodyLight = Font.custom("Montserrat-Light", size: 14)
        static let bodyNormal = Font.custom("Montserrat-Regular", size: 14)
        static let bodyMedium = Font.custom("Montserrat-Medium", size: 14)
        static let bodySemibold = Font.custom("Montserrat-SemiBold", size: 14)
        static let bodyBold = Font.custom("Montserrat-Bold", size: 14)

        // Labels
        static let labelLight = Font.custom("Montserrat-Light", size: 12)
        static let labelNormal = Font.custom("Montserrat-Regular", size: 12)
        static let labelMedium = Font.custom("Montserrat-Medium", size: 12)
        static let labelSemibold = Font.custom("Montserrat-SemiBold", size: 12)
        static let labelBold = Font.custom("Montserrat-Bold", size: 12)

        // Others
        static let error = Font.custom("Montserrat-Regular", size: 10)
        static let picker = Font.custom("Montserrat-SemiBold", size: 36)
        static let reminder = Font.custom("Montserrat-SemiBold", size: 24)
        static let p1 = Font.custom("Montserrat-Bold", size: 64)
    }

    /// Image components used in Uplift.
    enum Images {
        static let aboutLogo = Image("about_logo")
        static let addCircle = Image("add_circle")
        static let abdominals = Image("abdominals")
        static let agreementsChecker = Image("agreements_checker")
        static let agreementsUnchecked = Image("agreements_unchecked")
        static let appdevLogo = Image("appdev_logo")
        static let arm = Image("arm")
        static let arrowLeft = Image("arrow_left")
        static let arrowLeftLight = Image("arrow_left_light")
        static let arrowSmall = Image("arrow_small")
        static let back = Image("back")
        static let backgroundEllipse = Image("background_ellipse")
        static let backgroundTutorial = Image("background_tutorial")
        static let bag = Image("bag")
        static let basketball = Image("basketball")
        static let bowling = Image("bowling")
        static let calendar = Image("calendar")
        static let calendarTab = Image("calendar_tab")
        static let camera = Image("camera")
        static let capacityTutorial = Image("capacity_tutorial")
        static let cameraMini = Image("camera_mini")
        static let capacity = Image("capacity")
        static let check = Image("check")
        static let checkboxEmpty = Image("checkbox_empty")
        static let checkboxFilled = Image("checkbox_filled")
        static let chevronRight = Image("chevron_right")
        static let chevronDown = Image("chevron_down")
        static let chest = Image("chest")
        static let clock = Image("clock")
        static let clockOutlined = Image("clock_outlined")
        static let close =  Image("close")
        static let crossThin = Image("cross_thin")
        static let cross = Image("cross")
        static let deleteLogo = Image("delete_logo")
        static let dumbbellSolid = Image("dumbbell_solid")
        static let dumbbellLarge = Image("dumbbell_large")
        static let dumbbellOutline = Image("dumbbell_outline")
        static let profileOutline = Image("profile_outline")
        static let profileSolid = Image("profile_solid")
        static let pencil = Image("pencil")
        static let elevator = Image("elevator")
        static let friend = Image("friend")
        static let greenCheckCircle = Image("green_check_circle")
        static let greenTea = Image("green_tea")
        static let giveawayModalBackground = Image("giveaway_modal_bg")
        static let giveawayPopupBackground = Image("giveaway_popup_bg")
        static let leg = Image("leg")
        static let goal = Image("goal")
        static let gymSimple = Image("gym_simple")
        static let history = Image("history")
        static let lift = Image("lift")
        static let listTab = Image("list_tab")
        static let logoutLogo = Image("logout_logo")
        static let lock = Image("lock")
        static let logoTransparent = Image("logo_transparent")
        static let logo = Image("logo")
        static let logoWhite = Image("logo_white")
        static let parking = Image("parking")
        static let pool = Image("pool")
        static let prSeal = Image("pr_seal")
        static let reportLogo = Image("report_logo")
        static let replay = Image("replay")
        static let shoulder = Image("shoulder")
        static let shower = Image("shower")
        static let star = Image(systemName: "star.fill")
        static let startWorkout = Image("start_workout")
        static let trash = Image("trash")
        static let spokes = Image("spokes")
        static let vertEllipsis = Image("vert_ellipsis")
        static let warning = Image("warning")
        static let whistleOutline = Image("whistle_outline")
        static let whistleSolid = Image("whistle_solid")
        static let settings = Image("settings")
        static let profileEmpty = Image("profile_empty")
        static let introBackground = Image("intro_background")
        static let mountainBack = Image("mountain_back")
        static let mountainFront = Image("mountain_front")
        static let appDevLogoWhite = Image("appdev_logo_white")
        static let logoSunset = Image("logo_sunset")
    }

    /// Constants used in networking.
    enum Networking {
        /// Seconds with no data before a request gives up, so a dead network fails fast instead of hanging.
        static let requestTimeout: TimeInterval = 15
    }

    /// Notification identifiers used in Uplift.
    enum NotificationIds {
        static let proximityPrefix = "gymProximity."
        static let reminderPrefix = "workoutReminder."
    }

    /// Padding amounts used in Uplift.
    enum Padding {
        static let classDetailSessionsHorizontal: CGFloat = 16
        static let classDetailSpacing: CGFloat = 24
        static let classDetailTextHorizontal: CGFloat = 48
        static let goalsHorizontal: CGFloat = 16
        static let goalsVertical: CGFloat = 24
        static let gymDetailHorizontal: CGFloat = 24
        static let gymDetailSpacing: CGFloat = 20
        static let homeHorizontal: CGFloat = 16
        static let remindersHorizontal: CGFloat = 16
        static let remindersVertical: CGFloat = 24
        static let reportHorizontal: CGFloat = 16
        static let reportVertical: CGFloat = 24
        static let tabBarHeight: CGFloat = 64
        static let filterHorizontal: CGFloat = 16
        static let filterTopBarTop: CGFloat = 46
        static let filterTopBarBottom: CGFloat = 18
        static let filterVertical: CGFloat = 24
    }

    /// Shadows used in Uplift's design system.
    enum Shadows {
        static let mediumDark = ShadowConfig(
            color: Constants.Colors.black.opacity(0.25),
            radius: 12.5,
            x: 0,
            y: 0
        )
        static let normalDark = ShadowConfig(
            color: Constants.Colors.black,
            radius: 14,
            x: 0,
            y: 11
        )
        static let normalLight = ShadowConfig(
            color: Constants.Colors.gray01,
            radius: 40,
            x: 0,
            y: 10
        )
        static let smallDark = ShadowConfig(
            color: Constants.Colors.black,
            radius: 20,
            x: 0,
            y: 4
        )
        static let smallLight = ShadowConfig(
            color: Constants.Colors.gray01,
            radius: 20,
            x: 0,
            y: 4
        )
    }

    /// UserDefaults used in Uplift
    enum UserDefaultsKeys {
        // Capacity Reminder
        static let reminderId = "savedReminderId"
        static let selectedDays = "selectedDays"
        static let selectedLocations = "selectedLocations"
        static let capacityThreshold = "capacityThreshold"

        // Capacity Reminder Tutorial
        static let capacityTutorial = "hasSeenTutorial"

        /// User checked "Don't show this again" on sign-in, so they go straight to guest mode on launch.
        static let skippedLogin = "skippedLogin"

        // Workout Check-In
        static let checkInCooldownGym = "lastCooldownGym"
        static let checkInCooldownTime = "lastCooldownTime"
        static let checkInLastDate = "lastCheckInDate"

        // Gym Proximity Reminders
        static let proximityRemindersEnabled = "proximityRemindersEnabled"
        static let proximityGymSnapshots = "proximityGymSnapshots"
        static let proximityLastArmed = "proximityLastArmed"

        // Workout Reminders
        static let workoutReminders = "workoutReminders"
        static let workoutReminderNotificationIds = "workoutReminderNotificationIds"

        // Workout In Progress
        static let activeWorkout = "activeWorkout"

        // Badges
        static let badgeEarnedDates = "badgeEarnedDates"
        static let seenBadges = "seenBadges"

        // Personal Records
        static let personalRecords = "personalRecords"
        static let unreadablePersonalRecords = "unreadablePersonalRecords"

        // Workout Summary
        static let unreadableWorkoutSummaries = "unreadableWorkoutSummaries"
        static let workoutSummaries = "workoutSummaries"
    }

    /// Constants used for the workout live activity
    enum WorkoutActivity {
        static let compactIconSize: CGFloat = 24
        static let compactTimerWidth: CGFloat = 52
        static let finishedTitle = "Workout Complete"
        static let iconInset: CGFloat = 0.25
        static let iconSize: CGFloat = 36
        static let islandBottomInset: CGFloat = 8
        static let padding: CGFloat = 16
        static let progressSpacing: CGFloat = 6
        static let spacing: CGFloat = 12
        static let timerWidth: CGFloat = 100
        static let titleSpacing: CGFloat = 2
        static let url = URL(string: "uplift://workout")
    }

    /// Constants used for a workout in progress
    enum WorkoutInProgress {
        static let activityLingerDuration: TimeInterval = 2 * 60
        static let cardId = "workoutCard"
        static let cardShape = UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20)
        static let chevronSize: CGFloat = 32
        static let chevronLayoutHeight: CGFloat = 16
        static let contentFadeDelay: Double = 0.15
        static let contentFadeDuration: Double = 0.25
        static let expandAnimation = Animation.spring(response: 0.45, dampingFraction: 0.88)
        static let expandDelay: TimeInterval = 0.25
        static let maxDuration: TimeInterval = 4 * 60 * 60
        static let quickStartDelay: TimeInterval = 1.5
        static let slideAwayDuration: TimeInterval = 0.3
        static let title = "Workout In Progress"
        static let titleId = "workoutTitle"
    }

    /// Constants used for a workout summary
    enum WorkoutSummary {
        static let bannerCornerRadius: CGFloat = 8
        static let bannerIconSize: CGFloat = 16
        static let bannerPadding: CGFloat = 12
        static let bannerSpacing: CGFloat = 8
        static let buttonHeight: CGFloat = 46
        static let buttonIconSize: CGFloat = 18
        static let buttonSpacing: CGFloat = 8
        static let buttonTopPadding: CGFloat = 48
        static let buttonWidth: CGFloat = 232
        static let chipBorderWidth: CGFloat = 1
        static let chipCornerRadius: CGFloat = 8
        static let chipHorizontalPadding: CGFloat = 12
        static let chipIconSize: CGFloat = 18
        static let chipSpacing: CGFloat = 8
        static let chipVerticalPadding: CGFloat = 8
        static let descriptionLineLimit = 2...6
        static let headerHorizontalPadding: CGFloat = 16
        static let headerIconSize: CGFloat = 24
        static let headerTitlePadding: CGFloat = 40
        static let headerVerticalPadding: CGFloat = 20
        static let horizontalPadding: CGFloat = 24
        static let infoRowSpacing: CGFloat = 4
        static let infoSpacing: CGFloat = 16
        static let labelSpacing: CGFloat = 12
        static let noDetailsIconSize: CGFloat = 32
        static let noDetailsSpacing: CGFloat = 8
        static let noDetailsTopPadding: CGFloat = 48
        static let ratingLabelScale: CGFloat = 0.7
        static let ratingLabelSpacing: CGFloat = 8
        static let ratingQuestionScale: CGFloat = 0.8
        static let ratingSpacing: CGFloat = 20
        static let saveTitle = "Save Workout"
        static let sectionSpacing: CGFloat = 24
        static let starSize: CGFloat = 40
        static let starSpacing: CGFloat = 24
    }

    /// Constants used in IntroAnimation
    enum IntroAnimation {
        static let entranceDuration: Double = 1.0
        static let entranceDelay: Double = 0.1

        static let appDevLogoWidth: CGFloat = 164
        static let appDevLogoHeight: CGFloat = 24
        static let appDevLogoPadding: Double = 50.0

        static let introDuration: Double = 1.5
        static let transitionDuration: Double = 0.35
    }

    /// Constants used in SessionLoadingView
    enum SessionLoading {
        static let minimumDuration: TimeInterval = 1.0
        static let fadeDuration: Double = 0.3

        static let logoSize: CGFloat = 128
        static let spinnerOffset: CGFloat = 96
        static let appDevLogoBottomPadding: CGFloat = 64
    }

    /// Constants used in SignIn
    enum SignIn {
        static let backgroundTrailingPadding: CGFloat = 51

        static let backgroundFadeDuration: Double = 1
        static let backgroundFadeDelay: Double = 1
        static let contentFadeDuration: Double = 1
        static let contentFadeDelay: Double = 2
        static let initialFadeDuration: Double = 0.3

        static let cardSpacing: CGFloat = 12
        static let cardYOffset: CGFloat = 200
        static let firstCardDelay: Double = 2.5
        static let secondCardDelay: Double = 3
        static let thirdCardDelay: Double = 3.5
        static let cardsHorizontalPadding: CGFloat = 76

        static let buttonWidth: CGFloat = 192
        static let buttonVerticalPadding: CGFloat = 12
        static let buttonCornerRadius: CGFloat = 38
        static let skipTopPadding: CGFloat = 12

        static let checkboxTopPadding: CGFloat = 16
        static let checkboxSpacing: CGFloat = 8

        static let cardPadding: CGFloat = 12
        static let cardCornerRadius: CGFloat = 8

        static let headerTopPadding: CGFloat = 212
        static let loginLabelTopPadding: CGFloat = 89
        static let cardsTopPadding: CGFloat = 24

        // Compact Height
        /// Screens shorter than this (iPhone SE) use the compact header spacing so the checkbox stays on screen.
        static let compactHeight: CGFloat = 700
        static let headerTopPaddingCompact: CGFloat = 160
        static let loginLabelTopPaddingCompact: CGFloat = 48

        static let spacerMinLength: CGFloat = 16

        static let transitionedLogoWidth: CGFloat = 130
        static let transitionedLogoHeight: CGFloat = 115

        static let enteredLogoWidth: CGFloat = 173.14737
        static let enteredLogoHeight: CGFloat = 152.79259

        static let transitionedLogoTopPadding: CGFloat = 10
        static let transitionedLogoYOffset: CGFloat = 15
        static let enteredLogoYOffset: CGFloat = 160
        static let hiddenLogoYOffset: CGFloat = 900

    }

    enum ClassDetail {
        static let textPadding = EdgeInsets(
            top: Padding.classDetailSpacing,
            leading: Padding.classDetailTextHorizontal,
            bottom: Padding.classDetailSpacing,
            trailing: Constants.Padding.classDetailTextHorizontal
        )

        static let sessionsPadding = EdgeInsets(
            top: Padding.classDetailSpacing,
            leading: Padding.classDetailSessionsHorizontal,
            bottom: Padding.classDetailSpacing,
            trailing: Padding.classDetailSessionsHorizontal
        )
    }

    enum FitnessCenter {
        static let vertPadding: CGFloat = 16
        static let barWidth = 18
    }

    enum GymDetail {
        static let padding = EdgeInsets(
            top: Constants.Padding.gymDetailSpacing,
            leading: Constants.Padding.gymDetailHorizontal,
            bottom: Constants.Padding.gymDetailSpacing,
            trailing: Constants.Padding.gymDetailHorizontal
        )
    }

    enum HomeGymCell {
        static let notBusyText: String = "Not Busy"
        static let slightlyBusyText: String = "Slightly Busy"
        static let veryBusyText: String = "Very Busy"
    }

    enum MainView {
        // TODO: Change hardcoded giveaway ID if needed
        static let giveawayID: Int = 1
    }

    enum WeeklyWorkoutTracker {
        static let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        static let animationDuration: Double = 0.5
        static let delayBetweenDays: Double = 0.3
        static let circleSize: CGFloat = 24
        static let lineWidth: CGFloat = 2
        static let spacing: CGFloat = 26.5
        static let verticalSpacing: CGFloat = 2
    }

    enum Profile {
        static let radius = 125
        static let circleRadius = 3.0
        static let statSpacing: CGFloat = 24
    }

    /// Constants used in workout check-in.
    enum WorkoutCheckIn {
        /// How long the check-in pop-up stays hidden after the user closes it.
        static let threshold: Double = 0.05
        static let cooldownDuration: TimeInterval = 2*60*60
        static let dismissCooldown: TimeInterval = 2 * 60 * 60
    }

    enum Filter {
        static let hourBounds: ClosedRange<Double> = 6...22
    }

    enum Goals {
        static let animationDuration = 0.3
    }

    enum WorkoutReminders {
        static let headerHeight: CGFloat = 96
        static let headerBottomPadding: CGFloat = 8
        static let backButtonHorizontalPadding: CGFloat = 16
        static let backButtonTopPadding: CGFloat = 8

        static let contentSpacing: CGFloat = 32
        static let sectionSpacing: CGFloat = 24
        static let headingSpacing: CGFloat = 12
        static let newReminderSpacing: CGFloat = 16
        static let newReminderButtonSpacing: CGFloat = 8

        static let saveButtonHorizontalPadding: CGFloat = 32
        static let saveButtonVerticalPadding: CGFloat = 12
        static let saveButtonCornerRadius: CGFloat = 30
        static let savedIconSize: CGFloat = 12
        static let savedLabelSpacing: CGFloat = 8

        // Workout Reminder Card

        static let cardSpacing: CGFloat = 16
        static let cardPadding: CGFloat = 20
        static let cardCornerRadius: CGFloat = 20

        static let dayLabelVerticalPadding: CGFloat = 8
        static let dayLabelHorizontalPadding: CGFloat = 14
        static let dayLabelCornerRadius: CGFloat = 8
        static let dayLabelBorderWidth: CGFloat = 1

        static let reminderTimeLeadingPadding: CGFloat = 16

        // Workout Reminder Editor

        static let editorSpacing: CGFloat = 24
        static let editorContentSpacing: CGFloat = 28
        static let editorDaysSpacing: CGFloat = 16
        static let everyDaySpacing: CGFloat = 12

        static let editorButtonSpacing: CGFloat = 8
        static let editorButtonVerticalPadding: CGFloat = 10
        static let editorButtonHorizontalPadding: CGFloat = 20
        static let editorButtonCornerRadius: CGFloat = 38

        static let dayCircleSize: CGFloat = 32

        static let setTimeSpacing: CGFloat = 16
        static let timePickerWidth: CGFloat = 68
        static let timeSuffixPickerWidth: CGFloat = 56
        static let timePickerHeight: CGFloat = 118
        static let timePickerCornerRadius: CGFloat = 8
        static let timePickerBorderWidth: CGFloat = 1

        static let minuteInterval = 5
    }

    enum PushedScreen {
        static let backButtonSize: CGFloat = 24
        static let headerBottomPadding: CGFloat = 10
        static let headerHeight: CGFloat = 96
    }

    enum Friends {
        static let avatarFadeDuration: TimeInterval = 0.2
        static let avatarSize: CGFloat = 46
        static let buttonHorizontalPadding: CGFloat = 12
        static let buttonVerticalPadding: CGFloat = 6
        static let contentVerticalPadding: CGFloat = 24
        static let iconSize: CGFloat = 20
        // swiftlint:disable:next line_length
        static let inviteMessage = "Add me as a friend on Uplift! https://apps.apple.com/us/app/uplift-cornell-fitness/id1439374374"
        static let labelSpacing: CGFloat = 4
        static let rowSpacing: CGFloat = 12
        static let searchCornerRadius: CGFloat = 8
        static let searchPadding: CGFloat = 12
        static let sectionSpacing: CGFloat = 20
    }

    enum FriendProfile {
        static let avatarSize: CGFloat = 80
        static let headerSpacing: CGFloat = 16
        static let noticeSpacing: CGFloat = 12
        static let sectionSpacing: CGFloat = 28
        static let statLabelSpacing: CGFloat = 4
    }

    enum Badges {
        static let artSize: CGFloat = 56
        static let displayedCount = 8
        static let flameNumberOffset: CGFloat = 0.18
        static let gemNumberOffset: CGFloat = 0.06
        static let gridColumns = 4
        static let gridSpacing: CGFloat = 20
        static let numberFontScale: CGFloat = 0.26
        static let progressBarHeight: CGFloat = 4
        static let progressBarScale = 0.8
        static let titleFont = Font.custom("Montserrat-Regular", size: 10)
        static let titleSpacing: CGFloat = 6

        static func numberFont(for size: CGFloat) -> Font {
            .custom("Montserrat-Bold", size: size * numberFontScale)
        }
    }

    enum BadgeDetail {
        static let artSize: CGFloat = 150
        static let backdropOpacity = 0.75
        static let bannerTracking: CGFloat = 2
        static let closeAnimation = Animation.easeOut(duration: 0.2)
        static let glowHiddenScale: CGFloat = 0.3
        static let glowOpacity = 0.45
        static let glowSize: CGFloat = 280
        static let hiddenScale: CGFloat = 0.2
        static let horizontalPadding: CGFloat = 40
        static let revealAnimation = Animation.spring(response: 0.8, dampingFraction: 0.65)
        static let shareHorizontalPadding: CGFloat = 24
        static let shareTopPadding: CGFloat = 12
        static let shareVerticalPadding: CGFloat = 12
        static let spacing: CGFloat = 28
        static let spinDegrees: Double = 540
        static let textAnimation = Animation.easeOut(duration: 0.4).delay(0.35)
        static let textOffset: CGFloat = 12
        static let textSpacing: CGFloat = 8
        static let tiltResetAnimation = Animation.spring(response: 0.5, dampingFraction: 0.5)
    }

    enum ShareCard {
        static let artSize: CGFloat = 200
        static let padding: CGFloat = 40
        static let renderScale: CGFloat = 3
        static let size = CGSize(width: 360, height: 640)
        static let spacing: CGFloat = 32
        static let summaryOpacity = 0.7
        static let textSpacing: CGFloat = 8
    }

    enum Confetti {
        static let closingAngle = Angle.degrees(360)
        static let colors = [
            Constants.Colors.yellow,
            Constants.Colors.orange,
            Constants.Colors.lightYellow,
            Constants.Colors.turquoise,
            Constants.Colors.white
        ]
        static let count = 80
        static let openingAngle = Angle.degrees(0)
        static let radius: CGFloat = 300
        static let size: CGFloat = 10
    }

    enum Holographic {
        static let dragDistance: CGFloat = 120
        static let maxAngle = Double.pi / 6
        static let maxRotation: Double = 18
        static let sheenEndOffset = 1.5
        static let sheenOpacity = 0.8
        static let sheenStartOffset = 0.5
        static let sheenColors: [Color] = [
            .clear,
            Color(red: 1, green: 0.55, blue: 0.85),
            Color(red: 1, green: 0.95, blue: 0.5),
            Color(red: 0.5, green: 0.95, blue: 1),
            Color(red: 0.75, green: 0.6, blue: 1),
            .clear
        ]
        static let updateInterval: TimeInterval = 1 / 60
    }

    enum Achievements {
        static let cardCornerRadius: CGFloat = 12
        static let cardPadding: CGFloat = 12
        static let cardSpacing: CGFloat = 16
        static let chevronSize = CGSize(width: 8, height: 12)
        static let nextBadgeSize: CGFloat = 36
        static let pageSpacing: CGFloat = 28
        static let sealIconSize: CGFloat = 20
        static let sectionSpacing: CGFloat = 16
        static let textSpacing: CGFloat = 4
    }

    enum PersonalRecords {
        static let axisMarkCount = 3
        static let borderInset: CGFloat = 7
        static let borderWidth: CGFloat = 1.5
        static let cardCornerRadius: CGFloat = 22
        static let cardPadding: CGFloat = 20
        static let cardSize = CGSize(width: 229, height: 310)
        static let cardSpacing: CGFloat = 16
        static let depthOffset: CGFloat = 36
        static let depthScale: CGFloat = 0.04
        static let dragMinimumDistance: CGFloat = 12
        static let dragRotationDivisor: CGFloat = 25
        static let dragVerticalDamping: CGFloat = 4
        static let flipAnimation = Animation.spring(response: 0.5, dampingFraction: 0.8)
        static let historySpacing: CGFloat = 12
        static let liftScale: CGFloat = 0.7
        static let recordLineDash: [CGFloat] = [4, 3]
        static let recordLineWidth: CGFloat = 1
        static let sealSize: CGFloat = 68
        static let subtitleOpacity = 0.75
        static let swipeAnimation = Animation.spring(response: 0.45, dampingFraction: 0.75)
        static let swipeThreshold: CGFloat = 90
        static let updateHorizontalPadding: CGFloat = 24
        static let updateVerticalPadding: CGFloat = 8
        static let visibleCards = 3

        static let blackCard = [
            Color(red: 62 / 255, green: 62 / 255, blue: 62 / 255),
            Color(red: 10 / 255, green: 10 / 255, blue: 10 / 255)
        ]
        static let goldCard = [
            Color(red: 1, green: 199 / 255, blue: 17 / 255),
            Color(red: 1, green: 220 / 255, blue: 104 / 255),
            Color(red: 248 / 255, green: 243 / 255, blue: 212 / 255)
        ]
        static let orangeCard = [
            Color(red: 1, green: 140 / 255, blue: 20 / 255),
            Color(red: 1, green: 178 / 255, blue: 72 / 255),
            Color(red: 1, green: 222 / 255, blue: 170 / 255)
        ]

        static let chipCornerRadius: CGFloat = 8
        static let chipHorizontalPadding: CGFloat = 12
        static let chipIconSize: CGFloat = 18
        static let chipSpacing: CGFloat = 8
        static let chipVerticalPadding: CGFloat = 8
        static let editorSpacing: CGFloat = 24
        static let emptyIconSize: CGFloat = 40
        static let emptySpacing: CGFloat = 12
        static let fieldBorderWidth: CGFloat = 1
        static let fieldSpacing: CGFloat = 12
        static let headerPadding: CGFloat = 16
        static let liftIconSize: CGFloat = 24
        static let liftRowHeight: CGFloat = 44
        static let maxNameLength = 40
        static let rowIconSize: CGFloat = 30
        static let rowPadding: CGFloat = 8
        static let saveVerticalPadding: CGFloat = 14
        static let saveWidth: CGFloat = 208
        static let sealIconSize: CGFloat = 34
        static let searchSpacing: CGFloat = 16
        static let shorthands = ["bb": "barbell", "db": "dumbbell"]
        static let stepSize: CGFloat = 44
        static let subLiftHeight: CGFloat = 36
        static let subLiftIndent: CGFloat = 32
        static let typoMargin: Double = 50
        static let typoRatio: Double = 1.5
        static let underlinePadding: CGFloat = 4
        static let weightFieldWidth: CGFloat = 120
        static let weightStep: Double = 5

        static let onePlate: Double = 135
        static let twoPlates: Double = 225
        static let threePlates: Double = 315
        static let maxWeight: Double = 2000
    }
}
