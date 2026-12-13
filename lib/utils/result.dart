import 'package:flutter/foundation.dart';

/// Utility class that simplifies handling errors.
///
/// Return a [Result] from a function to indicate success or failure.
///
/// A [Result] is either an [Ok] with a value of type [T]
/// or an [Error] with an [Exception].
///
/// Use [Result.ok] to create a successful result with a value of type [T].
/// Use [Result.error] to create an error result with an [Exception].
sealed class Result<T> {
  const Result();

  /// Creates an instance of Result containing a value
  factory Result.ok(T value) => Ok(value);

  /// Create an instance of Result containing an error
  factory Result.error(Exception error) => Error(error);

  /// Corre [body] e devolve o valor num [Ok], ou o erro num [Error].
  ///
  /// O erro e a stack trace vão para o log (com [label], se houver), para não
  /// se perderem quando o ecrã só mostra "não foi possível carregar".
  static Future<Result<R>> guard<R>(Future<R> Function() body, {String? label}) async {
    try {
      return Result.ok(await body());
    } on Exception catch (e, stack) {
      _log(label, e, stack);
      return Result.error(e);
    } catch (e, stack) {
      _log(label, e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  static void _log(String? label, Object error, StackTrace stack) {
    debugPrint('${label ?? 'Result.guard'}: $error');
    debugPrintStack(stackTrace: stack, maxFrames: 5);
  }

  /// Performs pattern matching on the Result.
  ///
  /// Calls [onOk] if this is an [Ok] with the value,
  /// or [onError] if this is an [Error] with the exception.
  R when<R>({required R Function(T value) ok, required R Function(Exception error) error});
}

/// Subclass of Result for values
final class Ok<T> extends Result<T> {
  const Ok(this.value);

  /// Returned value in result
  final T value;

  @override
  R when<R>({required R Function(T value) ok, required R Function(Exception error) error}) {
    return ok(value);
  }
}

/// Subclass of Result for errors
final class Error<T> extends Result<T> {
  const Error(this.error);

  /// Returned error in result
  final Exception error;

  @override
  R when<R>({required R Function(T value) ok, required R Function(Exception error) error}) {
    return error(this.error);
  }
}
