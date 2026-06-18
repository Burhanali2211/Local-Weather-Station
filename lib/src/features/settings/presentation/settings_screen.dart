import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../domain/device_config.dart';
import '../data/settings_repository.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:http/http.dart' as http;

void showAddDeviceModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _AddDeviceModal(),
  );
}

class _AddDeviceModal extends ConsumerStatefulWidget {
  const _AddDeviceModal();

  @override
  ConsumerState<_AddDeviceModal> createState() => _AddDeviceModalState();
}

class _AddDeviceModalState extends ConsumerState<_AddDeviceModal> {
  int _step = 0; // 0: Select Type, 1: Enter Details
  String? _selectedType; // 'Raspberry Pi' or 'ESP32'
  final _nameController = TextEditingController();
  final _ipController = TextEditingController();
  bool _isTesting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
          decoration: BoxDecoration(
            color: AppColors.glassButton,
            border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _step == 0 
                ? _buildDeviceSelection() 
                : (_step == 1 ? _buildIpInput() : _buildScanner()),
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceSelection() {
    return Column(
      key: const ValueKey('step0'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const Text(
          'Add a New Sensor',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'What kind of device are you setting up?',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: _DeviceCard(
                title: 'Raspberry Pi',
                icon: Icons.developer_board,
                color: Colors.redAccent,
                onTap: () {
                  setState(() {
                    _selectedType = 'Raspberry Pi';
                    _nameController.text = 'My Raspberry Pi';
                    _ipController.text = '';
                    _step = 1;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _DeviceCard(
                title: 'ESP32',
                icon: Icons.memory,
                color: Colors.blueAccent,
                onTap: () {
                  setState(() {
                    _selectedType = 'ESP32';
                    _nameController.text = 'My ESP32';
                    _ipController.text = '';
                    _step = 1;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _DeviceCard(
                title: 'Demo Device',
                icon: Icons.science,
                color: Colors.orangeAccent,
                onTap: () {
                  setState(() {
                    _selectedType = 'Demo Device';
                    _nameController.text = 'Simulated Sensor';
                    _ipController.text = 'demo.local';
                    _step = 1;
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _step = 2;
              _isScanning = true;
            });
            // Simulate network scan
            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                setState(() {
                  _isScanning = false;
                });
              }
            });
          },
          icon: const Icon(Icons.radar, color: Colors.black87),
          label: const Text(
            'Auto-Scan Network',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  bool _isScanning = false;

  Widget _buildScanner() {
    return Column(
      key: const ValueKey('step2'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => setState(() {
                _step = 0;
              }),
            ),
            const Expanded(
              child: Text(
                'Network Scanner',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        const SizedBox(height: 32),
        
        if (_isScanning) ...[
          const Center(
            child: SizedBox(
              height: 60,
              width: 60,
              child: CircularProgressIndicator(
                color: Colors.greenAccent,
                strokeWidth: 4,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Searching local Wi-Fi...',
            style: TextStyle(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
        ] else ...[
          const Text(
            'Discovered Devices',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          _buildDiscoveredDevice(
            name: 'Living Room ESP32',
            ip: '192.168.1.50',
            type: 'ESP32',
            icon: Icons.memory,
            color: Colors.blueAccent,
          ),
          const SizedBox(height: 12),
          _buildDiscoveredDevice(
            name: 'Garden Pi',
            ip: '192.168.1.101',
            type: 'Raspberry Pi',
            icon: Icons.developer_board,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 12),
          _buildDiscoveredDevice(
            name: 'Demo Sensor',
            ip: 'demo.local',
            type: 'Demo Device',
            icon: Icons.science,
            color: Colors.orangeAccent,
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildDiscoveredDevice({
    required String name,
    required String ip,
    required String type,
    required IconData icon,
    required Color color,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = type;
          _nameController.text = name;
          _ipController.text = ip;
          _step = 1;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ip,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _buildIpInput() {
    return Column(
      key: const ValueKey('step1'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => setState(() {
                _step = 0;
                _errorMessage = null;
              }),
            ),
            Expanded(
              child: Text(
                'Configure $_selectedType',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 48), // Balance for back button
          ],
        ),
        const SizedBox(height: 24),
        
        // Name Input
        const Text(
          'Device Name',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black.withValues(alpha: 0.2),
            prefixIcon: const Icon(Icons.label_outline, color: Colors.white54),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // IP Input
        const Text(
          'IP Address',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _ipController,
          style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 2),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: '192.168.1.X',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
            filled: true,
            fillColor: Colors.black.withValues(alpha: 0.2),
            prefixIcon: const Icon(Icons.wifi, color: Colors.white54),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        
        if (_errorMessage != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.redAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: _isTesting ? null : () async {
            if (_ipController.text.isEmpty) return;
            
            setState(() {
              _isTesting = true;
              _errorMessage = null;
            });

            try {
              final mockIps = ['demo.local', '192.168.1.50', '192.168.1.101'];
              if (mockIps.contains(_ipController.text)) {
                // Instantly succeed for demo/mock devices
                await Future.delayed(const Duration(milliseconds: 500));
                
                final device = DeviceConfig(
                  id: const Uuid().v4(),
                  name: _nameController.text.isNotEmpty ? _nameController.text : 'Demo Device',
                  ipAddress: 'demo.local',
                  protocol: DeviceProtocol.rest,
                );
                await ref.read(settingsRepositoryProvider).saveDevice(device);
                ref.invalidate(configuredDevicesProvider);
                if (context.mounted) Navigator.of(context).pop();
                return;
              }

              // Test the connection
              final url = Uri.parse('http://${_ipController.text}/data');
              final response = await http.get(url).timeout(const Duration(seconds: 5));
              
              if (response.statusCode == 200) {
                // Success! Save the device
                final device = DeviceConfig(
                  id: const Uuid().v4(),
                  name: _nameController.text.isNotEmpty ? _nameController.text : 'My $_selectedType',
                  ipAddress: _ipController.text,
                  protocol: DeviceProtocol.rest,
                );
                await ref.read(settingsRepositoryProvider).saveDevice(device);
                ref.invalidate(configuredDevicesProvider);
                if (context.mounted) Navigator.of(context).pop();
              } else {
                setState(() {
                  _errorMessage = 'Connected, but received invalid data (Status ${response.statusCode}).';
                });
              }
            } catch (e) {
              setState(() {
                _errorMessage = 'Could not connect. Ensure the IP is correct and the device is on.';
              });
            } finally {
              if (mounted) {
                setState(() {
                  _isTesting = false;
                });
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.greenAccent.shade400,
            disabledBackgroundColor: Colors.greenAccent.shade400.withValues(alpha: 0.5),
            foregroundColor: Colors.black87,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: _isTesting 
            ? const SizedBox(
                height: 24, 
                width: 24, 
                child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 3)
              )
            : const Text(
                'Test Connection & Save',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DeviceCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 36),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
