import 'package:material_ui/material_ui.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';

/// Modal dari pola artboard Komponen: judul 16/700, isi 14 `ink-2`, kaki
/// berlatar `canvas` dengan tombol rata kanan. Satu-satunya yang berbayangan.
class AppModal extends StatelessWidget {
  const AppModal({
    super.key,
    required this.title,
    this.body,
    this.actions = const [],
  });

  final String title;
  final Widget? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.line),
              boxShadow: AppShadows.modal,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: AppText.sized(16, weight: FontWeight.w700),
                          ),
                        ),
                        if (body != null) ...[
                          const SizedBox(height: 6),
                          DefaultTextStyle.merge(
                            style: AppText.sized(
                              14,
                              color: AppColors.ink2,
                              height: 1.5,
                            ),
                            child: body!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (actions.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.canvas,
                        border: Border(top: BorderSide(color: AppColors.line)),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 10,
                        runSpacing: 10,
                        children: actions,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tampilkan [AppModal]. [dismissible] false untuk modal yang wajib dijawab
/// (contoh Waktu Habis).
Future<T?> showAppModal<T>(
  BuildContext context, {
  required String title,
  Widget? body,
  List<Widget> Function(BuildContext dialogContext)? actions,
  bool dismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'Tutup',
    barrierColor: const Color(0x8C0F172A),
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (dialogContext, _, _) => PopScope(
      canPop: dismissible,
      child: AppModal(
        title: title,
        body: body,
        actions: actions?.call(dialogContext) ?? const [],
      ),
    ),
    transitionBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

/// Lembar bawah (mobile), contoh Daftar Soal: radius atas 8px, pegangan
/// `line-strong`, judul dan isi yang bisa digulir.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  Widget? trailing,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    barrierColor: const Color(0x8C0F172A),
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.lineStrong,
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppText.sized(17, weight: FontWeight.w700),
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          Flexible(child: SingleChildScrollView(child: builder(sheetContext))),
        ],
      ),
    ),
  );
}
