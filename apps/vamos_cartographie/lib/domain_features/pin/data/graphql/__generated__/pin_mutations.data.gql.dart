// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/domain_features/pin/data/graphql/__generated__/pin_fields.data.gql.dart'
    as _i1;

class GCreatePinData {
  const GCreatePinData({
    required this.createPin,
    this.G__typename = 'Mutation',
  });

  factory GCreatePinData.fromJson(Map<String, dynamic> json) {
    return GCreatePinData(
      createPin: _i1.GPinDetailsData.fromJson(
          (json['createPin'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GPinDetailsData createPin;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['createPin'] = this.createPin.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GCreatePinData copyWith({
    _i1.GPinDetailsData? createPin,
    String? G__typename,
  }) {
    return GCreatePinData(
      createPin: createPin ?? this.createPin,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GCreatePinData &&
            createPin == other.createPin &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, createPin, G__typename);
  }

  @override
  String toString() {
    return 'GCreatePinData(createPin: $createPin, G__typename: $G__typename)';
  }
}

class GUpdatePinData {
  const GUpdatePinData({
    required this.updatePin,
    this.G__typename = 'Mutation',
  });

  factory GUpdatePinData.fromJson(Map<String, dynamic> json) {
    return GUpdatePinData(
      updatePin: _i1.GPinDetailsData.fromJson(
          (json['updatePin'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GPinDetailsData updatePin;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['updatePin'] = this.updatePin.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GUpdatePinData copyWith({
    _i1.GPinDetailsData? updatePin,
    String? G__typename,
  }) {
    return GUpdatePinData(
      updatePin: updatePin ?? this.updatePin,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GUpdatePinData &&
            updatePin == other.updatePin &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, updatePin, G__typename);
  }

  @override
  String toString() {
    return 'GUpdatePinData(updatePin: $updatePin, G__typename: $G__typename)';
  }
}

class GDeletePinData {
  const GDeletePinData({
    required this.deletePin,
    this.G__typename = 'Mutation',
  });

  factory GDeletePinData.fromJson(Map<String, dynamic> json) {
    return GDeletePinData(
      deletePin: (json['deletePin'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool deletePin;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['deletePin'] = this.deletePin;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GDeletePinData copyWith({
    bool? deletePin,
    String? G__typename,
  }) {
    return GDeletePinData(
      deletePin: deletePin ?? this.deletePin,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeletePinData &&
            deletePin == other.deletePin &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, deletePin, G__typename);
  }

  @override
  String toString() {
    return 'GDeletePinData(deletePin: $deletePin, G__typename: $G__typename)';
  }
}

class GPinToWaypointData {
  const GPinToWaypointData({
    required this.pinToWaypoint,
    this.G__typename = 'Mutation',
  });

  factory GPinToWaypointData.fromJson(Map<String, dynamic> json) {
    return GPinToWaypointData(
      pinToWaypoint: GPinToWaypointData_pinToWaypoint.fromJson(
          (json['pinToWaypoint'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GPinToWaypointData_pinToWaypoint pinToWaypoint;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['pinToWaypoint'] = this.pinToWaypoint.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPinToWaypointData copyWith({
    GPinToWaypointData_pinToWaypoint? pinToWaypoint,
    String? G__typename,
  }) {
    return GPinToWaypointData(
      pinToWaypoint: pinToWaypoint ?? this.pinToWaypoint,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPinToWaypointData &&
            pinToWaypoint == other.pinToWaypoint &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, pinToWaypoint, G__typename);
  }

  @override
  String toString() {
    return 'GPinToWaypointData(pinToWaypoint: $pinToWaypoint, G__typename: $G__typename)';
  }
}

class GPinToWaypointData_pinToWaypoint {
  const GPinToWaypointData_pinToWaypoint({
    required this.id,
    this.G__typename = 'WaypointType',
  });

  factory GPinToWaypointData_pinToWaypoint.fromJson(Map<String, dynamic> json) {
    return GPinToWaypointData_pinToWaypoint(
      id: (json['id'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPinToWaypointData_pinToWaypoint copyWith({
    String? id,
    String? G__typename,
  }) {
    return GPinToWaypointData_pinToWaypoint(
      id: id ?? this.id,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPinToWaypointData_pinToWaypoint &&
            id == other.id &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, G__typename);
  }

  @override
  String toString() {
    return 'GPinToWaypointData_pinToWaypoint(id: $id, G__typename: $G__typename)';
  }
}

class GWaypointToPinData {
  const GWaypointToPinData({
    required this.waypointToPin,
    this.G__typename = 'Mutation',
  });

  factory GWaypointToPinData.fromJson(Map<String, dynamic> json) {
    return GWaypointToPinData(
      waypointToPin: _i1.GPinDetailsData.fromJson(
          (json['waypointToPin'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GPinDetailsData waypointToPin;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['waypointToPin'] = this.waypointToPin.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GWaypointToPinData copyWith({
    _i1.GPinDetailsData? waypointToPin,
    String? G__typename,
  }) {
    return GWaypointToPinData(
      waypointToPin: waypointToPin ?? this.waypointToPin,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GWaypointToPinData &&
            waypointToPin == other.waypointToPin &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, waypointToPin, G__typename);
  }

  @override
  String toString() {
    return 'GWaypointToPinData(waypointToPin: $waypointToPin, G__typename: $G__typename)';
  }
}
