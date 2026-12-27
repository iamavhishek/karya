import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

/// Small text that can be opened when it is a web address.
class LinkText extends StatelessWidget {
  const LinkText(this.text, {super.key});
  final String text;

  /// The address, when [text] is one and nothing else.
  static Uri? linkOf(String text) {
    final Uri? uri = Uri.tryParse(text.trim());
    final bool opens =
        uri != null &&
        const {'http', 'https'}.contains(uri.scheme) &&
        uri.host.isNotEmpty;
    return opens ? uri : null;
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = context.text.bodySmall;
    final Uri? link = linkOf(text);
    if (link == null) return Text(text, style: style);
    return Semantics(
      link: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () =>
            unawaited(launchUrl(link, mode: LaunchMode.externalApplication)),
        child: Text(text, style: style?.copyWith(color: context.colors.accent)),
      ),
    );
  }
}
