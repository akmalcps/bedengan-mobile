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

class PanduanRepository {
  List<RuleModel> getRules() {
    return dummyRules;
  }

  PanduanContactInfo getContactInfo() {
    return const PanduanContactInfo(
      hotlinePhone: '6285161191942',
      hotlineDisplay: '+62 851-6119-1942',
      instagramHandle: '@buper_bedengan',
      instagramUrl: 'https://instagram.com/buper_bedengan',
    );
  }
}
