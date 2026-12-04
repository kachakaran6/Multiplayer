import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/widgets/widgets.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return ListView(
      padding: EdgeInsets.all(t.space4),
      children: [
        Text('Rankings', style: t.displayStyle),
        SizedBox(height: t.space1),
        Text(
          'Global platform rankings reflect Tic Tac Toe performance in V1.',
          style: t.bodyStyle.copyWith(color: t.textSecondary),
        ),
        SizedBox(height: t.space5),
        const AppStatePanel(
          kind: AppFeedbackKind.empty,
          title: 'No ranked matches yet',
          message: 'Rankings will appear as players complete ranked matches.',
        ),
      ],
    );
  }
}
