import 'package:trip_application/src/route/route.dart';

class RoutePayload {
  RoutePayload({
    required this.route,
    required this.mobilitySpans,
    required this.editSpans,
  });
  final RouteRemoteModel route;
  final Iterable<MobilitySpanRemoteModel> mobilitySpans;
  final Iterable<EditSpan> editSpans;
}

class EditRoutePayload {
  EditRoutePayload({
    required this.route,
    required this.mobilitySpans,
    required this.editSpans,
  });
  final RouteRemoteModel route;
  final Iterable<MobilitySpanRemoteModel> mobilitySpans;
  final Iterable<EditSpan> editSpans;
}
