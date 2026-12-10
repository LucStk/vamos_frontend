// mode_machine/command.dart
import 'package:dartz/dartz.dart';
import 'package:map_engine/src/mode_engine/effect/effect.dart';
import 'package:map_engine/src/mode_engine/command_scope.dart';
import 'package:map_engine/src/mode_engine/effect/results.dart';

abstract class Command<R extends Object> {
  const Command();

  /// [handler] est le scope que l'application prête : une commande peut le
  /// demander sous la forme que sa famille de modes déclare.
  Future<R?> handle(covariant CommandScope handler);

  Future<R?> run(HandlerRegistry registry) {
    final h = registry.maybeOf<CommandScope>();
    if (h == null) {
      assert(false, '$runtimeType: CommandScope indisponible');
      return Future.value(null);
    }
    return handle(h);
  }
}

Future<Done?> done<F, T>(Future<Either<F, T>> Function() action) async =>
    (await action()).fold((_) => null, (_) => const Done());

Future<T?> valueOrNull<F, T>(Future<Either<F, T>> future) async =>
    (await future).fold((_) => null, (v) => v);
