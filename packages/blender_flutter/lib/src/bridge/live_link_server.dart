import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:logging/logging.dart';

/// A simple TCP server that listens for Linin scripts from Blender.
class LiveLinkServer {
  final _log = Logger('LiveLinkServer');
  ServerSocket? _server;
  final StreamController<String> _scriptController =
      StreamController<String>.broadcast();

  Stream<String> get scriptStream => _scriptController.stream;

  Future<void> start({int port = 8080}) async {
    try {
      _server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      _log.info('Blender LiveLink listening on port $port');

      _server!.listen((Socket client) {
        client.cast<List<int>>().transform(utf8.decoder).listen((String data) {
          // Validate: Basic check to ensure it looks like Linin/Context
          if (data.contains("Mesh.")) {
            _log.fine('Received Scene Update (${data.length} bytes)');
            _scriptController.add(data);
          }
        }, onError: (error) {
          _log.warning('Client Error', error);
          client.close();
        }, onDone: () {
          client.close();
        });
      });
    } catch (e) {
      _log.severe('Failed to start LiveLink Server', e);
    }
  }

  Future<void> stop() async {
    await _server?.close();
    if (!_scriptController.isClosed) {
      await _scriptController.close();
    }
  }
}
