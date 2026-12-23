import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// D'où viennent les points d'intérêt, les itinéraires et les lignes de la
/// carte : leurs licences demandent de le dire.
Future<void> showDataCredit(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    content: Text(
      '${context.l10n.osmAttribution}\n\n${context.l10n.coachAttribution}',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.commonClose),
      ),
    ],
  ),
);
