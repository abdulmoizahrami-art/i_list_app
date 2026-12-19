import 'package:flutter/material.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openExternalUrl(BuildContext context, Uri uri) async {
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (launched || !context.mounted) return;
  } catch (error, stack) {
    AppLog.error(
      AppLog.listDetails,
      'Failed to open $uri',
      error: error,
      stackTrace: stack,
    );
  }

  if (!context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.l10n.openLinkError)));
}
