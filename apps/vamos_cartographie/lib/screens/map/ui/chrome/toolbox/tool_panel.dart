import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Demande de confirmation avant une action (souvent destructive).
class ToolConfirmation {
  const ToolConfirmation({
    required this.title,
    this.message,
    this.confirmLabel,
  });

  final String title;
  final String? message;
  /// Par défaut « Confirmer ».
  final String? confirmLabel;
}

/// Une action du panneau.
class ToolAction {
  const ToolAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.destructive = false,
    this.error = false,
    this.confirmation,
  });

  final IconData icon;
  final String label;

  /// Null : action désactivée.
  final VoidCallback? onPressed;

  /// Action qui détruit quelque chose (effacer, supprimer) : couleur d'erreur.
  final bool destructive;

  /// État d'échec à signaler (ex. « Réessayer » après un routage raté).
  final bool error;

  /// Si non null, un dialogue demande confirmation avant [onPressed].
  final ToolConfirmation? confirmation;
}

/// Panneau d'actions d'un outil.
///
/// Ligne 1 : réglages de l'outil à gauche ([settings], ex. menu de mobilité),
/// actions secondaires en icônes à droite ([trailing], ex. effacer).
/// Ligne 2 : action d'appoint ([secondary], tonale) puis action principale
/// ([primary], pleine, plus large).
///
/// Chaque ligne n'apparaît que si elle a du contenu. Ni cadre, ni retour, ni
/// croix : le dock qui le porte (`EditDock`) les fournit, la croix dans sa
/// propre boîte au-dessus du panneau, comme pour les fiches.
class ToolPanel extends StatelessWidget {
  const ToolPanel({
    super.key,
    this.hint,
    this.error,
    this.settings = const [],
    this.trailing = const [],
    this.secondary,
    this.primary,
  });

  /// Consigne affichée en haut (ex. « Touchez la carte pour… »). Null : rien.
  final String? hint;

  /// Message d'erreur affiché en haut, en couleur d'erreur (ex. routeur
  /// indisponible). Null : rien.
  final String? error;

  final List<Widget> settings;
  final List<ToolAction> trailing;
  final ToolAction? secondary;
  final ToolAction? primary;

  @override
  Widget build(BuildContext context) {
    final hasTools = settings.isNotEmpty || trailing.isNotEmpty;
    final secondary = this.secondary;
    final primary = this.primary;

    final hasMain = secondary != null || primary != null;
    final hint = this.hint;
    final error = this.error;
    final theme = Theme.of(context);
    final hasText = error != null || hint != null;

    Widget text() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null)
          Padding(
            padding: EdgeInsets.only(bottom: hint != null ? 8 : 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 18,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    error,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (hint != null)
          Text(
            hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasText)
          Padding(
            padding: EdgeInsets.only(bottom: hasTools || hasMain ? 8 : 0),
            child: text(),
          ),
        if (hasTools)
          Row(
            children: [
              ...settings,
              const Spacer(),
              for (final a in trailing) _IconAction(a),
            ],
          ),
        if (hasTools && hasMain) const SizedBox(height: 8),
        if (hasMain)
          Row(
            children: [
              if (secondary != null)
                Expanded(flex: 2, child: _MainAction(secondary, filled: false)),
              if (secondary != null && primary != null)
                const SizedBox(width: 8),
              if (primary != null)
                Expanded(flex: 3, child: _MainAction(primary, filled: true)),
            ],
          ),
      ],
    );
  }
}

/// Lance l'action, après confirmation si elle en demande une.
Future<void> _run(BuildContext context, ToolAction action) async {
  final onPressed = action.onPressed;
  if (onPressed == null) return;

  final c = action.confirmation;
  if (c == null) {
    onPressed();
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        icon: action.destructive
            ? Icon(action.icon, color: colors.error)
            : Icon(action.icon),
        title: Text(c.title),
        content: c.message == null ? null : Text(c.message!),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            style: action.destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(c.confirmLabel ?? context.l10n.commonConfirm),
          ),
        ],
      );
    },
  );

  if (confirmed == true && context.mounted) onPressed();
}

VoidCallback? _handler(BuildContext context, ToolAction a) =>
    a.onPressed == null ? null : () => _run(context, a);

class _IconAction extends StatelessWidget {
  const _IconAction(this.action);
  final ToolAction action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: action.label,
      onPressed: _handler(context, action),
      color: action.destructive || action.error ? colors.error : null,
      icon: Icon(action.icon),
    );
  }
}

class _MainAction extends StatelessWidget {
  const _MainAction(this.action, {required this.filled});
  final ToolAction action;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = Text(
      action.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final icon = Icon(action.icon);
    final onPressed = _handler(context, action);

    // Échec ou destruction : conteneur d'erreur, quelle que soit l'emphase.
    final style = action.error || action.destructive
        ? FilledButton.styleFrom(
            backgroundColor: colors.errorContainer,
            foregroundColor: colors.onErrorContainer,
          )
        : null;

    return filled
        ? FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: label,
          )
        : FilledButton.tonalIcon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: label,
          );
  }
}

/// Le panneau d'une attente : le moteur a lancé un calcul ou un envoi, et il
/// n'y a rien d'autre à proposer d'ici sa réponse. C'est la même attente pour
/// tout le monde, quel que soit l'outil — seul [label] change.
///
/// [onCancel] null : l'attente ne s'annule pas (ce qui est parti est parti).
class WaitingPanel extends StatelessWidget {
  const WaitingPanel(this.label, {this.onCancel, super.key});

  final String label;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ),
      if (onCancel != null)
        TextButton(onPressed: onCancel, child: Text(context.l10n.commonCancel)),
    ],
  );
}
