import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/config/app_config.dart';
import 'core/storage/token_storage.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/exam_session_repository.dart';
import 'data/repositories/skd_repository.dart';
import 'features/config_missing_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');

  if (!AppConfig.isConfigured) {
    runApp(const ConfigMissingApp());
    return;
  }

  final tokens = SecureTokenStorage();
  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, tokenStorage: tokens);

  runApp(
    LatihTryoutApp(
      api: api,
      authRepository: AuthRepository(
        api: api,
        tokens: tokens,
        deviceName: _deviceName(),
      ),
      skdRepository: SkdRepository(api),
      examSessionRepository: ExamSessionRepository(api),
    ),
  );
}

/// Nama token di server (`device_name`), contoh "Latih Tryout (android)".
String _deviceName() => kIsWeb
    ? 'Latih Tryout (web)'
    : 'Latih Tryout (${defaultTargetPlatform.name})';
