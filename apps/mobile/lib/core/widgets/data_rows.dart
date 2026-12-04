import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';
import 'app_surface.dart';
import 'player_widgets.dart';

class StatMetric extends StatelessWidget {
  const StatMetric({
    super.key,
    required this.label,
    required this.value,
    this.caption,
  });

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppSurface(
      variant: AppSurfaceVariant.paper,
      padding: EdgeInsets.symmetric(horizontal: t.space3, vertical: t.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: t.captionStyle.copyWith(
              letterSpacing: 0.4,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: t.space1),
          Text(value, style: t.tabularNumericHeadline),
          if (caption != null) ...[
            SizedBox(height: t.space1),
            Text(caption!, style: t.captionStyle),
          ],
        ],
      ),
    );
  }
}

class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    super.key,
    required this.rank,
    required this.displayName,
    required this.rating,
    required this.recordText,
    this.isCurrentUser = false,
    this.isProvisional = false,
  });

  final int rank;
  final String displayName;
  final int rating;
  final String recordText;
  final bool isCurrentUser;
  final bool isProvisional;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppSurface(
      variant: isCurrentUser
          ? AppSurfaceVariant.raised
          : AppSurfaceVariant.paper,
      borderColor: isCurrentUser ? t.accent : t.border,
      padding: EdgeInsets.symmetric(horizontal: t.space3, vertical: t.space3),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              '#$rank',
              style: t.tabularNumericTitle.copyWith(
                color: rank <= 3 ? t.accent : t.textSecondary,
              ),
            ),
          ),
          PlayerAvatar(name: displayName, size: 36),
          SizedBox(width: t.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelStyle,
                      ),
                    ),
                    if (isCurrentUser) ...[
                      SizedBox(width: t.space2),
                      Text(
                        'You',
                        style: t.captionStyle.copyWith(
                          color: t.accent,
                          fontSize: 11,
                          letterSpacing: 0.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  isProvisional ? '$recordText • Provisional' : recordText,
                  style: t.captionStyle,
                ),
              ],
            ),
          ),
          Text(
            '$rating',
            style: t.tabularNumericTitle.copyWith(color: t.textPrimary),
          ),
        ],
      ),
    );
  }
}

class MatchHistoryRow extends StatelessWidget {
  const MatchHistoryRow({
    super.key,
    required this.opponentName,
    required this.outcomeLabel,
    required this.playedAtLabel,
    required this.isWin,
    required this.isDraw,
    this.onTap,
  });

  final String opponentName;
  final String outcomeLabel;
  final String playedAtLabel;
  final bool isWin;
  final bool isDraw;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final Color outcomeColor = isWin
        ? t.win
        : isDraw
        ? t.draw
        : t.danger;

    return AppSurface(
      variant: AppSurfaceVariant.paper,
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: t.space3, vertical: t.space3),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: outcomeColor,
              borderRadius: BorderRadius.circular(t.radiusXs),
            ),
          ),
          SizedBox(width: t.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'vs $opponentName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelStyle,
                ),
                const SizedBox(height: 2),
                Text(playedAtLabel, style: t.captionStyle),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: t.space2 + 2,
              vertical: t.space1,
            ),
            decoration: BoxDecoration(
              color: t.recessedSurface,
              borderRadius: BorderRadius.circular(t.radiusXs),
              border: Border.all(
                color: outcomeColor.withValues(alpha: 0.45),
                width: 1,
              ),
            ),
            child: Text(
              outcomeLabel,
              style: t.captionStyle.copyWith(
                color: outcomeColor,
                fontSize: 11,
                letterSpacing: 0.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
