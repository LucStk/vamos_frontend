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
