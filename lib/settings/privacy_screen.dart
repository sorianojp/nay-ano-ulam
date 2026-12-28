import 'package:material_ui/material_ui.dart';

import '../data/phone.dart';
import '../widgets/bar_title.dart';
import '../words.dart';

/// The stores need this inside the app too. docs/index.html says the same for
/// both phones, so change them together.
List<(String, String)> get _parts => [
  (
    tr('Walang kinokolektang data', 'We do not collect data'),
    tr(
      'Walang account, ads o tracking ang app. Hindi ito kumokonekta sa '
          'internet, kaya walang napupunta sa gumawa ng app.',
      'The app has no accounts, ads or tracking. It does not connect to '
          'the internet, so nothing is sent to the developer.',
    ),
  ),
  (
    tr('Ano ang nasa phone', 'What stays on your phone'),
    tr(
      'Ang mga ulam, plano, boto, naitalang luto at settings ninyo. Naka-save '
          'lang ang mga ito sa phone na ito.',
      'Your dishes, meal plans, family votes, cooking records and '
          'settings. The app saves them only on this phone.',
    ),
  ),
  (
    tr('Kapag kayo ang nagpadala', 'When you choose to share'),
    tr(
      'Kapag ipinadala ninyo ang botohan o nag-save kayo ng backup, kayo ang '
          'pipili kung saan ito mapupunta, tulad ng Messenger o Google Drive. '
          'Ang privacy policy na ng app na iyon ang masusunod.',
      'When you send a family vote or save a backup file, you choose '
          'where it goes, such as Messenger or Google Drive. The privacy '
          'policy of that app or service then applies.',
    ),
  ),
  if (hasAlarm) ..._android else ..._iPhone,
];

List<(String, String)> get _android => [
  (
    tr('Backup ng Android', 'Android backup'),
    tr(
      'Kung naka-on ang backup sa settings ng phone, puwedeng i-save ng Android '
          'ang laman ng app sa sarili ninyong Google account. Hindi ito '
          'nakikita ng gumawa ng app.',
      'If backup is turned on in the phone settings, Android may save '
          'the app data to your own Google account. The developer cannot see '
          'it.',
    ),
  ),
  (
    tr('Mga pahintulot', 'Permissions'),
    tr(
      'Notification at alarm lang ang hinihingi ng app, para sa paalala bago '
          'kumain. Puwede itong patayin sa Settings.',
      'The app asks only to show notifications and alarms, to remind you '
          'before meals. You can turn them off in Settings.',
    ),
  ),
  (
    tr('Pagbura ng data', 'Deleting your data'),
    tr(
      'I-uninstall ang app, o burahin ang data nito sa settings ng phone. Kayo '
          'ang magbubura ng mga backup na kayo ang nag-save.',
      'Uninstall the app, or clear its data in the phone settings. '
          'Delete any backup files you saved yourself.',
    ),
  ),
  (
    tr('May tanong?', 'Questions?'),
    tr(
      'Nasa page ng app sa Google Play ang email para sa mga tanong.',
      'The email for questions is on the Google Play page of the app.',
    ),
  ),
];

/// Apple does not allow the names of other phones inside the app.
List<(String, String)> get _iPhone => [
  (
    tr('Backup sa iCloud', 'iCloud backup'),
    tr(
      'Kung naka-on ang iCloud Backup sa settings ng iPhone, puwede nitong '
          'i-save ang laman ng app sa sarili ninyong iCloud. Hindi ito '
          'nakikita ng gumawa ng app.',
      'If iCloud Backup is turned on in the iPhone settings, your iPhone may '
          'save the app data to your own iCloud. The developer cannot see '
          'it.',
    ),
  ),
  (
    tr('Mga pahintulot', 'Permissions'),
    tr(
      'Notification lang ang hinihingi ng app, para sa paalala bago kumain. '
          'Puwede itong patayin sa Settings.',
      'The app asks only to show notifications, to remind you before meals. '
          'You can turn them off in Settings.',
    ),
  ),
  (
    tr('Pagbura ng data', 'Deleting your data'),
    tr(
      'I-delete ang app sa iPhone. Kayo ang magbubura ng mga backup na kayo '
          'ang nag-save.',
      'Delete the app from your iPhone. Delete any backup files you saved '
          'yourself.',
    ),
  ),
  (
    tr('May tanong?', 'Questions?'),
    tr(
      'Nasa page ng app sa App Store ang email para sa mga tanong.',
      'The email for questions is on the App Store page of the app.',
    ),
  ),
];

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const BarTitle('Privacy policy')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, (title, body)) in _parts.indexed) ...[
                      if (i > 0) const SizedBox(height: 20),
                      Semantics(
                        header: true,
                        child: Text(title, style: theme.textTheme.titleMedium),
                      ),
                      const SizedBox(height: 4),
                      Text(body, style: theme.textTheme.bodyLarge),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              tr(
                'Nay, Ano Ulam? • Disyembre 27, 2026',
                'Nay, Ano Ulam? • December 27, 2026',
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
