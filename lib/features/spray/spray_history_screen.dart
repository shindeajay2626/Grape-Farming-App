import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../models/spray_model.dart';
import '../../repositories/spray_repository.dart';
import 'add_spray_screen.dart';
import 'edit_spray_screen.dart';
import 'spray_details_screen.dart';

class SprayHistoryScreen extends StatefulWidget {
  const SprayHistoryScreen({super.key});

  @override
  State<SprayHistoryScreen> createState() =>
      _SprayHistoryScreenState();
}

class _SprayHistoryScreenState
    extends State<SprayHistoryScreen> {
  final SprayRepository _repository =
      SprayRepository.instance;

  final TextEditingController _searchController =
  TextEditingController();

  List<SprayModel> _sprays = [];

  @override
  void initState() {
    super.initState();

    _loadSprays();
  }

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }

  // =========================================================
  // LOAD SPRAYS
  // =========================================================

  Future<void> _loadSprays() async {
    await _repository.reload();

    if (!mounted) {
      return;
    }

    setState(() {
      _sprays = _repository.search(
        _searchController.text,
      );
    });
  }

  // =========================================================
  // ADD SPRAY
  // =========================================================

  Future<void> _addSpray() async {
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
        const AddSprayScreen(),
      ),
    );

    if (!mounted) {
      return;
    }

    if (result == true) {
      await _loadSprays();
    }
  }

  // =========================================================
  // EDIT SPRAY
  // =========================================================

  Future<void> _editSpray(
      SprayModel spray,
      ) async {
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditSprayScreen(
          spray: spray,
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (result == true) {
      await _loadSprays();
    }
  }

  // =========================================================
  // DELETE SPRAY
  // =========================================================

  Future<void> _deleteSpray(
      SprayModel spray,
      ) async {
    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (
          BuildContext dialogContext,
          ) {
        return AlertDialog(
          title: const Text(
            'Delete Spray Record',
          ),
          content: Text(
            'Delete "${spray.medicineName}" spray record?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    if (confirmed != true) {
      return;
    }

    if (spray.id != null) {
      await _repository.delete(
        spray.id!,
      );
    }

    if (!mounted) {
      return;
    }

    await _loadSprays();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Spray record deleted',
        ),
      ),
    );
  }

  // =========================================================
  // OPEN DETAILS
  // =========================================================

  void _openDetails(
      SprayModel spray,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SprayDetailsScreen(
              spray: spray,
            ),
      ),
    );
  }

  // =========================================================
  // SPRAY CARD
  // =========================================================

  Widget _sprayCard(
      SprayModel spray,
      ) {
    final bool hasFarm =
        spray.farmName != null &&
            spray.farmName!.trim().isNotEmpty;

    final bool hasPlot =
        spray.plotName != null &&
            spray.plotName!.trim().isNotEmpty;

    return Card(
      child: InkWell(
        onTap: () {
          _openDetails(spray);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // =================================================
              // ICON
              // =================================================

              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.water_drop,
                  color: Colors.green,
                ),
              ),

              const SizedBox(
                width: 14,
              ),

              // =================================================
              // SPRAY INFORMATION
              // =================================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    // -------------------------------------------------
                    // MEDICINE
                    // -------------------------------------------------

                    Text(
                      spray.medicineName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    // -------------------------------------------------
                    // FARM
                    // -------------------------------------------------

                    if (hasFarm) ...[
                      const SizedBox(
                        height: 6,
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.agriculture,
                            size: 16,
                            color:
                            Colors.green.shade700,
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Expanded(
                            child: Text(
                              'Farm: ${spray.farmName}',
                              style: TextStyle(
                                color: Colors
                                    .grey
                                    .shade700,
                                fontWeight:
                                FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    // -------------------------------------------------
                    // PLOT
                    // -------------------------------------------------

                    if (hasPlot) ...[
                      const SizedBox(
                        height: 3,
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.grid_view,
                            size: 16,
                            color:
                            Colors.green.shade700,
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Expanded(
                            child: Text(
                              'Plot: ${spray.plotName}',
                              style: TextStyle(
                                color: Colors
                                    .grey
                                    .shade700,
                                fontWeight:
                                FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    // -------------------------------------------------
                    // DATE
                    // -------------------------------------------------

                    const SizedBox(
                      height: 6,
                    ),

                    Text(
                      AppDateUtils.formatDate(
                        spray.sprayDate,
                      ),
                    ),

                    // -------------------------------------------------
                    // DAY
                    // -------------------------------------------------

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      spray.day,
                      style: TextStyle(
                        color:
                        Colors.grey.shade700,
                      ),
                    ),

                    // -------------------------------------------------
                    // DOSE + WATER
                    // -------------------------------------------------

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      'Dose: ${spray.dose}   Water: ${spray.waterQuantity}',
                      style: TextStyle(
                        color:
                        Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

              // =================================================
              // MENU
              // =================================================

              PopupMenuButton<String>(
                onSelected:
                    (String value) {
                  if (value == 'edit') {
                    _editSpray(spray);
                  }

                  if (value == 'delete') {
                    _deleteSpray(spray);
                  }
                },
                itemBuilder:
                    (BuildContext context) {
                  return const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(
                        'Edit',
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Spray History',
        ),
      ),

      // =======================================================
      // BODY
      // =======================================================

      body: Column(
        children: [
          // ===================================================
          // SEARCH
          // ===================================================

          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller:
              _searchController,
              onChanged: (
                  String value,
                  ) {
                setState(() {
                  _sprays =
                      _repository.search(
                        value,
                      );
                });
              },
              decoration:
              InputDecoration(
                hintText:
                'Search spray history',
                prefixIcon:
                const Icon(
                  Icons.search,
                ),
                suffixIcon:
                _searchController
                    .text
                    .isEmpty
                    ? null
                    : IconButton(
                  onPressed: () {
                    _searchController
                        .clear();

                    setState(() {
                      _sprays =
                          _repository
                              .search(
                            '',
                          );
                    });
                  },
                  icon:
                  const Icon(
                    Icons.clear,
                  ),
                ),
                border:
                OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
                ),
              ),
            ),
          ),

          // ===================================================
          // SPRAY LIST
          // ===================================================

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadSprays,
              child: _sprays.isEmpty
                  ? ListView(
                physics:
                const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 180,
                  ),
                  Column(
                    mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 70,
                        color:
                        Colors.grey,
                      ),
                      SizedBox(
                        height: 12,
                      ),
                      Text(
                        'No spray records found',
                        style:
                        TextStyle(
                          fontSize: 18,
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),
                      SizedBox(
                        height: 6,
                      ),
                      Text(
                        'Tap + to add spray',
                      ),
                    ],
                  ),
                ],
              )
                  : ListView.builder(
                physics:
                const AlwaysScrollableScrollPhysics(),
                padding:
                const EdgeInsets.only(
                  left: 8,
                  right: 8,
                  bottom: 90,
                ),
                itemCount:
                _sprays.length,
                itemBuilder:
                    (
                    BuildContext context,
                    int index,
                    ) {
                  return _sprayCard(
                    _sprays[index],
                  );
                },
              ),
            ),
          ),
        ],
      ),

      // =======================================================
      // ADD SPRAY BUTTON
      // =======================================================

      floatingActionButton:
      FloatingActionButton.extended(
        onPressed: _addSpray,
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'Add Spray',
        ),
      ),
    );
  }
}