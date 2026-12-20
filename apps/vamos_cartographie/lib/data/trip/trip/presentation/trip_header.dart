import "package:domain_core/domain_core.dart";
import 'package:material_ui/material_ui.dart';
import "package:vamos_cartographie/ui_kit/inputs/inline_editable_text.dart";
import "package:vamos_cartographie/ui_kit/theme/theme.dart";

/// Le titre d'un voyage, tel que le présente sa fiche : partagé par la fiche
/// (modifiable par le propriétaire) et les cartes de la bibliothèque.
class TripHeader extends StatelessWidget {
  const TripHeader({
    super.key,
    required this.title,
    this.canEdit = false,
    this.onRename,
    this.placeholder,
  });

  final String title;
  final bool canEdit;

  /// Montré, en retrait, quand le titre est vide.
  final String? placeholder;
  final Future<Failure?> Function(String title)? onRename;

  @override
  Widget build(BuildContext context) {
    return InlineEditableText(
      text: title,
      placeholder: placeholder,
      canEdit: canEdit && onRename != null,
      onSave:
          onRename ??
          (_) async {
            return;
          },
      style: Theme.of(context).textTheme.heading,
    );
  }
}
