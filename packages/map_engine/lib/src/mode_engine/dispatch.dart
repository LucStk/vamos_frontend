import 'package:map_engine/src/mode_engine/command_scope.dart';
import 'package:map_engine/src/mode_engine/effect/effect.dart';

/// Ce qu'une transition fait dans le tour du geste, à côté de la file.
///
/// Un effet (`Command`) part dans la file : il attend son tour derrière les
/// appels réseau en cours, et rend une transition bien plus tard. Un dispatch
/// est appelé tout de suite après que l'état du mode est posé, et ne rend
/// rien. C'est ainsi qu'un trait suit le doigt pendant qu'un itinéraire se
/// calcule.
///
/// Il va vers l'application comme un effet : le moteur ne sait pas ce qu'il y
/// fait, et n'en attend pas de réponse.
abstract class Dispatch {
  const Dispatch();

  void handle(covariant CommandScope scope);

  void run(HandlerRegistry registry) {
    final h = registry.maybeOf<CommandScope>();
    if (h == null) {
      assert(false, '$runtimeType: CommandScope indisponible');
      return;
    }
    handle(h);
  }
}
