import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';

class PinStore {
  final GraphCollectionStore<PinFields> pinStore;

  const PinStore({required this.pinStore});

  const PinStore.initial()
    : pinStore = const GraphCollectionStore<PinFields>();

  factory PinStore.fromRemote(Iterable<PinFields> pins) {
    return PinStore(
      pinStore: pins.fold<GraphCollectionStore<PinFields>>(
        const GraphCollectionStore<PinFields>(),
        (store, pin) => store.replaceState(pin),
      ),
    );
  }

  PinStore replacedByServer(Iterable<PinFields> pins) {
    return PinStore.fromRemote(pins);
  }

  PinStore copyWith({GraphCollectionStore<PinFields>? pinStore}) {
    return PinStore(pinStore: pinStore ?? this.pinStore);
  }
}

extension PinStoreActions on PinStore {
  PinStore insertPin(PinFields state) {
    return copyWith(pinStore: pinStore.insertState(state));
  }

  PinStore removePin(PinId id) {
    return copyWith(pinStore: pinStore.remove(id));
  }

  PinStore setPin(PinFields serverPin) {
    return copyWith(pinStore: pinStore.setNode(serverPin));
  }

  PinStore rollbackPin(PinId id) =>
      copyWith(pinStore: pinStore.rollbackNode(id));

  PinStore? patchPin(
    PinId id,
    PinPatchModel Function(PinPatchModel p) edit,
  ) {
    final current = pinStore.get(id)?.current;
    if (current == null) return null;
    return setPin(edit(PinPatchModel.fromFields(current)));
  }

  PinStore clear() {
    return PinStore(pinStore: const GraphCollectionStore<PinFields>());
  }
}
