import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/map/layers/base_map.dart';

part 'map_style_provider.g.dart';

/// Le style du fond de carte choisi ([selectedBaseMapProvider]) : changer de
/// fond recharge le style.
@riverpod
Future<vt.Style> mapStyle(Ref ref) async {
  final base = await ref.watch(selectedBaseMapProvider.future);
  final style = await vt.StyleReader(
    uri: 'asset://assets/map/styles/${base.file}',
    logger: const vt.Logger.console(),
  ).read();

  ref.onDispose(style.dispose);

  return style;
}
