import 'package:fintech_workspace/ui/screens/master_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'login_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthViewModel>().checkExistingSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final l10n = AppLocalizations.of(context)!;

    final Widget activeScreen;

    if (vm.isCheckingSession) {
      activeScreen = Scaffold(
        key: const ValueKey('checking_session'),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.checkingSecureSession),
            ],
          ),
        ),
      );
    } else if (vm.isAuthenticated) {
      activeScreen = const KeyedSubtree(
        key: ValueKey('master_list'),
        child: MasterListScreen(),
      );
    } else {
      activeScreen = const KeyedSubtree(
        key: ValueKey('login'),
        child: LoginScreen(),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: activeScreen,
    );
  }
}