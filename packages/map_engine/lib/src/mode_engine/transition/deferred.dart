part of '../transition.dart';

final class DeferredTransition extends Transition {
  const DeferredTransition(this.build);
  final Transition? Function(TransitionContext context) build;
  // deferred.dart
  @override
  DeferredTransition _map(ResolvedTransition Function(ResolvedTransition) f) =>
      DeferredTransition((c) {
        final r = resolve(c);
        return r == null ? null : f(r);
      });
  @override
  ResolvedTransition? resolve(TransitionContext context) =>
      build(context)?.resolve(context);
}
