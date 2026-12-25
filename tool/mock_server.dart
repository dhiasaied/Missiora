// MOCK Dispatcher server for local development.
//
//   dart run tool/mock_server.dart [port]
//
// Speaks the contract in docs/api/contract.ts over HTTP and WebSocket. State is
// kept in memory and is lost when the process stops.
import 'dart:convert';
import 'dart:io';

import 'package:missiora/features/missions/domain/mission.dart';
import 'package:missiora/mock/mock_backend.dart';
import 'package:missiora/mock/mock_http_server.dart';

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8787 : int.parse(args.first);
  final backend = MockBackend();
  final server = await MockHttpServer.start(backend, port: port);
  stdout.writeln('MOCK Dispatcher server on ${server.baseUrl}');
  stdout
      .writeln('Users: ${MockBackend.workers.keys.join(', ')}  password: ${MockBackend.password}');
  stdout.writeln('Commands: new <role> | reassign <missionId> | cancel <missionId> | '
      'urgent <missionId> | list | quit');

  await for (final line in stdin.transform(utf8.decoder).transform(const LineSplitter())) {
    final words = line.trim().split(' ');
    try {
      switch (words) {
        case ['new', final role]:
          stdout.writeln('Sent ${backend.assignNew(WorkerRole.parse(role)).id}');
        case ['reassign', final id]:
          backend.reassign(id);
        case ['cancel', final id]:
          backend.cancel(id);
        case ['urgent', final id]:
          backend.setPriority(id, MissionPriority.urgent);
        case ['list']:
          for (final w in MockBackend.workers.values) {
            for (final m in backend.openFor(w.id)) {
              stdout.writeln('${w.role.name}  ${m.id}  ${m.status.name}  v${m.version}');
            }
          }
        case ['quit']:
          await server.stop();
          exit(0);
        default:
          stdout.writeln('Unknown command');
      }
    } catch (_) {
      stdout.writeln('Could not do that. Use "list" to see mission ids.');
    }
  }
}
