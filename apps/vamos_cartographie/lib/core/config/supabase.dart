import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vamos_cartographie/core/network/renewable_http_client.dart';

import 'supabase_config.dart';

abstract final class SupabaseService {
  static Future<void> initialize() async {
    SupabaseConfig.validate();

    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
      httpClient: authHttpClient,
    );
  }

  static SupabaseClient get client {
    return Supabase.instance.client;
  }
}
