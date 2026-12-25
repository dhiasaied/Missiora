import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../features/missions/domain/mission.dart';
import '../../features/missions/domain/mission_action.dart';
import '../../l10n/app_localizations.dart';
import '../database/app_database.dart';
import '../theme/palette.dart';
import '../theme/ms_icons.dart';

extension Localized on BuildContext {
  L10n get l => L10n.of(this);
  String get language => Localizations.localeOf(this).languageCode;
  String tr(LocalizedText text) => text.of(language);
}

/// Times use Western digits in the three languages, as on the paperwork.
String clock(DateTime time) => intl.DateFormat('HH:mm', 'en').format(time.toLocal());

String dayAndClock(BuildContext context, DateTime time) {
  final local = time.toLocal();
  final format = intl.DateFormat.MMMd(context.language)..useNativeDigits = false;
  return '${format.format(local)}, ${clock(local)}';
}

String window(Mission m) => '${clock(m.windowStart)} – ${clock(m.windowEnd)}';

/// Keeps codes, times and phone numbers in order inside Arabic text.
String ltr(String text) => '\u2066$text\u2069';

(IconData, String) statusLabel(L10n l, MissionStatus s) => switch (s) {
      MissionStatus.assigned => (MsIcons.assigned, l.statusAssigned),
      MissionStatus.accepted => (MsIcons.accepted, l.statusAccepted),
      MissionStatus.inProgress => (MsIcons.inProgress, l.statusInProgress),
      MissionStatus.issue => (MsIcons.issue, l.statusIssue),
      MissionStatus.completed => (MsIcons.selected, l.statusCompleted),
      MissionStatus.cancelled => (MsIcons.cancelled, l.statusCancelled),
      MissionStatus.reassigned => (MsIcons.reassigned, l.statusReassigned),
    };

Color statusColor(MsColors c, MissionStatus s) => switch (s) {
      MissionStatus.issue => c.dangerText,
      MissionStatus.completed => c.success,
      MissionStatus.inProgress || MissionStatus.assigned => c.mainText,
      _ => c.inkSoft,
    };

String priorityLabel(L10n l, MissionPriority p) => switch (p) {
      MissionPriority.low => l.priorityLow,
      MissionPriority.normal => l.priorityNormal,
      MissionPriority.high => l.priorityHigh,
      MissionPriority.urgent => l.priorityUrgent,
    };

String issueLabel(L10n l, String? reason) => switch (IssueReason.values.asNameMap()[reason]) {
      IssueReason.nobodyThere => l.issueNobodyThere,
      IssueReason.wrongAddress => l.issueWrongAddress,
      IssueReason.damaged => l.issueDamaged,
      IssueReason.missingItem => l.issueMissingItem,
      IssueReason.noAccess => l.issueNoAccess,
      _ => l.issueOther,
    };

String actionLabel(L10n l, ActionType type) => switch (type) {
      ActionType.accept => l.actionAccept,
      ActionType.start => l.actionStart,
      ActionType.scan => l.actionScan,
      ActionType.reportIssue => l.actionReportIssue,
      ActionType.proof => l.actionProof,
      ActionType.complete => l.actionComplete,
    };

(IconData, String) outboxLabel(L10n l, OutboxState s) => switch (s) {
      OutboxState.pending => (MsIcons.clock, l.statePending),
      OutboxState.sending => (MsIcons.upload, l.stateSending),
      OutboxState.conflict => (MsIcons.conflict, l.stateConflict),
      OutboxState.rejected => (MsIcons.blocked, l.stateRejected),
      OutboxState.done => (MsIcons.selected, l.stateDone),
      OutboxState.discarded => (MsIcons.archive, l.stateDiscarded),
    };
