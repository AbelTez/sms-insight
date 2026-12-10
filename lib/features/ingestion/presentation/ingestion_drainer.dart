import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';

/// Imports whatever the platform receiver staged, on launch and on every
/// resume.
///
/// Reception and import are deliberately decoupled: the receiver stages
/// messages whenever they arrive, including while the app is closed, and this
/// drains the queue when the app is in front of the user. Resume is the
/// trigger because the permission can also change while the app is away.
class IngestionDrainer extends ConsumerStatefulWidget {
  const IngestionDrainer({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<IngestionDrainer> createState() => _IngestionDrainerState();
}

class _IngestionDrainerState extends ConsumerState<IngestionDrainer>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(ref.read(notificationServiceProvider).initialise());
    _drain();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // The user may have changed the permission in system settings.
    ref.invalidate(ingestionCapabilityProvider);
    _drain();
  }

  Future<void> _drain() async {
    try {
      // Before importing: a message arriving in this same pass may be filed
      // by a rule, and a rule points at a category that has to exist.
      await ref.read(categoryRepositoryProvider).ensureDefaults();
      await ref.read(drainStagedMessagesProvider)();
      // Before delivering: a bundle can lapse with no message arriving at
      // all, so the sweep has to run on its own schedule rather than in
      // response to one.
      await ref.read(generateExpiryAlertsProvider)();
      // After the import, because the message that just arrived is usually
      // the spend being warned about.
      await ref.read(generateBudgetAlertsProvider)();
      // Once the new month has started: the first time the app is opened in
      // it, the finished month is announced.
      await ref.read(generateMonthStartAlertProvider)();
      // Immediately after, so anything recorded just now is announced
      // rather than waiting for the next launch.
      await ref.read(deliverAlertsProvider)();
      // Last, so a bundle is announced as lapsed before it is removed. The
      // alert is a record of its own and outlives the reading it came from.
      await ref.read(packageRepositoryProvider).purgeExpired();
    } on Object {
      // Staged messages are only acknowledged once stored, so anything that
      // fails here is retried on the next resume. Failing to import is never
      // a reason to fail to start.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
