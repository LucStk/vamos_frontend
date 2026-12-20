/// Le noyau de l'éditeur de tracés et de calques.
///
/// Il ne connaît ni le voyage, ni la route, ni la carte : ce qui l'utilise
/// lui fournit un propriétaire (un id), ses dépôts et son historique.
library;

export 'src/domain/geometry_source.dart';
export 'src/domain/junction.dart';
export 'src/domain/mobility_type.dart';
export 'src/domain/routing_failure.dart';
export 'src/domain/same_items.dart';
export 'src/domain/stored_composition.dart';
export 'src/domain/stored_sketch.dart';

export 'src/layers/layer_editor.dart';
export 'src/layers/layer_tree.dart';
export 'src/layers/layers_repository.dart';
export 'src/layers/layers_store.dart';
export 'src/layers/layers_store_editor.dart';

export 'src/plans/plan_editor.dart';
export 'src/plans/plan_merge.dart';
export 'src/plans/plan_restore.dart';
export 'src/plans/plan_rub.dart';
export 'src/plans/plan_step.dart';
export 'src/plans/plan_store.dart';
export 'src/plans/sketch_action.dart';
export 'src/plans/sketch_anchor.dart';
export 'src/plans/sketch_draft.dart';
export 'src/plans/sketch_history.dart';
export 'src/plans/sketch_projector.dart';
export 'src/plans/sketch_write.dart';
