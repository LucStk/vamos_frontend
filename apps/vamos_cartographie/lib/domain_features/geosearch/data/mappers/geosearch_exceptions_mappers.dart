import 'package:vamos_cartographie/domain_features/geosearch/data/geosearch_failures.dart';
import 'package:vamos_cartographie/domain_features/geosearch/data/geosearch_remote_datasource.dart';

extension GeosearchRequestExceptionX on GeosearchRequestException {
  GeosearchFailure toFailure() => switch (code) {
    'BAD_USER_INPUT' => InvalidSearchFailure(message ?? 'Recherche invalide.'),
    'SEARCH_UNAVAILABLE' => const SearchUnavailableFailure(),
    'POI_UNAVAILABLE' => const PoiUnavailableFailure(),
    _ => const SearchNetworkFailure(),
  };
}
