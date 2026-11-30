import 'package:flutter/foundation.dart';

import '../../data/models/rule_model.dart';
import '../../data/repositories/panduan_repository.dart';

class PanduanViewModel extends ChangeNotifier {
  final PanduanRepository _repository;

  late List<RuleModel> _rules;
  late PanduanContactInfo _contactInfo;

  PanduanViewModel({PanduanRepository? repository})
      : _repository = repository ?? PanduanRepository() {
    _rules = _repository.getRules();
    _contactInfo = _repository.getContactInfo();
  }

  List<RuleModel> get rules => List.unmodifiable(_rules);
  PanduanContactInfo get contactInfo => _contactInfo;

  void refreshRules() {
    _rules = _repository.getRules();
    _contactInfo = _repository.getContactInfo();
    notifyListeners();
  }
}
