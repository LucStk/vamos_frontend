import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_session_providers.dart';

class AccountButton extends ConsumerWidget {
  const AccountButton({super.key, required this.onTap, this.elevation = 4});

  /// Ce que fait le bouton : ouvrir le panneau de compte (`AccountPanel`).
  final VoidCallback onTap;

  /// 0 quand il est posé dans une barre, qui a déjà son ombre.
  final double elevation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Material(
      elevation: elevation,
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 48,
        height: 48,
        child: InkResponse(
          containedInkWell: true,
          highlightShape: BoxShape.circle,
          onTap: onTap,
          child: authState.when(
            loading: () => const AccountButtonPlaceholder(),
            error: (_, _) => const LoggedOutAccountContent(),
            data: (user) {
              if (user == null) {
                return const LoggedOutAccountContent();
              }

              return const LoggedInAccountContent();
            },
          ),
        ),
      ),
    );
  }
}

class LoggedOutAccountContent extends StatelessWidget {
  const LoggedOutAccountContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.person_outline);
  }
}

class LoggedInAccountContent extends ConsumerWidget {
  const LoggedInAccountContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meState = ref.watch(meProvider);

    final imageUrl = switch (meState) {
      AsyncData(value: final me) when me != null =>
        me.profile?.profilePictureUrl,
      _ => null,
    };

    return CircleAvatar(
      radius: 18,
      backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
      child: imageUrl == null ? const Icon(Icons.person) : null,
    );
  }
}

class AccountButtonPlaceholder extends StatelessWidget {
  const AccountButtonPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
