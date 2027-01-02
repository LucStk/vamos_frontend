/// Le noyau de l'éditeur de tracés et de calques.
///
/// Il ne connaît ni le voyage, ni la route, ni la carte : ce qui l'utilise
/// lui fournit un propriétaire (un id), ses dépôts et son historique.
library;

export 'src/model/geometry_source.dart';
export 'src/model/mobility_type.dart';
export 'src/model/routing_failure.dart';
export 'src/model/stored_composition.dart';
export 'src/model/stored_sketch.dart';

export 'src/geometry/junction.dart';
export 'src/geometry/sketch_merge.dart';

export 'src/draft/draft_step.dart';
export 'src/draft/sketch_anchor.dart';
export 'src/draft/sketch_draft.dart';
export 'src/draft/sketch_history.dart';
export 'src/draft/sketch_projector.dart';

export 'src/bridge/draft_write.dart';
export 'src/bridge/sketch_restore.dart';

export 'src/eraser/sketch_rub.dart';

export 'src/editor/pencil_aim.dart';
export 'src/editor/sketch_editor.dart';
export 'src/editor/sketch_editor_state.dart';
export 'src/editor/sketch_step.dart';

export 'src/layers/layer_arrangement.dart';
export 'src/layers/layer_editor.dart';
export 'src/layers/layer_tree.dart';
export 'src/layers/store/layers_repository.dart';
export 'src/layers/store/layers_store.dart';
export 'src/layers/store/layers_store_editor.dart';

export 'src/util/same_items.dart';
