import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/workspace.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../domain/mission_action.dart';

class IssueScreen extends ConsumerStatefulWidget {
  const IssueScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<IssueScreen> createState() => _IssueScreenState();
}

class _IssueScreenState extends ConsumerState<IssueScreen> {
  final _note = TextEditingController();
  IssueReason? _reason;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    final workspace = await ref.read(workspaceProvider.future);
    await workspace.act(widget.id, ActionType.reportIssue,
        {'reason': _reason!.name, if (_note.text.trim().isNotEmpty) 'note': _note.text.trim()});
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.issueTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: PageWidth(
          child: Column(
            children: [
              Sheet(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (final r in IssueReason.values)
                      ChoiceRow(
                        key: Key('issue-${r.name}'),
                        label: issueLabel(l, r.name),
                        selected: r == _reason,
                        onTap: () => setState(() => _reason = r),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _note,
                maxLength: 300,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                style: context.text.bodyLarge,
                decoration: InputDecoration(labelText: l.issueNote, alignLabelWithHint: true),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ActionBar(
          child: BusyButton(
        key: const Key('issue-send'),
        label: l.issueSend,
        icon: MsIcons.send,
        busy: _busy,
        onPressed: _reason == null ? null : _send,
      )),
    );
  }
}
