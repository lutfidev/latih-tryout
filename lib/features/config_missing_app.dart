import 'package:material_ui/material_ui.dart';

import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';
import '../widgets/app_alert.dart';

/// Aplikasi dibangun tanpa `--dart-define=API_BASE_URL`.
class ConfigMissingApp extends StatelessWidget {
  const ConfigMissingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Latih Tryout',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Alamat server belum diatur',
                  style: AppText.sized(20, weight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                AppAlert.text(
                  'Build ulang aplikasi dengan --dart-define=API_BASE_URL=https://server-anda/api/v1.',
                  tone: AppAlertTone.danger,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
