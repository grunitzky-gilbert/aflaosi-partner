import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DynamicLinkHandler {


  Future<String> createProductLink2({
    required String product_code,
    required String agentCode,
    required String title,
    required String merchant_uid,
  }) async {
    // Corrected Uri.https usage
    final uri = Uri.https('aflaosi.com', '/api/agentShare', {
      'product_code': product_code,
      'agentCode': agentCode,
      'title': title,
      'merchant_uid': merchant_uid,
    });

    return uri.toString();
  }


  Future<String> createBusinessRefer({
    required String agentCode,
    required String title,
  }) async {
    // Corrected Uri.https usage
    final uri = Uri.https('aflaosi.com', '/api/businessRefer', {
      'agentCode': agentCode,
      'title': title,
    });

    return uri.toString();
  }

  Future<String> createBusiness({
    required String merchant_uid,
    required String title,
  }) async {
    // Corrected Uri.https usage
    final uri = Uri.https('aflaosi.com', '/api/storeRefer', {
      'merchant_uid': merchant_uid,
      'title': title,
    });

    return uri.toString();
  }

   Future<String> createProductLink({
    required String id,
    required String title,
	required String product_key,
  }) async {
    // Corrected Uri.https usage
    final uri = Uri.https('aflaosi.com', '/api/businessShare', {
      'product_code': id,
      'title': title,
	    'product_key':product_key
    });

    return uri.toString();
  }

}
