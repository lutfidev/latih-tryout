import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';
import 'app_alert.dart';
import 'app_button.dart';

/// Indikator memuat di tengah area konten.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label = 'Memuat…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(label, style: AppText.sized(14, color: AppColors.ink2)),
        ],
      ),
    );
  }
}

/// Pesan error dengan tombol "Coba lagi".
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppAlert.text(message, tone: AppAlertTone.danger),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: 'Coba lagi',
                variant: AppButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
