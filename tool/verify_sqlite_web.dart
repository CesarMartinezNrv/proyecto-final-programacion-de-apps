// Runs two separate disposable Chrome processes against the same origin/profile.
// The read phase must not import data. All requests stay on loopback.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final chrome =
      Platform.environment['CHROME_EXECUTABLE'] ??
      (Platform.isWindows
          ? r'C:\Program Files\Google\Chrome\Application\chrome.exe'
          : 'google-chrome');
  final output = Directory('build/sqlite-web-probe').absolute;
  await output.create(recursive: true);
  final profiles = await Directory('${output.path}/profiles')
      .create(recursive: true);
  final profile = await profiles.createTemp('probe-');
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  Completer<Map<String, dynamic>>? pending;
  final reports = <Map<String, dynamic>>[];
  final serving = server.listen((request) async {
    try {
      final route = request.uri.path;
      if (route == '/result' && request.method == 'POST') {
        final result = jsonDecode(
          await utf8.decoder.bind(request).join(),
        ) as Map<String, dynamic>;
        pending?.complete(result);
        request.response.write('ok');
      } else if (route == '/completion.js') {
        // Keep the load event pending while the real asynchronous worker runs.
        // dump-dom then exits naturally after the test reports, without sleeps
        // or a virtual clock that could outrun IndexedDB/worker initialization.
        await pending!.future;
        request.response.headers.set('Content-Type', 'application/javascript');
        request.response.write('/* probe complete */');
      } else if (route == '/') {
        request.response.headers.contentType = ContentType.html;
        request.response.write(
          '<!doctype html><html lang="es"><head><meta charset="utf-8">'
          '<title>SQLite persistence probe</title></head><body>Running'
          '<script defer src="probe.js"></script>'
          '<script defer src="completion.js"></script></body></html>',
        );
      } else {
        final files = <String, String>{
          '/probe.js': '${output.path}/probe.js',
          '/sqflite_sw.js': 'web/sqflite_sw.js',
          '/sqlite3.wasm': 'web/sqlite3.wasm',
          for (final city in ['manifest', 'quito', 'cuenca', 'guayaquil'])
            '/assets/nasa/$city.json': 'assets/nasa/$city.json',
        };
        final path = files[route];
        if (path == null) {
          request.response.statusCode = HttpStatus.notFound;
        } else {
          request.response.headers.set(
            'Content-Type',
            route.endsWith('.wasm')
                ? 'application/wasm'
                : route.endsWith('.js')
                ? 'application/javascript'
                : 'application/json',
          );
          request.response.add(await File(path).readAsBytes());
        }
      }
    } catch (error) {
      request.response.statusCode = HttpStatus.internalServerError;
      request.response.write('$error');
    } finally {
      await request.response.close();
    }
  });
  try {
    for (final phase in ['write', 'read']) {
      final completion = Completer<Map<String, dynamic>>();
      pending = completion;
      final browser = await Process.start(chrome, [
        '--headless',
        '--disable-gpu',
        '--no-first-run',
        '--disable-extensions',
        '--disable-background-networking',
        '--dump-dom',
        '--timeout=30000',
        '--user-data-dir=${profile.path}',
        'http://127.0.0.1:${server.port}/?phase=$phase',
      ]);
      final stdoutText = browser.stdout.transform(utf8.decoder).join();
      final stderrText = browser.stderr.transform(utf8.decoder).join();
      try {
        final report = await Future.any([
          completion.future,
          browser.exitCode.then<Map<String, dynamic>>((code) async {
            if (completion.isCompleted) return completion.future;
            throw StateError('Chrome exited ($code): ${await stderrText}');
          }),
        ]).timeout(const Duration(seconds: 45));
        await browser.exitCode.timeout(const Duration(seconds: 45));
        final dom = await stdoutText;
        final errors = await stderrText;
        await File('${output.path}/$phase.html').writeAsString(dom);
        await File('${output.path}/$phase-stderr.txt').writeAsString(errors);
        reports.add(report);
        if (report['ok'] != true) throw StateError(jsonEncode(report));
        stdout.writeln(
          '$phase: PASS (${report['observations']} observations, schema ${report['schema']})',
        );
      } finally {
        browser.kill();
        await File('${output.path}/$phase-stderr.txt').writeAsString(
          await stderrText.timeout(
            const Duration(seconds: 5),
            onTimeout: () => 'Chrome output pipe did not close.',
          ),
        );
      }
    }
    await File('${output.path}/result.json')
        .writeAsString(const JsonEncoder.withIndent('  ').convert(reports));
    stdout.writeln(
      'PASS: data survived closing and reopening the browser process.',
    );
  } finally {
    await serving.cancel();
    await server.close(force: true);
  }
}
