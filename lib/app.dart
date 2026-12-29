import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ui/core/theme/mizan_theme.dart';
import 'ui/features/app_shell/view_models/mizan_view_model.dart';
import 'ui/features/app_shell/views/app_shell_screen.dart';
import 'ui/features/auth/views/login_screen.dart';

class MizanApp extends StatefulWidget {
  const MizanApp({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<MizanApp> createState() => _MizanAppState();
}

class _MizanAppState extends State<MizanApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh midnight daily meal checklist auto-reset & probe LAN reconnect.
      widget.viewModel.refreshTodayDate();
      unawaited(widget.viewModel.probeAndAutoSync());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final locale = Locale(vm.locale.code);
        MizanColors.isDark = vm.isDarkMode;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: vm.locale.isRtl ? 'ميزان' : 'Mizan',
          theme: MizanTheme.buildTheme(isDark: vm.isDarkMode),
          locale: locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: KeyedSubtree(
            key: ValueKey(vm.themeMode),
            child: !vm.isInitialized
                ? Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(
                        color: MizanColors.emerald,
                      ),
                    ),
                  )
                : (vm.currentMember == null
                      ? LoginScreen(viewModel: vm)
                      : AppShellScreen(viewModel: vm)),
          ),
        );
      },
    );
  }
}
