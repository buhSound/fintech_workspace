import 'package:fintech_workspace/viewmodels/subscription_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/language_toggle_button.dart';
import '../widgets/subscription_card.dart';
import 'add_subscription_screen.dart';
import 'evaluation_screen.dart';
import 'subscription_detail_screen.dart';

class MasterListScreen extends StatelessWidget {
    const MasterListScreen({super.key});

    String _formatCLP(int amount) {
        final str = amount.toString().replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                (Match m) => '${m[1]}.',
        );
        return '\$ $str';
    }

    @override
    Widget build(BuildContext context) {
        final subscriptionVM = context.watch<SubscriptionViewModel>();
        final totalGasto = subscriptionVM.totalMonthlyCost;
        final colorScheme = Theme.of(context).colorScheme;
        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
            appBar: AppBar(
                title: Text(
                    l10n.mySubscriptionsTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                centerTitle: false,
                elevation: 0,
                actions: [
                    const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Center(child: LanguageToggleButton()),
                    ),
                    IconButton(
                        icon: const Icon(Icons.rate_review),
                        onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const EvaluationScreen(),
                                ),
                            );
                        },
                        tooltip: l10n.evaluateAppTooltip,
                    ),
                    IconButton(
                        icon: const Icon(Icons.exit_to_app),
                        onPressed: () => context.read<AuthViewModel>().logout(),
                        tooltip: l10n.logoutTooltip,
                    ),
                ],
            ),
            body: Column(
                children: [
                    Container(
                        padding: const EdgeInsets.all(24.0),
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(32),
                            ),
                        ),
                        child: Column(
                            children: [
                                Text(
                                    l10n.totalMonthlySpend,
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: colorScheme.onPrimaryContainer,
                                        letterSpacing: 0.8,
                                    ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                    _formatCLP(totalGasto),
                                    style: TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onPrimaryContainer,
                                    ),
                                ),
                            ],
                        ),
                    ),
                    if (subscriptionVM.errorMessage != null)
                        Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    color: colorScheme.errorContainer,
                                    borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                    children: [
                                        Icon(
                                            Icons.cloud_off,
                                            color: colorScheme.onErrorContainer,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                            child: Text(
                                                subscriptionVM.errorMessage!,
                                                style: TextStyle(
                                                    color: colorScheme.onErrorContainer,
                                                    fontSize: 13,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    const SizedBox(height: 16),
                    Expanded(
                        child: _buildListBody(context, subscriptionVM, colorScheme, l10n),
                    ),
                ],
            ),
            floatingActionButton: FloatingActionButton.extended(
                onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AddSubscriptionScreen(),
                        ),
                    );
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.newSubscriptionFab),
            ),
        );
    }

    Widget _buildListBody(
        BuildContext context,
        SubscriptionViewModel subscriptionVM,
        ColorScheme colorScheme,
        AppLocalizations l10n,
        ) {
        if (subscriptionVM.isLoading) {
            return Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(l10n.syncingWithCloud),
                    ],
                ),
            );
        }

        final subscriptions = subscriptionVM.subscriptions;

        if (subscriptions.isEmpty) {
            return Center(
                child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(
                                Icons.subscriptions_outlined,
                                size: 64,
                                color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 16),
                            Text(
                                l10n.noSubscriptionsTitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                                l10n.noSubscriptionsSubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: colorScheme.onSurfaceVariant),
                            ),
                        ],
                    ),
                ),
            );
        }

        return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            itemCount: subscriptions.length,
            itemBuilder: (context, index) {
                final subscription = subscriptions[index];

                return Dismissible(
                    key: Key(subscription.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24.0),
                        margin: const EdgeInsets.only(bottom: 16.0),
                        decoration: BoxDecoration(
                            color: colorScheme.error,
                            borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white, size: 28),
                    ),
                    onDismissed: (direction) {
                        context
                            .read<SubscriptionViewModel>()
                            .removeSubscription(subscription.id);

                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(l10n.subscriptionDeleted(subscription.name)),
                                action: SnackBarAction(
                                    label: l10n.undoAction,
                                    onPressed: () {
                                        context
                                            .read<SubscriptionViewModel>()
                                            .addSubscription(subscription);
                                    },
                                ),
                            ),
                        );
                    },
                    child: SubscriptionCard(
                        subscription: subscription,
                        onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => SubscriptionDetailScreen(
                                        subscription: subscription,
                                    ),
                                ),
                            );
                        },
                    ),
                );
            },
        );
    }
}