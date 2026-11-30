import '../models/ground_model.dart';
import '../services/ground_service.dart';

class GroundRepositoryResult {
  final List<GroundModel> grounds;
  final bool isOfflineFallback;
  final String? errorMessage;

  const GroundRepositoryResult({
    required this.grounds,
    this.isOfflineFallback = false,
    this.errorMessage,
  });
}

class GroundRepository {
  final GroundService _service;

  GroundRepository({GroundService? service})
      : _service = service ?? GroundService();

  Future<GroundRepositoryResult> fetchGrounds() async {
    try {
      final rawList = await _service.fetchRawGrounds();
      final parsed = rawList.map(GroundModel.fromJson).toList();
      if (parsed.isNotEmpty) {
        return GroundRepositoryResult(
          grounds: parsed,
          isOfflineFallback: false,
        );
      }

      return GroundRepositoryResult(
        grounds: dummyGrounds,
        isOfflineFallback: true,
        errorMessage:
            'Data zona dari server kosong. Menampilkan data cadangan lokal.',
      );
    } catch (e) {
      return GroundRepositoryResult(
        grounds: dummyGrounds,
        isOfflineFallback: true,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}
