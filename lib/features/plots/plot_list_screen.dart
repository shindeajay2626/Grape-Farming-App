import 'package:flutter/material.dart';

import '../../models/plot_model.dart';
import '../../repositories/plot_repository.dart';
import 'add_plot_screen.dart';
import 'edit_plot_screen.dart';

class PlotListScreen extends StatefulWidget {
  final int farmId;
  final String farmName;

  const PlotListScreen({
    super.key,
    required this.farmId,
    required this.farmName,
  });

  @override
  State<PlotListScreen> createState() =>
      _PlotListScreenState();
}

class _PlotListScreenState
    extends State<PlotListScreen> {
  final PlotRepository _repository =
      PlotRepository.instance;

  final TextEditingController _searchController =
  TextEditingController();

  List<PlotModel> _plots = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(
      _onSearchChanged,
    );

    _loadPlots();
  }

  @override
  void dispose() {
    _searchController.removeListener(
      _onSearchChanged,
    );

    _searchController.dispose();

    super.dispose();
  }

  // =========================================================
  // LOAD PLOTS
  // =========================================================

  Future<void> _loadPlots() async {
    setState(() {
      _loading = true;
    });

    try {
      final List<PlotModel> plots =
      await _repository.getAll(
        widget.farmId,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _plots = plots;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to load plots: $e',
          ),
        ),
      );
    }
  }

  // =========================================================
  // SEARCH
  // =========================================================

  Future<void> _onSearchChanged() async {
    final List<PlotModel> plots =
    await _repository.search(
      widget.farmId,
      _searchController.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _plots = plots;
    });
  }

  // =========================================================
  // ADD PLOT
  // =========================================================

  Future<void> _addPlot() async {
    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddPlotScreen(
          farmId: widget.farmId,
          farmName: widget.farmName,
        ),
      ),
    );

    if (result == true) {
      await _loadPlots();
    }
  }

  // =========================================================
  // EDIT PLOT
  // =========================================================

  Future<void> _editPlot(
      PlotModel plot,
      ) async {
    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditPlotScreen(
          plot: plot,
          farmName: widget.farmName,
        ),
      ),
    );

    if (result == true) {
      await _loadPlots();
    }
  }

  // =========================================================
  // DELETE PLOT
  // =========================================================

  Future<void> _deletePlot(
      PlotModel plot,
      ) async {
    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Delete Plot',
          ),
          content: Text(
            'Are you sure you want to delete "${plot.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    if (plot.id == null) {
      return;
    }

    try {
      await _repository.delete(
        plot.id!,
      );

      await _loadPlots();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Plot deleted successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to delete plot: $e',
          ),
        ),
      );
    }
  }

  // =========================================================
  // FORMAT AREA
  // =========================================================

  String _formatArea(double area) {
    if (area == area.roundToDouble()) {
      return area.toInt().toString();
    }

    return area.toStringAsFixed(2);
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.farmName,
        ),
        actions: [
          IconButton(
            onPressed: _loadPlots,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      // =======================================================
      // BODY
      // =======================================================

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search plots...',
                prefixIcon: const Icon(
                  Icons.search,
                ),
                suffixIcon:
                _searchController.text.isEmpty
                    ? null
                    : IconButton(
                  onPressed: () {
                    _searchController.clear();
                  },
                  icon: const Icon(
                    Icons.clear,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(
              child:
              CircularProgressIndicator(),
            )
                : _plots.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadPlots,
              child: ListView.builder(
                padding:
                const EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  100,
                ),
                itemCount: _plots.length,
                itemBuilder:
                    (
                    BuildContext context,
                    int index,
                    ) {
                  final PlotModel plot =
                  _plots[index];

                  return Card(
                    margin:
                    const EdgeInsets.only(
                      bottom: 10,
                    ),
                    child: ListTile(
                      contentPadding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),

                      // ---------------------------------
                      // ICON
                      // ---------------------------------

                      leading: CircleAvatar(
                        child: const Icon(
                          Icons.grid_view,
                        ),
                      ),

                      // ---------------------------------
                      // TITLE
                      // ---------------------------------

                      title: Text(
                        plot.name,
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      // ---------------------------------
                      // DETAILS
                      // ---------------------------------

                      subtitle: Padding(
                        padding:
                        const EdgeInsets.only(
                          top: 6,
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [
                            Text(
                              'Area: ${_formatArea(plot.area)} acre',
                            ),
                            if (plot.notes !=
                                null &&
                                plot.notes!
                                    .trim()
                                    .isNotEmpty)
                              Text(
                                plot.notes!,
                              ),
                          ],
                        ),
                      ),

                      // ---------------------------------
                      // THREE DOT MENU
                      // ---------------------------------

                      trailing:
                      PopupMenuButton<String>(
                        onSelected:
                            (String value) {
                          if (value ==
                              'edit') {
                            _editPlot(
                              plot,
                            );
                          }

                          if (value ==
                              'delete') {
                            _deletePlot(
                              plot,
                            );
                          }
                        },
                        itemBuilder:
                            (
                            BuildContext context,
                            ) {
                          return const [
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit,
                                  ),
                                  SizedBox(
                                    width: 12,
                                  ),
                                  Text(
                                    'Edit',
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons
                                        .delete_outline,
                                    color:
                                    Colors.red,
                                  ),
                                  SizedBox(
                                    width: 12,
                                  ),
                                  Text(
                                    'Delete',
                                  ),
                                ],
                              ),
                            ),
                          ];
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),

      // =======================================================
      // ADD PLOT BUTTON
      // =======================================================

      floatingActionButton:
      FloatingActionButton.extended(
        onPressed: _addPlot,
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'Add Plot',
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons.grid_view,
              size: 64,
              color:
              Theme.of(context)
                  .colorScheme
                  .primary,
            ),

            const SizedBox(height: 16),

            const Text(
              'No plots found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Add the first plot to ${widget.farmName}',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: _addPlot,
              icon: const Icon(
                Icons.add,
              ),
              label: const Text(
                'Add Plot',
              ),
            ),
          ],
        ),
      ),
    );
  }
}