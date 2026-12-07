import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/entities/trip/sheet_pages/overview/trip_overview_viewer.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog.dart';

/// Le contenu de la fiche d'un voyage, pour [InfoDialog] : ses chiffres sont
/// dans l'en-tête, il ne reste ici que son contenu.
///
/// [editable] : le propriétaire peut modifier le contenu.
List<Widget> tripInfoSections(Trip trip, {bool editable = false}) => [
  TripOverviewViewer(trip: trip, editable: editable),
];
