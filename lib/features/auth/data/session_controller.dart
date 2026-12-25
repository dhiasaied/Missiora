import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/dispatcher_api.dart';
import '../domain/session.dart';

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    unawaited(_restore());
    return const SessionRestoring();
  }

  /// Opens the last session without the network: a worker who starts the day in
  /// a basement still sees the missions.
  Future<void> _restore() async {
    try {
      final vault = ref.read(vaultProvider);
      final worker = await vault.worker();
      final tokens = await vault.tokens();
      if (worker == null || tokens == null) {
        state = const SignedOut();
        return;
      }
      ref.read(backendProvider).resume(worker, tokens);
      state = SignedIn(worker);
    } catch (_) {
      // Unreadable secure storage: ask to sign in again.
      state = const SignedOut();
    }
  }

  /// Throws an [ApiException] when it fails.
  Future<void> signIn(String username, String password) async {
    final result = await ref.read(backendProvider).api.signIn(username.trim(), password);
    final vault = ref.read(vaultProvider);
    await vault.saveTokens(result.tokens);
    await vault.saveWorker(result.worker);
    state = SignedIn(result.worker);
  }

  Future<void> signOut() async {
    final api = ref.read(backendProvider).api;
    try {
      await api.signOut().timeout(const Duration(seconds: 4));
    } catch (_) {
      // The session ends on the phone even if the server cannot be told.
    }
    await ref.read(vaultProvider).clear();
    state = const SignedOut();
  }

  Future<void> expire() async {
    if (state is! SignedIn) return;
    await ref.read(vaultProvider).clear();
    state = const SignedOut(expired: true);
  }
}
