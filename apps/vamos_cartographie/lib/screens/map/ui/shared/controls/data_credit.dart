import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// D'où viennent les points d'intérêt, les itinéraires et les lignes de la
/// carte : leurs licences demandent de le dire.
/// [about] : ce qu'il y a à dire de plus de la ligne touchée.
Future<void> showDataCredit(BuildContext context, {String? about}) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(
          [
            ?about,
            context.l10n.osmAttribution,
            context.l10n.coachAttribution,
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.commonClose),
          ),
        ],
      ),
    );
