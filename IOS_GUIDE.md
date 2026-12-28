# iPhone version: step-by-step guide

How to make "Nay, Ano Ulam?" work on iPhone, using a Mac. Updated on December 28, 2026.

Steps 1 to 6 are free. You pay Apple only at step 7.

**What was checked:** all the parts below were made on Windows with Flutter 3.50.4, and the app's own tests pass there. On December 28, 2026, GitHub's Mac built the app for a real iPhone (without signing) and opened it in the iPhone simulator, and it stayed open. Nobody has used it on a real iPhone yet, so reminders and every page still need your test.

GitHub does this again after each push that changes the app. See the **Actions** page of the project on GitHub.

## What is ready

| Part of the app | On iPhone |
|---|---|
| Ideas, plan, vote, report, dishes, backup, dark mode, two languages | Same code as Android. Test it. |
| Reminders | Made, as normal notifications with a sound. Test them in step 5. |
| Full-screen meal alarm | Android only. The iPhone app says "paalala" (reminder), not "alarm". |
| App icon and opening screen | Ready, with the happy pot, for light and dark mode. |
| App Store screenshots | 5 are ready, 1290 x 2796, in `store/screenshots/ios`. |
| Privacy page | Ready, with iPhone words, in both languages. |
| App Store texts | Ready in `store/APP_STORE.md`. |

The iPhone project is already in the `ios` folder. **Do not run `flutter create` again.** The app ID is `com.jps.nayanoulam`, the same as on Android. It cannot change after the first upload to Apple.

The app is made for iPhone only. An iPad can still open it, in a small iPhone-size window. A real iPad version can come later, but it needs its own testing and screenshots.

## Step 1. Prepare the Mac

1. Install **Xcode 26 or newer** from the Mac App Store. Open it once, and let it download the iOS part.
2. Install **Flutter 3.50.4 or newer**: https://docs.flutter.dev/platform-integration/ios/setup
3. Install **CocoaPods** too, as that page says. Flutter uses it only when a package needs it.
4. Check that everything is ready:

```bash
flutter doctor
```

Fix anything marked with a red X under Flutter and Xcode. You can ignore Android here.

## Step 2. Get the project

The iPhone version is on its own branch, called `ios-version`, so the Android version stays safe. Run these one by one in Terminal:

```bash
git clone -b ios-version https://github.com/sorianojp/nay-ano-ulam.git
cd nay-ano-ulam
flutter pub get
flutter analyze
flutter test
```

All tests must pass, and `flutter analyze` must find no issues.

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

On Xcode 27, the simulator is called Device Hub, so use `open -a DeviceHub`.

## Step 4. Run it on your own iPhone (free)

1. Connect the iPhone to the Mac with a cable, and tap **Trust**.
2. On the iPhone, turn on **Settings > Privacy & Security > Developer Mode**.
3. Open the project in Xcode:

```bash
open ios/Runner.xcworkspace
```

4. Click **Runner**, then **Signing & Capabilities**. Turn on **Automatically manage signing**, and choose your own Apple Account as the team.
5. Run the app with `flutter run --release`, and choose your iPhone. Without `--release`, the app cannot be opened again from the home screen.
6. If the iPhone says the developer is not trusted, open **Settings > General > VPN & Device Management** and trust your account.

With a free account, the app stops opening after 7 days. Run it again to renew it. **Save a backup in the app first**, in case you have to install it again.

If Xcode says the app ID is not available, use a test one for now, such as `com.jps.nayanoulam.test`. Change it back before step 7.

## Step 5. Test the reminders

1. In Settings, turn on a reminder for a meal, and set the meal time so the reminder comes in a few minutes. The iPhone must ask to allow notifications **only now**, not when the app first opens.
2. Lock the iPhone and wait. The reminder must show, with a sound.
3. Try it again with the app open.
4. Mark the meal as cooked before its reminder. Check that it does the same as on Android.
5. Say no to notifications, then turn a reminder on again. The app must help you open the iPhone settings.
6. Close the app fully. The next reminder must still come.

An iPhone keeps only 64 waiting notifications for each app. This app sets 35 at most (7 days, 4 meals and 1 list reminder each day), so it fits. It adds more each time you open it.

All of this is in `lib/data/phone.dart`, and `hasAlarm` there says which phone can ring an alarm.

### A real alarm (optional, for a later version)

- **iOS 26 and newer:** Apple has **AlarmKit**, which shows a real alarm. It is written in Swift and needs `NSAlarmKitUsageDescription` in `Info.plist`, or no alarm can be set.
- **Older iPhones:** no app can open a full-screen alarm.

## Step 6. Check the pictures and words

Everything here is made already. Look at it once on the iPhone:

- **Icon and name:** check that "Nay, Ano Ulam?" is not cut off under the icon on the home screen.
- **Opening screen:** the pot, in light and in dark mode.
- **First-open pages and Settings:** "paalala" or "reminder", never "alarm".
- **Privacy page:** iCloud, and no names of other phones. Apple does not allow those in the app or on its store page (guideline 2.3.10).
- Every new text needs both languages, with `tr(filipino, english)`.

If you change the design, make the pictures again:

```bash
flutter test tool/ios_pictures_test.dart
flutter test tool/ios_screenshots_test.dart
```

## Step 7. Put it on the App Store (this part costs money)

**Cost:** the Apple Developer Program is 99 US dollars every year. If you stop paying, the app leaves the App Store.

**Apple's share:** 30% of each sale, or 15% if you join the free App Store Small Business Program. Join it before you start selling.

1. Join at https://developer.apple.com/programs/
2. In App Store Connect, accept the **Paid Apps** agreement, and add your bank and tax details. You need this to sell the app, even at ₱49.
3. Create the app with the ID `com.jps.nayanoulam`. Do this early, because the app name must not be taken.
4. Set the price, and choose the Philippines only, if you want the same as Google Play.
5. Fill in the store page:
   - **Texts and review notes:** from `store/APP_STORE.md`
   - **Privacy policy link:** https://sorianojp.github.io/nay-ano-ulam/ (merge `ios-version` into `main` first, see "Save your work")
   - **Support link:** a page where people can contact you
   - **App privacy:** the app collects nothing, so "Data Not Collected"
   - **Screenshots:** the 5 pictures in `store/screenshots/ios`. The Android ones in `promo` must not be used.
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

Stay on the `ios-version` branch while you test:

```bash
git status
git add ios lib test tool store docs IOS_GUIDE.md pubspec.lock
git commit -m "Fix the iPhone version"
git push
```

**Before you send the app to Apple:** test the Android app once more from this branch. Then ask Claude to merge `ios-version` into `main`, or do it on GitHub. The privacy page on the web follows `main`, and it must have the iPhone words before Apple reads it.

This repo is public. Never add passwords, certificates or `.p8`, `.p12` and `.mobileprovision` files.

## Using Claude Code on the Mac

Open the project folder in Claude Code, and start with this:

```text
Read IOS_GUIDE.md. Help me finish the iPhone version of this Flutter app.
Do one step at a time, then stop and tell me what to test.
Start with step 3. Do not change how the Android version works.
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
