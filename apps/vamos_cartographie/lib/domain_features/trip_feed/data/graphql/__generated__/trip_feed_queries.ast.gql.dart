// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql/ast.dart' as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.ast.gql.dart'
    as _i4;
import 'package:vamos_cartographie/domain_features/pin/data/graphql/__generated__/pin_fields.ast.gql.dart'
    as _i3;
import 'package:vamos_cartographie/domain_features/route/data/graphql/__generated__/route_fields.ast.gql.dart'
    as _i5;
import 'package:vamos_cartographie/domain_features/stored_file/data/graphql/__generated__/file_storage_fields.ast.gql.dart'
    as _i7;
import 'package:vamos_cartographie/domain_features/trip/data/graphql/__generated__/trip_fields.ast.gql.dart'
    as _i2;
import 'package:vamos_cartographie/domain_features/user_profile/data/graphql/__generated__/user_profile_fields.ast.gql.dart'
    as _i8;
import 'package:vamos_cartographie/domain_features/waypoint/data/graphql/__generated__/waypoint_fields.ast.gql.dart'
    as _i6;

const TripFeed = _i1.OperationDefinitionNode(
  type: _i1.OperationType.query,
  name: _i1.NameNode(value: 'TripFeed'),
  variableDefinitions: [
    _i1.VariableDefinitionNode(
      variable: _i1.VariableNode(name: _i1.NameNode(value: 'tab')),
      type: _i1.NamedTypeNode(
        name: _i1.NameNode(value: 'TripFeedTab'),
        isNonNull: true,
      ),
      defaultValue: _i1.DefaultValueNode(value: null),
      directives: [],
    ),
    _i1.VariableDefinitionNode(
      variable: _i1.VariableNode(name: _i1.NameNode(value: 'offset')),
      type: _i1.NamedTypeNode(
        name: _i1.NameNode(value: 'Int'),
        isNonNull: true,
      ),
      defaultValue: _i1.DefaultValueNode(value: _i1.IntValueNode(value: '0')),
      directives: [],
    ),
    _i1.VariableDefinitionNode(
      variable: _i1.VariableNode(name: _i1.NameNode(value: 'limit')),
      type: _i1.NamedTypeNode(
        name: _i1.NameNode(value: 'Int'),
        isNonNull: true,
      ),
      defaultValue: _i1.DefaultValueNode(value: _i1.IntValueNode(value: '20')),
      directives: [],
    ),
  ],
  directives: [],
  selectionSet: _i1.SelectionSetNode(
    selections: [
      _i1.FieldNode(
        name: _i1.NameNode(value: 'tripFeed'),
        alias: null,
        arguments: [
          _i1.ArgumentNode(
            name: _i1.NameNode(value: 'tab'),
            value: _i1.VariableNode(name: _i1.NameNode(value: 'tab')),
          ),
          _i1.ArgumentNode(
            name: _i1.NameNode(value: 'offset'),
            value: _i1.VariableNode(name: _i1.NameNode(value: 'offset')),
          ),
          _i1.ArgumentNode(
            name: _i1.NameNode(value: 'limit'),
            value: _i1.VariableNode(name: _i1.NameNode(value: 'limit')),
          ),
        ],
        directives: [],
        selectionSet: _i1.SelectionSetNode(
          selections: [
            _i1.FieldNode(
              name: _i1.NameNode(value: 'hasMore'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            _i1.FieldNode(
              name: _i1.NameNode(value: 'trips'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: _i1.SelectionSetNode(
                selections: [
                  _i1.FieldNode(
                    name: _i1.NameNode(value: 'daysCount'),
                    alias: null,
                    arguments: [],
                    directives: [],
                    selectionSet: null,
                  ),
                  _i1.FieldNode(
                    name: _i1.NameNode(value: 'lengthM'),
                    alias: null,
                    arguments: [],
                    directives: [],
                    selectionSet: null,
                  ),
                  _i1.FieldNode(
                    name: _i1.NameNode(value: 'mainMobility'),
                    alias: null,
                    arguments: [],
                    directives: [],
                    selectionSet: null,
                  ),
                  _i1.FieldNode(
                    name: _i1.NameNode(value: 'trip'),
                    alias: null,
                    arguments: [],
                    directives: [],
                    selectionSet: _i1.SelectionSetNode(
                      selections: [
                        _i1.FragmentSpreadNode(
                          name: _i1.NameNode(value: 'TripSummary'),
                          directives: [],
                        ),
                        _i1.FieldNode(
                          name: _i1.NameNode(value: '__typename'),
                          alias: null,
                          arguments: [],
                          directives: [],
                          selectionSet: null,
                        ),
                      ],
                    ),
                  ),
                  _i1.FieldNode(
                    name: _i1.NameNode(value: '__typename'),
                    alias: null,
                    arguments: [],
                    directives: [],
                    selectionSet: null,
                  ),
                ],
              ),
            ),
            _i1.FieldNode(
              name: _i1.NameNode(value: '__typename'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
          ],
        ),
      ),
      _i1.FieldNode(
        name: _i1.NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const document = _i1.DocumentNode(
  definitions: [
    TripFeed,
    _i2.TripSummary,
    _i2.TripFull,
    _i3.PinDetails,
    _i4.LatLng,
    _i4.Bounds,
    _i5.MobilitySpan,
    _i5.EditSpan,
    _i5.PreviewMobilitySpan,
    _i5.PreviewEditSpan,
    _i5.TripRoute,
    _i5.TripRouteEditing,
    _i5.EditRouteResult,
    _i5.RoutePreviewResult,
    _i6.DayNoteDetails,
    _i6.StayDetails,
    _i6.WaypointDetails,
    _i7.StoredFile,
    _i7.UploadConfigFields,
    _i8.UserProfileDetails,
    _i8.CreateProfileResult,
  ],
);
