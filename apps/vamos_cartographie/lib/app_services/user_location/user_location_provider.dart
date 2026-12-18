import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'user_location_domain.dart';

part 'user_location_provider.g.dart';

@Riverpod(keepAlive: true)
class UserLocationNotifier extends _$UserLocationNotifier {
  StreamSubscription<Position>? _subscription;

  /// Identifie la dernière opération start/stop.
  ///
  /// Permet d'ignorer le résultat d'une opération asynchrone devenue
  /// obsolète, par exemple un getCurrentPosition() qui termine après stop().
  int _generation = 0;

  @override
  UserLocationState build() {
    ref.onDispose(() {
      _generation++;
      _subscription?.cancel();
    });

    return const UserPositionInactive();
  }

  /// Lance la localisation, ou la relance si elle tournait déjà : une
  /// position fraîche est demandée dans tous les cas. Renvoie cette position,
  /// ou null si elle n'a pas pu être obtenue (service coupé, permission
  /// refusée, erreur) ou si un autre start/stop est passé entre-temps.
  Future<LatLng?> start() async {
    final generation = ++_generation;

    // start() est idempotent : on ne conserve jamais plusieurs streams.
    await _subscription?.cancel();
    _subscription = null;

    if (!_isCurrent(generation)) return null;

    // Une relance garde le marqueur à sa dernière place pendant qu'on
    // cherche, au lieu de le faire disparaître.
    if (state is! UserPositionActive) state = const UserPositionLoading();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!_isCurrent(generation)) return null;

      if (!serviceEnabled) {
        state = const UserPositionUnavailable();
        return null;
      }

      var permission = await Geolocator.checkPermission();

      if (!_isCurrent(generation)) return null;

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!_isCurrent(generation)) return null;

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = const UserPositionUnavailable();
        return null;
      }

      // Le flux démarre tout de suite : s'il trouve un point avant
      // getCurrentPosition(), le marqueur s'affiche sans attendre.
      _subscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            (position) {
              if (_isCurrent(generation)) {
                _update(position);
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              // Une erreur du stream est considérée comme transitoire.
              //
              // On ne passe PAS à Unavailable : la localisation peut continuer
              // à fonctionner lors du prochain événement.
              debugPrint('User location stream error: $error');
              debugPrintStack(stackTrace: stackTrace);
            },
          );

      // Sur Android, une demande de point frais peut attendre sans fin un
      // fix GPS (en intérieur, signal faible). La dernière position connue
      // répond aussitôt ; à défaut, on borne l'attente.
      final position =
          await _lastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: _firstFixTimeout,
            ),
          );

      if (!_isCurrent(generation)) return null;

      _update(position);

      return LatLng(position.latitude, position.longitude);
    } catch (error, stackTrace) {
      debugPrint('Unable to get user location: $error');
      debugPrintStack(stackTrace: stackTrace);

      // Un point déjà reçu du flux (ou d'avant une relance) reste affiché.
      if (_isCurrent(generation) && state is! UserPositionActive) {
        state = const UserPositionUnavailable();
      }
      return null;
    }
  }

  Future<void> stop() async {
    ++_generation;

    await _subscription?.cancel();
    _subscription = null;

    state = const UserPositionInactive();
  }

  /// Au-delà, la recherche du premier point est abandonnée (Unavailable) ;
  /// le flux continue et réactive le marqueur s'il finit par trouver.
  static const _firstFixTimeout = Duration(seconds: 15);

  /// La dernière position connue de l'appareil, ou null (aucune, ou non
  /// prise en charge, comme sur le web).
  Future<Position?> _lastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (_) {
      return null;
    }
  }

  bool _isCurrent(int generation) {
    return generation == _generation;
  }

  void _update(Position position) {
    state = UserPositionActive(
      position: LatLng(position.latitude, position.longitude),
      accuracy: position.accuracy,
      heading: position.heading,
    );
  }
}
