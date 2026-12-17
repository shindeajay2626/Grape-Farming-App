import 'package:flutter/material.dart';

import '../../models/farm_model.dart';
import '../../repositories/farm_repository.dart';
import '../plots/plot_list_screen.dart';
import 'add_farm_screen.dart';
import 'edit_farm_screen.dart';

class FarmListScreen extends StatefulWidget {
  const FarmListScreen({super.key});

  @override
  State<FarmListScreen> createState() =>
      _FarmListScreenState();
}

class _FarmListScreenState
    extends State<FarmListScreen> {
  final FarmRepository _repository =
      FarmRepository.instance;

  final TextEditingController _searchController =
  TextEditingController();

  List<FarmModel> _farms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(
      _onSearchChanged,
    );

    _loadFarms();
  }

  @override
  void dispose() {
    _searchController.removeListener(
      _onSearchChanged,
    );

    _searchController.dispose();

    super.dispose();
  }

  Future<void> _loadFarms() async {
    setState(() {
      _loading = true;
    });

    try {
      final List<FarmModel> farms =
      await _repository.getAll();

      if (!mounted) {
        return;
      }

      setState(() {
        _farms = farms;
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
            'Failed to load farms: $e',
          ),
        ),
      );
    }
  }

  Future<void> _onSearchChanged() async {
    final List<FarmModel> farms =
    await _repository.search(
      _searchController.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _farms = farms;
    });
  }

  Future<void> _addFarm() async {
    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddFarmScreen(),
      ),
    );

    if (result == true) {
      await _loadFarms();
    }
  }

  Future<void> _editFarm(
      FarmModel farm,
      ) async {
    if (farm.id == null) {
      return;
    }

    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditFarmScreen(
          farm: farm,
        ),
      ),
    );

    if (result == true) {
      await _loadFarms();
    }
  }

  Future<void> _openPlots(
      FarmModel farm,
      ) async {
    if (farm.id == null) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlotListScreen(
          farmId: farm.id!,
          farmName: farm.name,
        ),
      ),
    );
  }

  Future<void> _deleteFarm(
      FarmModel farm,
      ) async {
    if (farm.id == null) {
      return;
    }

    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Delete Farm',
          ),
          content: Text(
            'Delete "${farm.name}" and all its plots?',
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

    try {
      await _repository.delete(
        farm.id!,
      );

      await _loadFarms();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Farm deleted successfully',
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
            'Failed to delete farm: $e',
          ),
        ),
      );
    }
  }

  String _formatArea(double area) {
    if (area == area.roundToDouble()) {
      return area.toInt().toString();
    }

    return area.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Farms',
        ),
        actions: [
          IconButton(
            onPressed: _loadFarms,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search farms...',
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
                : _farms.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadFarms,
              child: ListView.builder(
                padding:
                const EdgeInsets
                    .fromLTRB(
                  12,
                  0,
                  12,
                  100,
                ),
                itemCount: _farms.length,
                itemBuilder:
                    (
                    BuildContext context,
                    int index,
                    ) {
                  final FarmModel farm =
                  _farms[index];

                  return Card(
                    margin:
                    const EdgeInsets
                        .only(
                      bottom: 10,
                    ),
                    child: ListTile(
                      contentPadding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading:
                      const CircleAvatar(
                        child: Icon(
                          Icons.agriculture,
                        ),
                      ),
                      title: Text(
                        farm.name,
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),
                      subtitle:
                      Padding(
                        padding:
                        const EdgeInsets
                            .only(
                          top: 6,
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [
                            if (farm.location !=
                                null &&
                                farm.location!
                                    .trim()
                                    .isNotEmpty)
                              Text(
                                'Location: ${farm.location}',
                              ),
                            Text(
                              'Area: ${_formatArea(farm.area)} acre',
                            ),
                            const SizedBox(
                              height: 4,
                            ),
                            const Text(
                              'Tap to open plots',
                              style:
                              TextStyle(
                                fontWeight:
                                FontWeight
                                    .w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onTap: () =>
                          _openPlots(farm),
                      trailing:
                      PopupMenuButton<
                          String>(
                        onSelected:
                            (String value) {
                          if (value ==
                              'plots') {
                            _openPlots(
                              farm,
                            );
                          }

                          if (value ==
                              'edit') {
                            _editFarm(
                              farm,
                            );
                          }

                          if (value ==
                              'delete') {
                            _deleteFarm(
                              farm,
                            );
                          }
                        },
                        itemBuilder:
                            (
                            BuildContext
                            context,
                            ) {
                          return const [
                            PopupMenuItem<
                                String>(
                              value:
                              'plots',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons
                                        .grid_view,
                                  ),
                                  SizedBox(
                                    width:
                                    10,
                                  ),
                                  Text(
                                    'Plots',
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem<
                                String>(
                              value:
                              'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons
                                        .edit_outlined,
                                  ),
                                  SizedBox(
                                    width:
                                    10,
                                  ),
                                  Text(
                                    'Edit',
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem<
                                String>(
                              value:
                              'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons
                                        .delete_outline,
                                    color:
                                    Colors.red,
                                  ),
                                  SizedBox(
                                    width:
                                    10,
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
      floatingActionButton:
      FloatingActionButton.extended(
        onPressed: _addFarm,
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'Add Farm',
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons.agriculture,
              size: 64,
              color: Theme.of(context)
                  .colorScheme
                  .primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'No farms found',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your first farm to start managing plots.',
              textAlign:
              TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _addFarm,
              icon: const Icon(
                Icons.add,
              ),
              label: const Text(
                'Add Farm',
              ),
            ),
          ],
        ),
      ),
    );
  }
}