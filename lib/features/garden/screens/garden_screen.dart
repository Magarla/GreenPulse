
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key});

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen> {
  final List<Map<String, dynamic>> _plants = [
    {
      'name': 'Tomato Plant',
      'type': 'Vegetable',
      'moisture': '60%',
      'frequency': 'Daily',
      'icon': Icons.spa,
      'color': Colors.green,
    },
    {
      'name': 'Rose Plant',
      'type': 'Flower',
      'moisture': '55%',
      'frequency': 'Every 2 days',
      'icon': Icons.local_florist,
      'color': Colors.pink,
    },
    {
      'name': 'Tulsi Plant',
      'type': 'Herb',
      'moisture': '50%',
      'frequency': 'Daily',
      'icon': Icons.eco,
      'color': Colors.teal,
    },
    {
      'name': 'Chilli Plant',
      'type': 'Vegetable',
      'moisture': '65%',
      'frequency': 'Daily',
      'icon': Icons.grass,
      'color': Colors.orange,
    },
  ];

  void _showAddPlantDialog() {
    final nameController = TextEditingController();
    final moistureController = TextEditingController();

    String selectedType = 'Vegetable';
    String selectedFrequency = 'Daily';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Plant'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Plant Name',
                        prefixIcon: Icon(Icons.eco),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Plant Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Vegetable',
                          child: Text('Vegetable'),
                        ),
                        DropdownMenuItem(
                          value: 'Flower',
                          child: Text('Flower'),
                        ),
                        DropdownMenuItem(
                          value: 'Herb',
                          child: Text('Herb'),
                        ),
                        DropdownMenuItem(
                          value: 'Fruit',
                          child: Text('Fruit'),
                        ),
                        DropdownMenuItem(
                          value: 'Other',
                          child: Text('Other'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedType = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: moistureController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Required Soil Moisture (%)',
                        prefixIcon: Icon(Icons.water_drop_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      initialValue: selectedFrequency,
                      decoration: const InputDecoration(
                        labelText: 'Watering Frequency',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Daily',
                          child: Text('Daily'),
                        ),
                        DropdownMenuItem(
                          value: 'Every 2 days',
                          child: Text('Every 2 days'),
                        ),
                        DropdownMenuItem(
                          value: 'Weekly',
                          child: Text('Weekly'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedFrequency = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final moisture = moistureController.text.trim();
                    final moistureValue = int.tryParse(moisture);

                    if (name.isEmpty ||
                        moistureValue == null ||
                        moistureValue < 0 ||
                        moistureValue > 100) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Enter a plant name and moisture from 0 to 100.',
                          ),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      _plants.add({
                        'name': name,
                        'type': selectedType,
                        'moisture': '$moistureValue%',
                        'frequency': selectedFrequency,
                        'icon': Icons.local_florist,
                        'color': AppColors.primary,
                      });
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text('$name added successfully!'),
                      ),
                    );
                  },
                  child: const Text('Add Plant'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      moistureController.dispose();
    });
  }

  void _deletePlant(int index) {
    final plantName = _plants[index]['name'] as String;

    setState(() {
      _plants.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$plantName removed from your garden.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'My Garden',
          style: AppTextStyles.title,
        ),
        actions: [
          IconButton(
            onPressed: _showAddPlantDialog,
            icon: const Icon(
              Icons.add_circle_outline,
              color: AppColors.primary,
              size: 27,
            ),
            tooltip: 'Add Plant',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddPlantDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Plant'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGardenSummary(),
            const SizedBox(height: 25),
            _buildSectionHeader(),
            const SizedBox(height: 15),
            if (_plants.isEmpty)
              _buildEmptyState()
            else
              ...List.generate(
                _plants.length,
                    (index) => _buildPlantCard(index),
              ),
            const SizedBox(height: 85),
          ],
        ),
      ),
    );
  }

  Widget _buildGardenSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Grow a Healthier Garden 🌱',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage your plants and their watering requirements.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _summaryItem(
                Icons.local_florist,
                '${_plants.length}',
                'Total Plants',
              ),
              const SizedBox(width: 35),
              _summaryItem(
                Icons.water_drop_outlined,
                '62%',
                'Garden Moisture',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(
      IconData icon,
      String value,
      String label,
      ) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 25),
        const SizedBox(width: 9),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Your Plants',
          style: AppTextStyles.title,
        ),
        Text(
          '${_plants.length} plants',
          style: AppTextStyles.subtitle,
        ),
      ],
    );
  }

  Widget _buildPlantCard(int index) {
    final plant = _plants[index];
    final color = plant['color'] as Color;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                plant['icon'] as IconData,
                color: color,
                size: 30,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plant['name'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plant['type'] as String,
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.water_drop_outlined,
                        color: AppColors.info,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Moisture: ${plant['moisture']}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.primary,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Watering: ${plant['frequency']}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  _deletePlant(index);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Remove Plant'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const Icon(
              Icons.local_florist_outlined,
              color: AppColors.secondary,
              size: 65,
            ),
            const SizedBox(height: 15),
            Text(
              'No Plants Added',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap Add Plant to start building your garden.',
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle,
            ),
          ],
        ),
      ),
    );
  }
}
