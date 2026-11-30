import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/api_config.dart';
import '../models/rule_model.dart';

class PanduanContactInfo {
  final String hotlinePhone;
  final String hotlineDisplay;
  final String instagramHandle;
  final String instagramUrl;

  const PanduanContactInfo({
    required this.hotlinePhone,
    required this.hotlineDisplay,
    required this.instagramHandle,
    required this.instagramUrl,
  });
}

class PanduanDataResult {
  final List<RuleModel> rules;
  final List<EmergencyContactModel> emergencyContacts;
  final String evacuationMapUrl;
  final PanduanContactInfo contactInfo;
  final bool isOfflineFallback;
  final String? errorMessage;

  const PanduanDataResult({
    required this.rules,
    required this.emergencyContacts,
    required this.contactInfo,
    this.evacuationMapUrl = '',
    this.isOfflineFallback = false,
    this.errorMessage,
  });
}

class PanduanRepository {
  final http.Client _client;

  PanduanRepository({http.Client? client}) : _client = client ?? http.Client();

  PanduanContactInfo getDefaultContactInfo() {
    return const PanduanContactInfo(
      hotlinePhone: '6285161191942',
      hotlineDisplay: '+62 851-6119-1942',
      instagramHandle: '@buper_bedengan',
      instagramUrl: 'https://instagram.com/buper_bedengan',
    );
  }

  PanduanDataResult getFallbackPanduan({String? errorMessage}) {
    return PanduanDataResult(
      rules: dummyRules,
      emergencyContacts: defaultEmergencyContacts,
      contactInfo: getDefaultContactInfo(),
      isOfflineFallback: true,
      errorMessage: errorMessage,
    );
  }

  Future<PanduanDataResult> fetchPanduanData() async {
    try {
      final uri = Uri.parse(ApiConfig.guidesEndpoint);
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return getFallbackPanduan(
          errorMessage: 'Gagal memuat panduan (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      final dynamic rawData = decoded is Map ? decoded['data'] : null;
      if (rawData is! Map) {
        return getFallbackPanduan();
      }

      final List<RuleModel> rules = [];
      final rawRules = rawData['rules'];
      if (rawRules is List) {
        for (int i = 0; i < rawRules.length; i++) {
          final item = rawRules[i];
          if (item is Map) {
            rules.add(RuleModel.fromJson(item, fallbackNumber: i + 1));
          }
        }
      }

      final List<EmergencyContactModel> contacts = [];
      final rawContacts = rawData['emergency_contacts'];
      if (rawContacts is List) {
        for (final item in rawContacts) {
          if (item is Map) {
            final parsed = EmergencyContactModel.fromJson(item);
            if (parsed.phoneNumber.isNotEmpty) {
              contacts.add(parsed);
            }
          }
        }
      }

      final evacuationMapUrl = ApiConfig.resolveImageUrl(
        rawData['evacuation_map_url']?.toString(),
      );

      final defaultContact = getDefaultContactInfo();
      final primaryContact = contacts.isNotEmpty
          ? PanduanContactInfo(
              hotlinePhone: contacts.first.phoneNumber,
              hotlineDisplay: contacts.first.phoneNumber,
              instagramHandle: defaultContact.instagramHandle,
              instagramUrl: defaultContact.instagramUrl,
            )
          : defaultContact;

      return PanduanDataResult(
        rules: rules.isNotEmpty ? rules : dummyRules,
        emergencyContacts:
            contacts.isNotEmpty ? contacts : defaultEmergencyContacts,
        evacuationMapUrl: evacuationMapUrl,
        contactInfo: primaryContact,
        isOfflineFallback: false,
      );
    } catch (e) {
      return getFallbackPanduan(
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}
