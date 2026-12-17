import '../models/plot_model.dart';
import '../services/database_service.dart';

class PlotRepository {
  PlotRepository._();

  static final PlotRepository instance =
  PlotRepository._();

  final DatabaseService _databaseService =
      DatabaseService.instance;

  Future<List<PlotModel>> getAll(
      int farmId,
      ) async {
    return _databaseService.getPlots(
      farmId,
    );
  }

  Future<PlotModel?> getById(
      int id,
      ) async {
    return _databaseService.getPlotById(
      id,
    );
  }

  Future<int> add(
      PlotModel plot,
      ) async {
    return _databaseService.insertPlot(
      plot,
    );
  }

  Future<int> update(
      PlotModel plot,
      ) async {
    return _databaseService.updatePlot(
      plot,
    );
  }

  Future<int> delete(
      int id,
      ) async {
    return _databaseService.deletePlot(
      id,
    );
  }

  Future<List<PlotModel>> search(
      int farmId,
      String query,
      ) async {
    final String searchQuery =
    query.trim().toLowerCase();

    final List<PlotModel> plots =
    await getAll(farmId);

    if (searchQuery.isEmpty) {
      return plots;
    }

    return plots.where((PlotModel plot) {
      return plot.name
          .toLowerCase()
          .contains(searchQuery) ||
          plot.area
              .toString()
              .contains(searchQuery) ||
          (plot.notes
              ?.toLowerCase()
              .contains(searchQuery) ??
              false);
    }).toList();
  }
}