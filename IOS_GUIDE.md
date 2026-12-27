# iPhone version: step-by-step guide

How to make "Nay, Ano Ulam?" work on iPhone, using a Mac. Written on December 27, 2026.

Steps 1 to 6 are free. You pay Apple only at step 7.

**What was checked:** the setup in step 2 was tried on Windows with Flutter 3.50.4. Nothing has run on an iPhone yet, because that needs a Mac.

## What works and what does not

| Part of the app | On iPhone |
|---|---|
| Ideas, plan, vote, report, dishes, backup, dark mode, two languages | Same code. Should work, but test it. |
| Reminders | Do not work yet. The code sets them up only for Android. |
| Full-screen meal alarm | Must be made again. The Android one is written in Kotlin. |
| App icon | Still the Flutter logo. Needs your pot. |
| Privacy page | Talks about Android and Google Play. Needs new words. |

## Step 1. Prepare the Mac

1. Install **Xcode 26 or newer** from the Mac App Store. Open it once, and let it download the iOS part.
2. Install **Flutter 3.50.4 or newer**: https://docs.flutter.dev/platform-integration/ios/setup
3. Install **CocoaPods** too, as that page says. Flutter uses it only when a package needs it.
4. Check that everything is ready:

```bash
flutter doctor
```

Fix anything marked with a red X under Flutter and Xcode. You can ignore Android here.

## Step 2. Get the project and add the iPhone part

Run these one by one in Terminal:

```bash
git clone https://github.com/sorianojp/nay-ano-ulam.git
cd nay-ano-ulam
git checkout -b ios-version
flutter create --platforms=ios --org com.jps .
```

The last command makes the `ios` folder. It also adds a sample test that does not belong to this app. Delete it, or the tests will fail:

```bash
rm test/widget_test.dart
```

Flutter picks its own app ID and name. Change them to ours, and make the app for iPhone only (an iPad version would need its own screenshots):

```bash
sed -i '' 's/com\.jps\.nayAnoUlam/com.jps.nayanoulam/g' ios/Runner.xcodeproj/project.pbxproj
sed -i '' 's/TARGETED_DEVICE_FAMILY = "1,2"/TARGETED_DEVICE_FAMILY = 1/g' ios/Runner.xcodeproj/project.pbxproj
sed -i '' 's/<string>Nay Ano Ulam</<string>Nay, Ano Ulam?</' ios/Runner/Info.plist
```

The app ID `com.jps.nayanoulam` cannot change after the first upload to Apple.

Check that the app's code is still fine:

```bash
flutter analyze
flutter test
```

## Step 3. Run it in the iPhone simulator

```bash
open -a Simulator
flutter run
```

Try every page: Ngayon, Plano, Mga ulam, Report and Settings. Look for:

- words hidden behind the camera area at the top, or the line at the bottom
- the floating bar sitting too low
- the swipe from the left edge to go back
- saving a backup, and opening it again
- sending a vote to a group chat

Reminders will not work yet. That is expected.

## Step 4. Run it on your own iPhone (free)

1. Connect the iPhone to the Mac with a cable, and tap **Trust**.
2. On the iPhone, turn on **Settings > Privacy & Security > Developer Mode**.
3. Open the project in Xcode:

```bash
open ios/Runner.xcworkspace
```

4. Click **Runner**, then **Signing & Capabilities**. Turn on **Automatically manage signing**, and choose your own Apple Account as the team.
5. Run `flutter run` again, and choose your iPhone.
6. If the iPhone says the developer is not trusted, open **Settings > General > VPN & Device Management** and trust your account.

With a free account, the app stops opening after 7 days. Run it again to renew it. **Save a backup in the app first**, in case you have to install it again.

If Xcode says the app ID is not available, use a test one for now, such as `com.jps.nayanoulam.test`. Change it back before step 7.

## Step 5. Make the reminders and alarm work

This is the biggest job. All of it starts in `lib/data/phone.dart`.

### 5a. Reminders (do this first)

The package `flutter_local_notifications` already supports iPhone. The app only needs the iPhone settings:

- `setReminders`: add `iOS:` to `InitializationSettings`, with `DarwinInitializationSettings`. Set its three permission requests to false, so the app asks at the right time and not when it opens.
- `setReminders`: add `iOS:` to `NotificationDetails`, with `DarwinNotificationDetails`.
- `canRemind` and `askToRemind`: use `IOSFlutterLocalNotificationsPlugin` on iPhone.
- `openNotificationSettings`: use the iPhone version.
- `_alarms` is an Android-only channel. Do not call it on iPhone.
- `ios/Runner/AppDelegate.swift`: add the setup line from the package's "iOS setup" section.

An iPhone keeps only 64 waiting notifications for each app. This app sets 35 at most (7 days, 4 meals and 1 list reminder each day), so it fits.

### 5b. Meal alarm (after the reminders work)

- **iOS 26 and newer:** Apple has **AlarmKit**, which shows a real alarm. It is written in Swift and needs `NSAlarmKitUsageDescription` in `Info.plist`, or no alarm can be set.
- **Older iPhones:** no app can open a full-screen alarm. Use a normal notification with a sound.

You can release the first iPhone version with 5a only. If you do, change the words "alarm" in the app and in the store page, so they match what the app really does.

## Step 6. Icon and words

- **Icon:** Apple needs 1024 x 1024, square, with no see-through parts and no rounded corners. `promo/icon-512.png` is too small. The pot is drawn by code in `lib/widgets/pot.dart`, so make a sharp 1024 one from there. Put it in `ios/Runner/Assets.xcassets/AppIcon.appiconset`.
- **Name:** check that "Nay, Ano Ulam?" is not cut off under the icon on the home screen.
- **Privacy page in the app:** `lib/settings/privacy_screen.dart` talks about Android backup and Google Play. Add iPhone words (iCloud backup, App Store).
- **Privacy page on the web:** `docs/index.html` calls it "the Android app". Add the iPhone part. This page is live, so changes show after a push.
- Every new text needs both languages, with `tr(filipino, english)`.

## Step 7. Put it on the App Store (this part costs money)

**Cost:** the Apple Developer Program is 99 US dollars every year. If you stop paying, the app leaves the App Store.

**Apple's share:** 30% of each sale, or 15% if you join the free App Store Small Business Program. Join it before you start selling.

1. Join at https://developer.apple.com/programs/
2. In App Store Connect, accept the **Paid Apps** agreement, and add your bank and tax details. You need this to sell the app, even at ₱49.
3. Create the app with the ID `com.jps.nayanoulam`. Do this early, because the app name must not be taken.
4. Set the price, and choose the Philippines only, if you want the same as Google Play.
5. Fill in the store page:
   - **Privacy policy link:** https://sorianojp.github.io/nay-ano-ulam/ (after you update it)
   - **Support link:** a page where people can contact you
   - **App privacy:** the app collects nothing, so "Data Not Collected"
   - **Screenshots:** new ones from an iPhone, for example 1320 x 2868. The Android ones in `promo` have the wrong size, and must not be used.
6. Build the file:

```bash
flutter build ipa
```

7. Upload it with Apple's free **Transporter** app.
8. Test it with **TestFlight** on a real iPhone, then send it for review.

For each new upload, raise the number after the `+` in `pubspec.yaml`.

From April 2027, Apple will ask for the iOS 27 SDK. Update Xcode if you upload after that.

## Step 8. New promo files

The videos in `promo` show an Android phone and end with "Hanapin sa Google Play". Do not use them for the App Store. Make new ones that show an iPhone.

## Save your work

Work on the `ios-version` branch, so the Android version stays safe:

```bash
git add ios lib .metadata analysis_options.yaml pubspec.lock
git status
git commit -m "Add the iPhone version"
git push -u origin ios-version
```

This repo is public. Never add passwords, certificates or `.p8`, `.p12` and `.mobileprovision` files.

## Using Claude Code on the Mac

Open the project folder in Claude Code, and start with this:

```text
Read IOS_GUIDE.md. Help me make the iPhone version of this Flutter app.
Do one step at a time, then stop and tell me what to test.
Start with step 5a. Do not change how the Android version works.
```

Rules that this app follows:

- The app works offline. No accounts, no ads, no server.
- Keep it simple. Fewer features are better.
- Do not bring back the spending question or the grocery list.
- Every button has a filled background.
- The floating bottom bar stays.
- Every text is in Filipino and English.
- Commit and push only when asked.

## Where the facts come from

- iOS setup: https://docs.flutter.dev/platform-integration/ios/setup
- Releasing with Flutter: https://docs.flutter.dev/deployment/ios
- Xcode rules for uploads: https://developer.apple.com/support/upcoming-requirements/
- Developer Program: https://developer.apple.com/programs/whats-included/
- Small Business Program: https://developer.apple.com/app-store/small-business-program/
- Screenshot sizes: https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/
- AlarmKit: https://developer.apple.com/documentation/alarmkit/scheduling-an-alarm-with-alarmkit

Apple changes its rules often. Check these pages again before you pay or upload.
