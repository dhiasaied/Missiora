enum ServerLink {
  /// No exchange has finished yet.
  unknown,
  online,
  offline,

  /// The server answers but cannot take requests now.
  busy,
  signInNeeded,
}

class SyncStatus {
  const SyncStatus({this.busy = false, this.link = ServerLink.unknown, this.lastSuccess});

  final bool busy;
  final ServerLink link;
  final DateTime? lastSuccess;

  SyncStatus copyWith({bool? busy, ServerLink? link}) => SyncStatus(
        busy: busy ?? this.busy,
        link: link ?? this.link,
        lastSuccess: lastSuccess,
      );
}
