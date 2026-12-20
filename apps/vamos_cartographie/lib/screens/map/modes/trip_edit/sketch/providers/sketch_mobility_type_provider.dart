import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:path_editor/path_editor.dart';

part 'sketch_mobility_type_provider.g.dart';

/// Type de mobilité choisi pendant le dessin du tracé.
///
/// Dérivé de l'engine du tracé, et non l'inverse : la vérité est là-bas, parce
/// qu'un trait doit savoir, au moment où le doigt se lève, dans quelle
/// mobilité il a été dessiné. Ce provider n'est qu'une lecture confortable —
/// pour choisir, `SketchEdition.setMobility`.
///
/// Le choix survit à la sortie de l'outil et meurt avec le voyage.
@Riverpod(keepAlive: true)
MobilityType sketchMobilityType(Ref ref) =>
    ref.watch(currentSketchEditorProvider.select((e) => e.mobility));
