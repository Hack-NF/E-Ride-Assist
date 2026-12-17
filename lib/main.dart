import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

enum VehicleStatus { ready, charging, maintenance }

extension VehicleStatusX on VehicleStatus {
  String get label => switch (this) {
        VehicleStatus.ready => 'Ready to ride',
        VehicleStatus.charging => 'Charging',
        VehicleStatus.maintenance => 'Needs service',
      };

  IconData get icon => switch (this) {
        VehicleStatus.ready => Icons.check_circle_outline,
        VehicleStatus.charging => Icons.battery_charging_full,
        VehicleStatus.maintenance => Icons.build_outlined,
      };

  Color get color => switch (this) {
        VehicleStatus.ready => Colors.green,
        VehicleStatus.charging => Colors.orange,
        VehicleStatus.maintenance => Colors.red,
      };
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.model,
    required this.batteryLevel,
    required this.rangeKm,
    required this.status,
  });

  final String id;
  final String name;
  final String model;
  final int batteryLevel;
  final int rangeKm;
  final VehicleStatus status;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Ride Assist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'My Garage'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<Vehicle> _vehicles = <Vehicle>[
    const Vehicle(
      id: '1',
      name: 'Nova E-Bike',
      model: 'Urban Commuter 500W',
      batteryLevel: 82,
      rangeKm: 45,
      status: VehicleStatus.ready,
    ),
    const Vehicle(
      id: '2',
      name: 'Volt Scooter',
      model: 'Foldable City 350W',
      batteryLevel: 38,
      rangeKm: 22,
      status: VehicleStatus.charging,
    ),
    const Vehicle(
      id: '3',
      name: 'Trail Rider',
      model: 'All-Terrain 750W',
      batteryLevel: 61,
      rangeKm: 58,
      status: VehicleStatus.maintenance,
    ),
  ];

  String _searchQuery = '';

  List<Vehicle> get _visibleVehicles {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _vehicles;
    }
    return _vehicles
        .where(
          (vehicle) =>
              vehicle.name.toLowerCase().contains(query) ||
              vehicle.model.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _GarageSummary(
              total: _vehicles.length,
              ready: _vehicles
                  .where((vehicle) => vehicle.status == VehicleStatus.ready)
                  .length,
              charging: _vehicles
                  .where((vehicle) => vehicle.status == VehicleStatus.charging)
                  .length,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                key: const Key('garage-search-field'),
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  labelText: 'Search vehicles',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          key: const Key('clear-search-button'),
                          icon: const Icon(Icons.close),
                          tooltip: 'Clear search',
                          onPressed: () {
                            setState(() => _searchQuery = '');
                          },
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(child: _buildVehicleList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddVehicleDialog,
        tooltip: 'Add vehicle',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildVehicleList() {
    if (_vehicles.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.two_wheeler, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Your garage is empty',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'Add your first e-ride to start tracking its battery and service status.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final vehicles = _visibleVehicles;
    if (vehicles.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No vehicles match your search.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: vehicles.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final vehicle = vehicles[index];
        return _VehicleCard(
          vehicle: vehicle,
          onTap: () => _showVehicleDetails(vehicle),
          onDelete: () => _removeVehicle(vehicle),
        );
      },
    );
  }

  Future<void> _showAddVehicleDialog() async {
    final vehicle = await showDialog<Vehicle>(
      context: context,
      builder: (_) => const _AddVehicleDialog(),
    );
    if (vehicle == null || !mounted) {
      return;
    }

    setState(() => _vehicles.add(vehicle));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${vehicle.name} added to the garage')),
    );
  }

  Future<void> _showVehicleDetails(Vehicle vehicle) async {
    if (!mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(vehicle.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(vehicle.model),
            const SizedBox(height: 16),
            _DetailRow(
              icon: Icons.battery_std,
              label: 'Battery',
              value: '${vehicle.batteryLevel}%',
            ),
            _DetailRow(
              icon: Icons.speed,
              label: 'Estimated range',
              value: '${vehicle.rangeKm} km',
            ),
            _DetailRow(
              icon: vehicle.status.icon,
              label: 'Status',
              value: vehicle.status.label,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              _removeVehicle(vehicle);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _removeVehicle(Vehicle vehicle) {
    final index = _vehicles.indexWhere((item) => item.id == vehicle.id);
    if (index == -1) {
      return;
    }

    setState(() => _vehicles.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${vehicle.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _vehicles.insert(index, vehicle));
          },
        ),
      ),
    );
  }
}

class _GarageSummary extends StatelessWidget {
  const _GarageSummary({
    required this.total,
    required this.ready,
    required this.charging,
  });

  final int total;
  final int ready;
  final int charging;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SummaryCard(
              icon: Icons.two_wheeler,
              value: '$total',
              label: 'Vehicles',
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(
              icon: Icons.check_circle_outline,
              value: '$ready',
              label: 'Ready',
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(
              icon: Icons.battery_charging_full,
              value: '$charging',
              label: 'Charging',
              color: Colors.orange,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.onTap,
    required this.onDelete,
  });

  final Vehicle vehicle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: vehicle.status.color,
          child: Icon(vehicle.status.icon, color: Colors.white),
        ),
        title: Text(
          vehicle.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 4),
            Text(
              vehicle.model,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                _InfoTag(icon: Icons.battery_std, label: '${vehicle.batteryLevel}%'),
                _InfoTag(icon: Icons.speed, label: '${vehicle.rangeKm} km'),
                _StatusTag(status: vehicle.status),
              ],
            ),
            const SizedBox(height: 4),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Remove ${vehicle.name}',
          onPressed: onDelete,
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.status});

  final VehicleStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(status.icon, size: 14, color: status.color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: status.color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _AddVehicleDialog extends StatefulWidget {
  const _AddVehicleDialog();

  @override
  State<_AddVehicleDialog> createState() => _AddVehicleDialogState();
}

class _AddVehicleDialogState extends State<_AddVehicleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _modelController = TextEditingController();
  final _batteryController = TextEditingController();
  final _rangeController = TextEditingController();
  VehicleStatus _status = VehicleStatus.ready;

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _batteryController.dispose();
    _rangeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add vehicle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                key: const Key('vehicle-name-field'),
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Vehicle name'),
                validator: (value) => _validateRequired(value, 'name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('vehicle-model-field'),
                controller: _modelController,
                decoration: const InputDecoration(labelText: 'Model'),
                validator: (value) => _validateRequired(value, 'model'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('vehicle-battery-field'),
                controller: _batteryController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Battery level (%)',
                ),
                validator: (value) {
                  final battery = int.tryParse(value?.trim() ?? '');
                  if (battery == null || battery < 0 || battery > 100) {
                    return 'Enter a value from 0 to 100';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('vehicle-range-field'),
                controller: _rangeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Range (km)'),
                validator: (value) {
                  final range = int.tryParse(value?.trim() ?? '');
                  if (range == null || range < 0) {
                    return 'Enter a valid range';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<VehicleStatus>(
                key: const Key('vehicle-status-field'),
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: VehicleStatus.values
                    .map(
                      (status) => DropdownMenuItem<VehicleStatus>(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
                onChanged: (status) {
                  if (status != null) {
                    setState(() => _status = status);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add vehicle'),
        ),
      ],
    );
  }

  String? _validateRequired(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter a $field';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final vehicle = Vehicle(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      model: _modelController.text.trim(),
      batteryLevel: int.parse(_batteryController.text.trim()),
      rangeKm: int.parse(_rangeController.text.trim()),
      status: _status,
    );
    Navigator.of(context).pop<Vehicle>(vehicle);
  }
}
