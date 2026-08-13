import 'dart:developer' as developer;

class AppLogger {
  final String name;

  const AppLogger(this.name);

  void debug(String message, {Object? error, StackTrace? stackTrace}) {
    _write(message, level: 500, error: error, stackTrace: stackTrace);
  }

  void info(String message, {Object? error, StackTrace? stackTrace}) {
    _write(message, level: 800, error: error, stackTrace: stackTrace);
  }

  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    _write(message, level: 900, error: error, stackTrace: stackTrace);
  }

  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _write(message, level: 1000, error: error, stackTrace: stackTrace);
  }

  void _write(
    String message, {
    required int level,
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: name,
      level: level,
      error: error,
      stackTrace: stackTrace,
    );
  }
}

const appLogger = AppLogger('Almoktaber');
