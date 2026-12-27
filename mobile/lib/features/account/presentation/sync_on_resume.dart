import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/content_providers.dart';
import 'account_providers.dart';

/// Checks for new learning content (once a day) and syncs when the app starts and whenever it returns to the foreground
/// (only if signed in; offline failures are silent and retried next time).
class SyncOnResume extends ConsumerStatefulWidget {
  const SyncOnResume({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SyncOnResume> createState() => _SyncOnResumeState();
}

class _SyncOnResumeState extends ConsumerState<SyncOnResume> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _sync);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(authControllerProvider.future);
      _sync();
    });
  }

  void _sync() {
    if (!mounted) return;
    ref.read(syncControllerProvider.notifier).syncNow();
    unawaited(ref.read(contentUpdateProvider.notifier).autoCheck());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
