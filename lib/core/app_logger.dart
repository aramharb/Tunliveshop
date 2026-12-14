import 'package:logger/logger.dart';

/// Single logger for the app. Never use `print`.
final Logger appLogger = Logger(printer: SimplePrinter());
