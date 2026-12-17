import '../models/farm_model.dart';
import '../services/database_service.dart';

class FarmRepository {
  FarmRepository._();

  static final FarmRepository instance =
  FarmRepository._();

  final DatabaseService _databaseService =
      DatabaseService.instance;

  Future<List<FarmModel>> getAll() async {
    return _databaseService.getFarms();
  }

  Future<FarmModel?> getById(int id) async {
    return _databaseService.getFarmById(id);
  }

  Future<int> add(FarmModel farm) async {
    return _databaseService.insertFarm(farm);
  }

  Future<int> update(FarmModel farm) async {
    return _databaseService.updateFarm(farm);
  }

  Future<int> delete(int id) async {
    return _databaseService.deleteFarm(id);
  }

  Future<List<FarmModel>> search(
      String query,
      ) async {
    final String searchQuery =
    query.trim().toLowerCase();

    final List<FarmModel> farms =
    await getAll();

    if (searchQuery.isEmpty) {
      return farms;
    }

    return farms.where((FarmModel farm) {
      return farm.name
          .toLowerCase()
          .contains(searchQuery) ||
          (farm.location
              ?.toLowerCase()
              .contains(searchQuery) ??
              false) ||
          farm.area
              .toString()
              .contains(searchQuery) ||
          (farm.notes
              ?.toLowerCase()
              .contains(searchQuery) ??
              false);
    }).toList();
  }
}