// domain_features/user_profile/presentation/profile/profile_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/screens/account/user_profile/on_boarding/create_profile_page.dart';
import 'package:vamos_cartographie/screens/account/user_profile/profile/profile_card.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_session_providers.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/routing/presentation/app_page_scaffold.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/ui_kit/ui_kit.dart';

/// Mon profil : ma carte et les actions du compte. Mes voyages, favoris et
/// abonnements sont dans Home.
class EditorProfilePage extends ConsumerWidget {
  const EditorProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meState = ref.watch(meProvider);

    return switch (meState) {
      AsyncLoading() => const LoadingView(),

      AsyncError(:final error, :final stackTrace) => ErrorView(
        error: error,
        stackTrace: stackTrace,
      ),

      AsyncData(value: null) => const SizedBox.shrink(),
      AsyncData(value: final me) when me!.profile == null =>
        const CreateProfilePage(),

      AsyncData(value: final me) => AppPageScaffold(
        title: context.l10n.myProfile,
        child: ProfileCard(
          profile: me!.profile!,
          onEdit: () => const EditProfileRoute().push(context),
        ),
      ),
    };
  }
}
