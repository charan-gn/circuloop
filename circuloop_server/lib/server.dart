import 'src/generated/serverpod.dart';
import 'src/web/web_config.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  final pod = Serverpod(args);

  // Serve the hosted webapp, SMS webhook and CORS/rate-limit middleware.
  configureWebServer(pod);

  // Start the server.
  await pod.start();
}
