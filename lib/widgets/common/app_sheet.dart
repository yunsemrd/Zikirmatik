import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../languages.dart';
import '../../theme/app_theme.dart';

final Expando<bool> _sheetKilidi = Expando<bool>('sheet_kilidi');

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
  double heightFactor = 0.78,
}) async {
  final anahtar =
      ModalRoute.of(context) ?? Navigator.of(context, rootNavigator: false);
  if (_sheetKilidi[anahtar] == true) {
    return null;
  }
  _sheetKilidi[anahtar] = true;
  try {
    return await showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withAlpha(190),
    builder: (sheetContext) {
      final size = MediaQuery.sizeOf(sheetContext);
      final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
      final padding = MediaQuery.paddingOf(sheetContext);
      final altBosluk = viewInsets.bottom > 0
          ? 0.0
          : MediaQuery.viewPaddingOf(sheetContext).bottom;
      final available = math.max(
        0.0,
        size.height - viewInsets.bottom - padding.top - 16,
      );
      final height = math.min(
        available,
        math.max(240.0, math.min(size.height * heightFactor, available)),
      );

      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: RepaintBoundary(
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
              border: const Border(
                top: BorderSide(color: AppColors.borderStrong),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 10, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              textDirection: metinYonu,
                              style: Theme.of(sheetContext)
                                  .textTheme
                                  .titleLarge,
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                subtitle,
                                textDirection: metinYonu,
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(sheetContext)
                            .closeButtonTooltip,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: altBosluk),
                    child: MediaQuery.removePadding(
                      context: sheetContext,
                      removeBottom: altBosluk > 0,
                      child: RepaintBoundary(child: builder(sheetContext)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  } finally {
    _sheetKilidi[anahtar] = false;
  }
}
