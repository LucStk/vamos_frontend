import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:vamos_cartographie/core/network/backend_health.dart';

/// Change à chaque retour en ligne. Pour ce qui garde un échec dans son état
/// plutôt que d'échouer : les providers en erreur, eux, sont relancés par
/// [ReloadOnReconnection].
final reconnectionsProvider = Provider<int>((ref) {
  final reconnections = BackendHealthMonitor.instance.reconnections;
  reconnections.addListener(ref.invalidateSelf);
  ref.onDispose(() => reconnections.removeListener(ref.invalidateSelf));
  return reconnections.value;
});

/// Relance au retour en ligne les providers restés en erreur.
///
/// Riverpod réessaie de lui-même, mais s'arrête au bout de dix essais, soit
/// moins d'une minute : passé ce délai, un provider gardé en vie (le profil
/// connecté, l'arbre des territoires) restait en erreur jusqu'au redémarrage.
final class ReloadOnReconnection extends ProviderObserver {
  ReloadOnReconnection(this._health);

  final BackendHealthMonitor _health;
  final _failed = <ProviderOrFamily>{};
  void Function()? _listener;

  @override
  void didCreateProviderContainer(ProviderContainer container) {
    final listener = _listener = () {
      final failed = _failed.toList();
      _failed.clear();
      failed.forEach(container.invalidate);
    };
    _health.reconnections.addListener(listener);
  }

  @override
  void didDisposeProviderContainer(ProviderContainer container) {
    if (_listener case final listener?) {
      _health.reconnections.removeListener(listener);
    }
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) => _failed.add(context.provider);

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (newValue is AsyncData) _failed.remove(context.provider);
  }

  @override
  void didUnmountProvider(ProviderObserverContext context) =>
      _failed.remove(context.provider);
}
