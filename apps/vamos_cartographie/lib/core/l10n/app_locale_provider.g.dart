// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La langue choisie dans le panneau de compte, gardée sur l'appareil
/// (`shared_preferences`) : c'est un réglage du téléphone, pas du compte.
///
/// `null` : l'app suit la langue du téléphone. C'est le défaut, et c'est aussi
/// l'état tant que le disque n'a pas répondu.

@ProviderFor(AppLocale)
final appLocaleProvider = AppLocaleProvider._();

/// La langue choisie dans le panneau de compte, gardée sur l'appareil
/// (`shared_preferences`) : c'est un réglage du téléphone, pas du compte.
///
/// `null` : l'app suit la langue du téléphone. C'est le défaut, et c'est aussi
/// l'état tant que le disque n'a pas répondu.
final class AppLocaleProvider extends $NotifierProvider<AppLocale, Locale?> {
  /// La langue choisie dans le panneau de compte, gardée sur l'appareil
  /// (`shared_preferences`) : c'est un réglage du téléphone, pas du compte.
  ///
  /// `null` : l'app suit la langue du téléphone. C'est le défaut, et c'est aussi
  /// l'état tant que le disque n'a pas répondu.
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  AppLocale create() => AppLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale?>(value),
    );
  }
}

String _$appLocaleHash() => r'6a0dd078c295bca208d2ec6edc87008c10f5901f';

/// La langue choisie dans le panneau de compte, gardée sur l'appareil
/// (`shared_preferences`) : c'est un réglage du téléphone, pas du compte.
///
/// `null` : l'app suit la langue du téléphone. C'est le défaut, et c'est aussi
/// l'état tant que le disque n'a pas répondu.

abstract class _$AppLocale extends $Notifier<Locale?> {
  Locale? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale?, Locale?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale?, Locale?>,
              Locale?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Les textes dans la langue de l'app, pour le code sans `BuildContext`
/// (notifications, états des providers). Dans un widget, préférer
/// `context.l10n`.

@ProviderFor(appLocalizations)
final appLocalizationsProvider = AppLocalizationsProvider._();

/// Les textes dans la langue de l'app, pour le code sans `BuildContext`
/// (notifications, états des providers). Dans un widget, préférer
/// `context.l10n`.

final class AppLocalizationsProvider
    extends
        $FunctionalProvider<
          AppLocalizations,
          AppLocalizations,
          AppLocalizations
        >
    with $Provider<AppLocalizations> {
  /// Les textes dans la langue de l'app, pour le code sans `BuildContext`
  /// (notifications, états des providers). Dans un widget, préférer
  /// `context.l10n`.
  AppLocalizationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocalizationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocalizationsHash();

  @$internal
  @override
  $ProviderElement<AppLocalizations> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLocalizations create(Ref ref) {
    return appLocalizations(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLocalizations value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLocalizations>(value),
    );
  }
}

String _$appLocalizationsHash() => r'2ef36f96af242e1426d40512917c2a9de7da471c';
