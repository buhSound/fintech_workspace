import 'package:flutter/material.dart';

import '../../domain/models/subscription.dart';
import '../../l10n/app_localizations.dart';

class SubscriptionCard extends StatelessWidget {
    final Subscription subscription;
    final VoidCallback onTap;

    const SubscriptionCard({
        super.key,
        required this.subscription,
        required this.onTap,
    });

    String _formatCLP(int amount) {
        final str = amount.toString().replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                (Match m) => '${m[1]}.',
        );
        return '\$ $str';
    }

    String _billingSubtitle(AppLocalizations l10n, int days) {
        if (days == 0) return l10n.billingToday;
        if (days == 1) return l10n.billingTomorrow;
        return l10n.billingInDays(days);
    }

    @override
    Widget build(BuildContext context) {
        final theme = Theme.of(context);
        final l10n = AppLocalizations.of(context)!;
        final isShared = subscription.sharedWith.isNotEmpty;

        return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            child: InkWell(
                onTap: onTap,
                child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                        children: [
                            Hero(
                                tag: subscription.id,
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                        subscription.logoAssetPath,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                            width: 56,
                                            height: 56,
                                            color: theme.colorScheme.surfaceContainerHighest,
                                            child: const Icon(Icons.image_not_supported),
                                        ),
                                    ),
                                ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        Text(
                                            subscription.name,
                                            style: theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                            _billingSubtitle(l10n, subscription.daysUntilBilling),
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                                color: theme.colorScheme.onSurfaceVariant,
                                            ),
                                        ),
                                        if (isShared) ...[
                                            const SizedBox(height: 4),
                                            Row(
                                                children: [
                                                    Icon(
                                                        Icons.group,
                                                        size: 14,
                                                        color: theme.colorScheme.secondary,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                        l10n.sharedCountBadge(
                                                            subscription.sharedWith.length + 1,
                                                        ),
                                                        style: theme.textTheme.labelSmall?.copyWith(
                                                            color: theme.colorScheme.secondary,
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ],
                                    ],
                                ),
                            ),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                    Text(
                                        _formatCLP(subscription.monthlyCost),
                                        style: theme.textTheme.titleMedium?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                        ),
                                    ),
                                    const SizedBox(height: 4),
                                    Icon(
                                        Icons.chevron_right,
                                        color: theme.colorScheme.onSurfaceVariant,
                                        size: 20,
                                    ),
                                ],
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}