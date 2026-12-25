import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/settings.dart';
import '../../../core/network/dispatcher_api.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../../../mock/mock_backend.dart';
import '../../missions/domain/mission.dart';
import '../data/session_controller.dart';
import '../domain/session.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate() || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final l = context.l;
    String? error;
    try {
      await ref.read(sessionProvider.notifier).signIn(_username.text, _password.text);
    } on BadCredentialsException {
      error = l.badCredentials;
    } on OfflineException {
      error = l.signInOffline;
    } catch (_) {
      error = l.serverBusy;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final session = ref.watch(sessionProvider);
    final isMock = ref.watch(configProvider).isMock;
    String? required(String? v) => (v ?? '').trim().isEmpty ? l.fieldRequired : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: statusBarOn(c.main),
        child: Scaffold(
          backgroundColor: c.main,
          body: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageWidth(
                          max: 560,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: _LanguageSwitch()),
                                const SizedBox(height: 20),
                                const _Brand(),
                                const SizedBox(height: 18),
                                Text(l.tagline,
                                    style: context.text.titleMedium!.copyWith(color: c.onMain)),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Material(
                            color: c.ground,
                            shape: const BeveledRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
                            child: PageWidth(
                              max: 560,
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                    24, 34, 24, 24 + MediaQuery.paddingOf(context).bottom),
                                child: AutofillGroup(
                                  child: Form(
                                    key: _form,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Text(l.signInTitle, style: context.text.headlineMedium),
                                        if (session is SignedOut && session.expired) ...[
                                          const SizedBox(height: 12),
                                          IconLine(MsIcons.lock, l.sessionExpired),
                                        ],
                                        const SizedBox(height: 20),
                                        TextFormField(
                                          key: const Key('username'),
                                          controller: _username,
                                          decoration: InputDecoration(labelText: l.username),
                                          style: context.text.titleMedium,
                                          autofillHints: const [AutofillHints.username],
                                          textInputAction: TextInputAction.next,
                                          autocorrect: false,
                                          validator: required,
                                        ),
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          key: const Key('password'),
                                          controller: _password,
                                          obscureText: _hidden,
                                          decoration: InputDecoration(
                                            labelText: l.password,
                                            suffixIcon: IconButton(
                                              tooltip: _hidden ? l.showPassword : l.hidePassword,
                                              onPressed: () => setState(() => _hidden = !_hidden),
                                              icon: Icon(_hidden ? MsIcons.show : MsIcons.hide),
                                            ),
                                          ),
                                          style: context.text.titleMedium,
                                          autofillHints: const [AutofillHints.password],
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          onFieldSubmitted: (_) => _submit(),
                                          validator: required,
                                        ),
                                        if (_error != null) ...[
                                          const SizedBox(height: 14),
                                          Semantics(
                                            liveRegion: true,
                                            child: IconLine(MsIcons.alert, _error!,
                                                color: c.dangerText),
                                          ),
                                        ],
                                        const SizedBox(height: 20),
                                        BusyButton(
                                            key: const Key('sign-in'),
                                            label: l.signIn,
                                            icon: MsIcons.lock,
                                            busy: _busy,
                                            onPressed: _submit),
                                        if (isMock) ...[
                                          const SizedBox(height: 28),
                                          const Perforation(),
                                          const SizedBox(height: 18),
                                          Text(l.mockAccounts, style: context.text.bodySmall),
                                          const SizedBox(height: 12),
                                          for (final account in MockBackend.workers.entries)
                                            Padding(
                                              padding: const EdgeInsets.only(bottom: 10),
                                              child: _MockAccount(
                                                account.value,
                                                onTap: () => setState(() {
                                                  _username.text = account.key;
                                                  _password.text = MockBackend.password;
                                                  _error = null;
                                                }),
                                              ),
                                            ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}

/// The name, printed on a luggage label that hangs from the edge of the screen.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    return LuggageLabel(
      color: c.accent,
      bandWidth: 58,
      cut: 30,
      hole: 9,
      ring: c.onAccent,
      cord: c.onMain,
      padding: const EdgeInsetsDirectional.fromSTEB(2, 14, 24, 14),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l.appName,
                style: context.text.displaySmall!.copyWith(color: c.onAccent, fontSize: 40)),
            const SizedBox(width: 16),
            Icon(MsIcons.mark, size: 52, color: c.onAccent),
          ],
        ),
      ),
    );
  }
}

class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  static const names = {'fr': 'Français', 'en': 'English', 'ar': 'العربية'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ms;
    return Wrap(
      children: [
        for (final e in names.entries)
          TextButton(
            onPressed: () => ref.read(settingsProvider.notifier).setLanguage(e.key),
            style: TextButton.styleFrom(
                foregroundColor: c.onMain, padding: const EdgeInsets.symmetric(horizontal: 12)),
            child: Semantics(
              selected: context.language == e.key,
              child: Text(e.value,
                  style: context.text.labelMedium!.copyWith(
                    color: c.onMain,
                    decoration: context.language == e.key ? TextDecoration.underline : null,
                    decorationColor: c.onMain,
                    decorationThickness: 2,
                  )),
            ),
          ),
      ],
    );
  }
}

class _MockAccount extends StatelessWidget {
  const _MockAccount(this.worker, {required this.onTap});

  final Worker worker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: context.ms.surface,
        shape: LuggageLabelBorder(
            cut: 16, hole: 0, side: BorderSide(color: context.ms.line, width: 1.5)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('mock-${worker.role.name}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                IconChip(roleIcon(worker.role)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(roleLabel(context, worker.role), style: context.text.titleMedium),
                      Text(worker.site, style: context.text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

IconData roleIcon(WorkerRole role) => switch (role) {
      WorkerRole.driver => MsIcons.driver,
      WorkerRole.picker => MsIcons.picker,
      WorkerRole.hotel => MsIcons.hotel,
    };

String roleLabel(BuildContext context, WorkerRole role) => switch (role) {
      WorkerRole.driver => context.l.roleDriver,
      WorkerRole.picker => context.l.rolePicker,
      WorkerRole.hotel => context.l.roleHotel,
    };
