// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GContentBlocksVars {
  const GContentBlocksVars({required this.container});

  factory GContentBlocksVars.fromJson(Map<String, dynamic> json) {
    return GContentBlocksVars(
        container: _i1.GContentContainerInput.fromJson(
            (json['container'] as Map<String, dynamic>)));
  }

  final _i1.GContentContainerInput container;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$containerValue = this.container;
    _$result['container'] = _$containerValue.toJson();
    return _$result;
  }

  GContentBlocksVars copyWith({_i1.GContentContainerInput? container}) {
    return GContentBlocksVars(container: container ?? this.container);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GContentBlocksVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GContentBlocksVars(container: $container)';
  }
}
