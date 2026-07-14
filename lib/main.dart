import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:device_preview/device_preview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: false ,
      builder: (context) => const GrowSyncApp(),
    ),
  );
}

class GrowSyncApp extends StatelessWidget {
  const GrowSyncApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Growsync Control Center',
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
          primary: const Color(0xFF10B981),
          secondary: const Color(0xFF06B6D4),
          surface: const Color(0xFF0F172A),
        ),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _rotationController;
  late Animation<double> _fadeLogoAnimation;
  late Animation<double> _scaleLogoAnimation;
  late Animation<double> _fadeTextAnimation;
  late Animation<double> _slideTextAnimation;

  @override
  void initState() {
    super.initState();
    
    // Main animation controller for sequencing
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Continuous rotation for background subtle glow
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Logo entrance animations
    _fadeLogoAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );
    _scaleLogoAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.50, curve: Curves.easeOutBack),
      ),
    );

    // Text elements animations (staggered slightly later)
    _fadeTextAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.40, 0.85, curve: Curves.easeIn),
      ),
    );
    _slideTextAnimation = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.40, 0.85, curve: Curves.fastOutSlowIn),
      ),
    );

    _mainController.forward();

    // Splash navigation timer
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainTabsScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Sleek Gradient and radial lighting background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF031411), // ultra-dark teal
                  Color(0xFF07211B), // dark green-teal forest
                  Color(0xFF0C1D1A), // deep rich slate integration
                ],
              ),
            ),
          ),
          
          // 2. Subtle glowing background environment (Simulates dynamic premium atmosphere)
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Positioned(
                top: MediaQuery.of(context).size.height * 0.25,
                left: MediaQuery.of(context).size.width * 0.1,
                right: MediaQuery.of(context).size.width * 0.1,
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF10B981).withValues(alpha: 0.06),
                        const Color(0xFF06B6D4).withValues(alpha: 0.03),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          
          // 3. Central Core Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Logo Wrapper with premium drop-shadow border glow
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleLogoAnimation.value,
                      child: Opacity(
                        opacity: _fadeLogoAnimation.value,
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF10B981).withValues(alpha: 0.25),
                                blurRadius: 40,
                                spreadRadius: 2,
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: const Color(0xFF000000).withValues(alpha: 0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                            image: const DecorationImage(
                              image: AssetImage('assets/GrowSync.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 45),
                
                // Animated text block
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeTextAnimation.value,
                      child: Transform.translate(
                        offset: Offset(0.0, _slideTextAnimation.value),
                        child: Column(
                          children: [
                            Text(
                              'Growsync Control Center',
                              style: GoogleFonts.outfit(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.8,
                                shadows: [
                                  Shadow(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 24,
                                  height: 1.5,
                                  color: const Color(0xFF10B981).withValues(alpha: 0.6),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                                  child: Icon(
                                    Icons.spa_rounded,
                                    size: 16,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                                Container(
                                  width: 24,
                                  height: 1.5,
                                  color: const Color(0xFF10B981).withValues(alpha: 0.6),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'from Techlink360',
                              style: GoogleFonts.outfit(
                                fontSize: 15,
                                color: const Color(0xFF94A3B8), // slate400
                                fontWeight: FontWeight.w400,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // 4. Subtle loading progress bar at the bottom
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeTextAnimation.value,
                  child: Center(
                    child: SizedBox(
                      width: 140,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: const LinearProgressIndicator(
                          minHeight: 2.5,
                          color: Color(0xFF10B981),
                          backgroundColor: Colors.white10,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class MainGate extends StatefulWidget {
  const MainGate({Key? key}) : super(key: key);

  @override
  State<MainGate> createState() => _MainGateState();
}

class _MainGateState extends State<MainGate> {
  BluetoothAdapterState _adapterState = BluetoothAdapterState.unknown;
  late StreamSubscription<BluetoothAdapterState> _adapterStateSubscription;

  @override
  void initState() {
    super.initState();
    _adapterStateSubscription = FlutterBluePlus.adapterState.listen((state) {
      setState(() {
        _adapterState = state;
      });
    });
  }

  @override
  void dispose() {
    _adapterStateSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_adapterState == BluetoothAdapterState.on) {
      return const DeviceScanScreen();
    }
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.bluetooth_disabled,
                size: 80,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 24),
              Text(
                'Bluetooth is Required',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Please enable Bluetooth on your device to connect to your GrowSync controller.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  color: const Color(0xFF94A3B8), // slate400
                ),
              ),
              const SizedBox(height: 32),
              Container(
                child: Container(
                  child: Container(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          // Only Android supports programmatic turnOn
                          await FlutterBluePlus.turnOn();
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Please enable Bluetooth manually in your system settings: $e'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.bluetooth),
                      label: const Text('Enable Bluetooth'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeviceScanScreen extends StatefulWidget {
  const DeviceScanScreen({Key? key}) : super(key: key);

  @override
  State<DeviceScanScreen> createState() => _DeviceScanScreenState();
}

class _DeviceScanScreenState extends State<DeviceScanScreen> {
  List<ScanResult> _scanResults = [];
  late StreamSubscription<List<ScanResult>> _scanResultsSubscription;
  late StreamSubscription<bool> _isScanningSubscription;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _scanResultsSubscription = FlutterBluePlus.scanResults.listen((results) {
      setState(() {
        _scanResults = results;
      });
    });

    _isScanningSubscription = FlutterBluePlus.isScanning.listen((state) {
      setState(() {
        _isScanning = state;
      });
    });

    startScan();
  }

  @override
  void dispose() {
    _scanResultsSubscription.cancel();
    _isScanningSubscription.cancel();
    super.dispose();
  }

  void startScan() {
    if (!_isScanning) {
      FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    }
  }

  void stopScan() {
    if (_isScanning) {
      FlutterBluePlus.stopScan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredResults = _scanResults.where((r) {
      final name = r.device.platformName.isNotEmpty
          ? r.device.platformName
          : r.advertisementData.advName;
      return name.isNotEmpty;
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GrowSync',
                          style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.w900, // black weight replacement
                            color: const Color(0xFF10B981),
                          ),
                        ),
                        Text(
                          'Control Center',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            color: const Color(0xFF94A3B8), // slate400
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.info_outline,
                            color: Color(0xFF94A3B8),
                            size: 28,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: const Color(0xFF1E293B),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                title: Row(
                                  children: [
                                    Image.asset(
                                      'assets/GrowSync.png',
                                      width: 40,
                                      height: 40,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'About GrowSync',
                                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Growsync Control Center',
                                      style: GoogleFonts.outfit(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: const Color(0xFF10B981),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Version 1.0.2\nCreated by Techlink360',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'A next-generation agricultural platform designed for autonomous irrigation monitoring and control. Using enterprise-grade security and real-time environmental telemetry, the app automatically delivers the exact amount of water your crops need, exactly when they need it.',
                                      style: GoogleFonts.outfit(fontSize: 14),
                                    ),
                                    const SizedBox(height: 20),
                                    const Divider(color: Colors.white10),
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () async {
                                        final url = Uri.parse('https://web.facebook.com/tlink360');
                                        if (await canLaunchUrl(url)) {
                                          await launchUrl(url, mode: LaunchMode.externalApplication);
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.facebook, color: Color(0xFF1877F2)),
                                            const SizedBox(width: 12),
                                            Text(
                                              'Facebook Page',
                                              style: GoogleFonts.outfit(
                                                color: const Color(0xFF06B6D4),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () async {
                                        final url = Uri.parse('mailto:cypherk@gmail.com');
                                        if (await canLaunchUrl(url)) {
                                          await launchUrl(url);
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.email, color: Color(0xFF10B981)),
                                            const SizedBox(width: 12),
                                            Text(
                                              'Email Support',
                                              style: GoogleFonts.outfit(
                                                color: const Color(0xFF06B6D4),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Close'),
                                  )
                                ],
                              ),
                            );
                          },
                          tooltip: 'About Developer',
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            _isScanning ? Icons.stop_circle : Icons.refresh,
                            color: const Color(0xFF10B981),
                            size: 32,
                          ),
                          onPressed: _isScanning ? stopScan : startScan,
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 30),
                if (_isScanning)
                  const LinearProgressIndicator(
                    color: Color(0xFF10B981),
                    backgroundColor: Color(0xFF334155),
                  ),
                const SizedBox(height: 20),
                Text(
                  'Available Controllers Within Range',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filteredResults.isEmpty
                      ? Center(
                          child: Text(
                            'No active controllers found.\nMake sure your device is powered on.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              color: const Color(0xFF64748B), // slate500
                              fontSize: 16,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredResults.length,
                          itemBuilder: (context, index) {
                            final result = filteredResults[index];
                            final displayName = result.device.platformName.isNotEmpty
                                ? result.device.platformName
                                : result.advertisementData.advName;
                            final isTarget = displayName.contains('GrowSync');
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              color: const Color(0xFF1E293B).withOpacity(0.6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: isTarget
                                      ? const Color(0xFF10B981)
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: isTarget
                                      ? const Color(0xFF10B981).withOpacity(0.2)
                                      : Colors.blue.withOpacity(0.2),
                                  child: Icon(
                                    Icons.developer_board,
                                    color: isTarget
                                        ? const Color(0xFF10B981)
                                        : Colors.blue,
                                  ),
                                ),
                                title: Text(
                                  displayName,
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                subtitle: Text(
                                  result.device.remoteId.toString(),
                                  style: GoogleFonts.outfit(
                                    color: const Color(0xFF94A3B8), // slate400
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isTarget
                                        ? const Color(0xFF10B981)
                                        : Colors.blueGrey,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    'Connect',
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  onPressed: () {
                                    stopScan();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DashboardScreen(
                                          device: result.device,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final BluetoothDevice device;

  const DashboardScreen({Key? key, required this.device}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  BluetoothConnectionState _connectionState = BluetoothConnectionState.disconnected;
  late StreamSubscription<BluetoothConnectionState> _connectionStateSubscription;

  BluetoothCharacteristic? _dataChar;
  BluetoothCharacteristic? _wifiChar;
  StreamSubscription<List<int>>? _dataSubscription;

  double _temp = 0.0;
  double _hum = 0.0;
  bool _pump = false;
  String _wifiStatus = "N/A";
  String _ssid = "N/A";
  String _ip = "N/A";
  int _deviceId = 0;
  bool _loading = true;

  bool _schedActive = false;
  int _schedOnMins = 0;
  int _schedRestMins = 0;
  int _schedDelayMins = 0;
  int _schedCycles = 0;
  int _schedCyclesLeft = 0;
  int _schedStage = 0;
  int _schedRemSecs = 0;

  final String serviceUuid = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  final String dataCharUuid = "beb5483e-36e1-4688-b7f5-ea07361b26a8";
  final String wifiCharUuid = "beb5483e-36e1-4688-b7f5-ea07361b26a9";

  @override
  void initState() {
    super.initState();
    _connectionStateSubscription = widget.device.connectionState.listen((state) {
      if (mounted) {
        setState(() {
          _connectionState = state;
        });
      }
      if (state == BluetoothConnectionState.connected) {
        discoverServices();
      } else if (state == BluetoothConnectionState.disconnected) {
        if (mounted) {
          setState(() {
            _loading = false;
          });
        }
      }
    });

    connectDevice();
  }

  @override
  void dispose() {
    _dataSubscription?.cancel();
    _connectionStateSubscription.cancel();
    widget.device.disconnect();
    super.dispose();
  }

  Future<void> connectDevice() async {
    try {
      await widget.device.connect(license: License.nonprofit);
    } catch (e) {
      print("Error connecting: $e");
    }
  }

  Future<void> discoverServices() async {
    try {
      List<BluetoothService> services = await widget.device.discoverServices();
      for (var service in services) {
        if (service.uuid.toString().toLowerCase() == serviceUuid) {
          for (var char in service.characteristics) {
            if (char.uuid.toString().toLowerCase() == dataCharUuid) {
              _dataChar = char;
            } else if (char.uuid.toString().toLowerCase() == wifiCharUuid) {
              _wifiChar = char;
            }
          }
        }
      }

      if (_dataChar != null) {
        await _dataChar!.setNotifyValue(true);
        _dataSubscription = _dataChar!.lastValueStream.listen((value) {
          if (value.isNotEmpty) {
            final rawStr = String.fromCharCodes(value);
            try {
              final data = jsonDecode(rawStr) as Map<String, dynamic>;
              if (mounted) {
                setState(() {
                  _deviceId = data['id'] ?? 0;
                  _temp = (data['temp'] as num?)?.toDouble() ?? 0.0;
                  _hum = (data['hum'] as num?)?.toDouble() ?? 0.0;
                  _pump = (data['pump'] as num?) == 1;
                  _wifiStatus = data['wifi_status'] ?? "N/A";
                  _ssid = data['ssid'] ?? "N/A";
                  _ip = data['ip'] ?? "N/A";
                  
                  _schedActive = (data['sched_active'] as num?) == 1;
                  _schedOnMins = (data['sched_on'] as num?)?.toInt() ?? 0;
                  _schedRestMins = (data['sched_rest'] as num?)?.toInt() ?? 0;
                  _schedDelayMins = (data['sched_delay'] as num?)?.toInt() ?? 0;
                  _schedCycles = (data['sched_cycles'] as num?)?.toInt() ?? 0;
                  _schedCyclesLeft = (data['sched_cycles_left'] as num?)?.toInt() ?? 0;
                  _schedStage = (data['sched_stage'] as num?)?.toInt() ?? 0;
                  _schedRemSecs = (data['sched_rem'] as num?)?.toInt() ?? 0;
                  
                  _loading = false;
                });
              }
            } catch (e) {
              print("JSON parse error: $e");
            }
          }
        });
      }
    } catch (e) {
      print("Error discovering services: $e");
    }
  }

  void togglePump() async {
    if (_wifiChar != null) {
      final cmd = _pump ? "PUMP:0" : "PUMP:1";
      await _wifiChar!.write(utf8.encode(cmd));
      setState(() {
        _pump = !_pump;
      });
    }
  }

  void sendScheduleConfig(bool active, int onMins, int restMins, int delayMins, int cycles) async {
    if (_wifiChar != null) {
      final payload = jsonEncode({
        "sched_active": active ? 1 : 0,
        "on_mins": onMins,
        "rest_mins": restMins,
        "delay_mins": delayMins,
        "cycles": cycles,
      });
      await _wifiChar!.write(utf8.encode(payload));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(active ? 'Irrigation schedule started' : 'Irrigation schedule deactivated')),
        );
      }
    }
  }

  void resetDevice() async {
    if (_wifiChar != null) {
      await _wifiChar!.write(utf8.encode("RESET"));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device reset command sent. Disconnecting...')),
        );
        Navigator.pop(context);
      }
    }
  }

  void sendWifiConfig(String ssid, String pass) async {
    if (_wifiChar != null) {
      final config = jsonEncode({"ssid": ssid, "pass": pass});
      await _wifiChar!.write(utf8.encode(config));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wi-Fi credentials sent. Device restarting...')),
        );
        Navigator.pop(context);
      }
    }
  }

  void showWifiDialog() {
    showDialog(
      context: context,
      builder: (context) => WifiConfigDialog(
        wifiChar: _wifiChar,
        dataStream: _dataChar?.lastValueStream,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = _connectionState == BluetoothConnectionState.connected;
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.device.platformName,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (isConnected)
            IconButton(
              icon: const Icon(Icons.wifi, color: Color(0xFF10B981)),
              onPressed: showWifiDialog,
              tooltip: 'Configure Wi-Fi',
            ),
          IconButton(
            icon: const Icon(Icons.settings_backup_restore, color: Colors.redAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF1E293B),
                  title: const Text('Reset Controller?'),
                  content: const Text(
                      'This will clear saved Wi-Fi credentials and reboot the controller.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                      onPressed: () {
                        Navigator.pop(context);
                        resetDevice();
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
            },
            tooltip: 'Reset Wi-Fi & Device',
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            )
          : !isConnected
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bluetooth_searching, size: 64, color: Color(0xFF64748B)),
                      const SizedBox(height: 16),
                      Text('Disconnected', style: GoogleFonts.outfit(fontSize: 20)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.bluetooth_connected, size: 20),
                        label: Text(
                          'Connect Device',
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        onPressed: connectDevice,
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDeviceHeroCard(),
                          const SizedBox(height: 24),
                          _buildScheduleSection(),
                          const SizedBox(height: 24),
                          Text(
                            'Real-time Telemetry Data',
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          isDesktop
                              ? Row(
                                  children: [
                                    Expanded(
                                      child: _buildTelemetryCard(
                                        'Temperature',
                                        '${_temp.toStringAsFixed(1)} °C',
                                        Icons.thermostat,
                                        const Color(0xFFF59E0B),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildTelemetryCard(
                                        'Humidity',
                                        '${_hum.toStringAsFixed(1)} %',
                                        Icons.water_drop,
                                        const Color(0xFF3B82F6),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildTelemetryCard(
                                      'Temperature',
                                      '${_temp.toStringAsFixed(1)} °C',
                                      Icons.thermostat,
                                      const Color(0xFFF59E0B),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTelemetryCard(
                                      'Humidity',
                                      '${_hum.toStringAsFixed(1)} %',
                                      Icons.water_drop,
                                      const Color(0xFF3B82F6),
                                    ),
                                  ],
                                ),
                          const SizedBox(height: 24),
                          Text(
                            'Upcoming Sensor Expansions',
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GridView.count(
                            crossAxisCount: isDesktop ? 3 : 1,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: isDesktop ? 1.5 : 3.0,
                            children: [
                              _buildTelemetryCard(
                                'Water Moisture',
                                '-- %',
                                Icons.grass,
                                const Color(0xFF10B981),
                                isPlaceholder: true,
                              ),
                              _buildTelemetryCard(
                                'pH Level',
                                '-- pH',
                                Icons.science,
                                const Color(0xFF8B5CF6),
                                isPlaceholder: true,
                              ),
                              _buildTelemetryCard(
                                'NPK Sensor',
                                'N: -- | P: -- | K: --',
                                Icons.grain,
                                const Color(0xFFEC4899),
                                isPlaceholder: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildDeviceHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10B981), Color(0xFF047857)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Device ID: TLP$_deviceId',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFD1FAE5), // emerald.shade100 replacement
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'GrowSync Dashboard',
                    style: GoogleFonts.outfit(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _wifiStatus.toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Connected WiFi SSID',
                    style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFD1FAE5)),
                  ),
                  Text(
                    _ssid.isNotEmpty && _ssid != "N/A" ? _ssid : 'No WiFi Configured',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'IP Address',
                    style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFD1FAE5)),
                  ),
                  Text(
                    _ip,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  GestureDetector(
                    onTap: togglePump,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _pump ? Colors.white : Colors.black26,
                        shape: BoxShape.circle,
                        boxShadow: _pump
                            ? [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                      child: Icon(
                        Icons.power_settings_new,
                        size: 40,
                        color: _pump ? const Color(0xFF10B981) : Colors.white60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Water Pump: ${_pump ? "ON" : "OFF"}',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  )
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTelemetryCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    bool isPlaceholder = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: const Color(0xFF94A3B8), // slate400
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isPlaceholder) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'SOON',
                          style: GoogleFonts.outfit(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      )
                    ]
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isPlaceholder ? const Color(0xFF475569) : Colors.white, // slate600
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = totalSeconds % 60;
    
    List<String> parts = [];
    if (hours > 0) {
      parts.add('${hours}h');
    }
    if (minutes > 0 || hours > 0) {
      parts.add('${minutes}m');
    }
    parts.add('${seconds}s');
    return parts.join(' ');
  }

  String _calculateTimeline() {
    if (!_schedActive || _schedStage == 4 /* Completed */ || _schedStage == 0 /* Inactive */) {
      return "Schedule not running.";
    }
    
    final now = DateTime.now();
    DateTime cycleStartTime;
    DateTime compTime = now;
    
    if (_schedStage == 1 /* STAGE_DELAY */) {
      cycleStartTime = now.add(Duration(seconds: _schedRemSecs));
    } else if (_schedStage == 2 /* STAGE_PUMP_ON */) {
      cycleStartTime = now;
    } else {
      cycleStartTime = now.add(Duration(seconds: _schedRemSecs));
    }
    
    int remainingSecs = 0;
    if (_schedStage == 1 /* STAGE_DELAY */) {
      remainingSecs += _schedRemSecs;
      int N = _schedCyclesLeft;
      if (N > 0) {
        remainingSecs += N * _schedOnMins * 60;
        remainingSecs += (N - 1) * _schedRestMins * 60;
      }
    } else if (_schedStage == 2 /* STAGE_PUMP_ON */) {
      remainingSecs += _schedRemSecs;
      int N = _schedCyclesLeft - 1;
      if (N > 0) {
        remainingSecs += _schedRestMins * 60;
        remainingSecs += N * _schedOnMins * 60;
        remainingSecs += (N - 1) * _schedRestMins * 60;
      }
    } else if (_schedStage == 3 /* STAGE_RESTING */) {
      remainingSecs += _schedRemSecs;
      int N = _schedCyclesLeft;
      if (N > 0) {
        remainingSecs += N * _schedOnMins * 60;
        remainingSecs += (N - 1) * _schedRestMins * 60;
      }
    }
    
    compTime = now.add(Duration(seconds: remainingSecs));
    
    final timeFormat = "${cycleStartTime.hour.toString().padLeft(2, '0')}:${cycleStartTime.minute.toString().padLeft(2, '0')}";
    final compFormat = "${compTime.hour.toString().padLeft(2, '0')}:${compTime.minute.toString().padLeft(2, '0')}";
    
    if (_schedCycles == 0) {
      return "Next Action: $timeFormat (Continuous Mode)";
    } else {
      return "Next Action: $timeFormat | Est. Complete: $compFormat";
    }
  }

  Widget _buildScheduleSection() {
    String stageText = "Inactive";
    Color stageColor = Colors.grey;
    IconData stageIcon = Icons.schedule;
    
    switch (_schedStage) {
      case 1:
        stageText = "Delaying";
        stageColor = const Color(0xFFF59E0B);
        stageIcon = Icons.hourglass_empty;
        break;
      case 2:
        stageText = "Irrigating (Pump ON)";
        stageColor = const Color(0xFF10B981);
        stageIcon = Icons.opacity;
        break;
      case 3:
        stageText = "Resting (Pump OFF)";
        stageColor = const Color(0xFF3B82F6);
        stageIcon = Icons.snooze;
        break;
      case 4:
        stageText = "Completed";
        stageColor = Colors.purple;
        stageIcon = Icons.check_circle_outline;
        break;
    }
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.alarm, color: Color(0xFF10B981), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Scheduled Irrigation',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Switch(
                value: _schedActive,
                activeColor: const Color(0xFF10B981),
                onChanged: (val) {
                  if (val) {
                    _showScheduleConfigDialog();
                  } else {
                    sendScheduleConfig(false, _schedOnMins, _schedRestMins, _schedDelayMins, _schedCycles);
                  }
                },
              )
            ],
          ),
          const SizedBox(height: 16),
          if (_schedActive) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: stageColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: stageColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(stageIcon, color: stageColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Stage: $stageText',
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: stageColor),
                        ),
                        if (_schedStage != 4) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Time Remaining: ${_formatDuration(_schedRemSecs)}',
                            style: GoogleFonts.outfit(fontSize: 13, color: Colors.white70),
                          ),
                        ]
                      ],
                    ),
                  ),
                  if (_schedCycles > 0 && _schedStage != 4)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Cycle: ${_schedCycles - _schedCyclesLeft + 1} / $_schedCycles',
                        style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    )
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _calculateTimeline(),
              style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF94A3B8), fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Configured Schedule:',
                    style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ON: ${_schedOnMins}m | REST: ${_schedRestMins}m | DELAY: ${_schedDelayMins}m',
                    style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600),
                  )
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.settings, size: 16),
                label: const Text('Configure'),
                onPressed: _showScheduleConfigDialog,
              )
            ],
          )
        ],
      ),
    );
  }

  void _showScheduleConfigDialog() {
    final onHoursController = TextEditingController(text: (_schedOnMins ~/ 60).toString());
    final onMinsController = TextEditingController(text: (_schedOnMins % 60).toString());
    
    final restHoursController = TextEditingController(text: (_schedRestMins ~/ 60).toString());
    final restMinsController = TextEditingController(text: (_schedRestMins % 60).toString());
    
    final delayHoursController = TextEditingController(text: (_schedDelayMins ~/ 60).toString());
    final delayMinsController = TextEditingController(text: (_schedDelayMins % 60).toString());
    
    final cyclesController = TextEditingController(text: _schedCycles.toString());
    bool infiniteCycles = _schedCycles == 0;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Configure Irrigation Schedule',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ON Duration:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: onHoursController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Hours', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: onMinsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Minutes', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Rest Interval (Between Cycles):', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: restHoursController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Hours', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: restMinsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Minutes', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Initial Delay before starting:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: delayHoursController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Hours', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: delayMinsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Minutes', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Run Cycles:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cyclesController,
                        enabled: !infiniteCycles,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Number of times', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: infiniteCycles,
                          activeColor: const Color(0xFF10B981),
                          onChanged: (val) {
                            setStateDialog(() {
                              infiniteCycles = val ?? false;
                            });
                          },
                        ),
                        Text('Continuous', style: GoogleFonts.outfit(fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.check, color: Colors.white),
              label: const Text('Apply Schedule'),
              onPressed: () {
                int onHours = int.tryParse(onHoursController.text) ?? 0;
                int onMins = int.tryParse(onMinsController.text) ?? 0;
                int restHours = int.tryParse(restHoursController.text) ?? 0;
                int restMins = int.tryParse(restMinsController.text) ?? 0;
                int delayHours = int.tryParse(delayHoursController.text) ?? 0;
                int delayMins = int.tryParse(delayMinsController.text) ?? 0;
                
                int totalOn = (onHours * 60) + onMins;
                int totalRest = (restHours * 60) + restMins;
                int totalDelay = (delayHours * 60) + delayMins;
                int cycles = infiniteCycles ? 0 : (int.tryParse(cyclesController.text) ?? 1);
                
                sendScheduleConfig(true, totalOn, totalRest, totalDelay, cycles);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class WifiConfigDialog extends StatefulWidget {
  final BluetoothCharacteristic? wifiChar;
  final Stream<List<int>>? dataStream;

  const WifiConfigDialog({
    Key? key,
    required this.wifiChar,
    required this.dataStream,
  }) : super(key: key);

  @override
  State<WifiConfigDialog> createState() => _WifiConfigDialogState();
}

class _WifiConfigDialogState extends State<WifiConfigDialog> {
  final _ssidController = TextEditingController();
  final _passController = TextEditingController();
  List<String> _networks = [];
  bool _scanning = false;
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _ssidController.addListener(_onTextChanged);
    _passController.addListener(_onTextChanged);
    if (widget.dataStream != null) {
      _subscription = widget.dataStream!.listen((value) {
        if (value.isNotEmpty) {
          final rawStr = String.fromCharCodes(value);
          try {
            final data = jsonDecode(rawStr) as Map<String, dynamic>;
            if (data.containsKey('networks')) {
              setState(() {
                _networks = List<String>.from(data['networks']);
                _scanning = false;
              });
            }
          } catch (e) {
            // Ignore format issues from regular telemetry packets
          }
        }
      });
    }
    // Automatically scan on open
    startWifiScan();
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _ssidController.removeListener(_onTextChanged);
    _passController.removeListener(_onTextChanged);
    _subscription?.cancel();
    _ssidController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void startWifiScan() async {
    if (widget.wifiChar != null) {
      setState(() {
        _scanning = true;
      });
      await widget.wifiChar!.write(utf8.encode("SCAN"));
    }
  }

  void resetWifi() async {
    if (widget.wifiChar != null) {
      await widget.wifiChar!.write(utf8.encode("RESET"));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device reset command sent. Reverting to AP Setup Mode...')),
        );
        Navigator.pop(context); // close dialog
        Navigator.pop(context); // pop dashboard to scanner
      }
    }
  }

  void sendWifiConfig() async {
    if (widget.wifiChar != null) {
      final config = jsonEncode({"ssid": _ssidController.text, "pass": _passController.text});
      await widget.wifiChar!.write(utf8.encode(config));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wi-Fi credentials sent. Device restarting...')),
        );
        Navigator.pop(context); // close dialog
        Navigator.pop(context); // pop dashboard to scanner
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Configure Wi-Fi',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: Icon(_scanning ? Icons.sync : Icons.refresh, color: const Color(0xFF10B981)),
            onPressed: _scanning ? null : startWifiScan,
          )
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_scanning) ...[
              const LinearProgressIndicator(color: Color(0xFF10B981), backgroundColor: Color(0xFF334155)),
              const SizedBox(height: 8),
              Text(
                'Scanning for nearby networks...',
                style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 16),
            ] else if (_networks.isNotEmpty) ...[
              Text(
                'Available Networks (Tap to select):',
                style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 150),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: _networks.map((network) {
                      return ListTile(
                        dense: true,
                        title: Text(network, style: GoogleFonts.outfit(color: Colors.white)),
                        trailing: const Icon(Icons.wifi, size: 16, color: Color(0xFF10B981)),
                        onTap: () {
                          setState(() {
                            _ssidController.text = network;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _ssidController,
              decoration: const InputDecoration(
                labelText: 'SSID / Network Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.wifi_find_outlined), // standard icon replacement for find
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withOpacity(0.1),
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.settings_backup_restore),
                label: const Text('Reset Wi-Fi & AP Mode'),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E293B),
                      title: const Text('Confirm Reset'),
                      content: const Text('This will clear Wi-Fi credentials and boot the ESP32 back into AP configuration mode.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                          onPressed: () {
                            Navigator.pop(ctx);
                            resetWifi();
                          },
                          child: const Text('Reset Now'),
                        )
                      ],
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white
          ),
          onPressed: _ssidController.text.isEmpty ? null : sendWifiConfig,
          icon: const Icon(Icons.check),
          label: const Text('Apply & Reboot'),
        ),
      ],
    );
  }
}

class MainTabsScreen extends StatefulWidget {
  const MainTabsScreen({Key? key}) : super(key: key);

  @override
  State<MainTabsScreen> createState() => _MainTabsScreenState();
}

class _MainTabsScreenState extends State<MainTabsScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const MainGate(),
    const MqttDashboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF0F172A),
        selectedItemColor: const Color(0xFF10B981),
        unselectedItemColor: const Color(0xFF64748B),
        selectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.outfit(),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bluetooth),
            label: 'BLE Local Control',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud),
            label: 'MQTT Remote Control',
          ),
        ],
      ),
    );
  }
}

class MqttDashboardScreen extends StatefulWidget {
  const MqttDashboardScreen({Key? key}) : super(key: key);

  @override
  State<MqttDashboardScreen> createState() => _MqttDashboardScreenState();
}

class _MqttDashboardScreenState extends State<MqttDashboardScreen> {
  final _serverController = TextEditingController();
  final _portController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _deviceIdController = TextEditingController(text: "1");

  MqttServerClient? _client;
  bool _connecting = false;
  bool _connected = false;

  // Real-time remote stats
  double _temp = 0.0;
  double _hum = 0.0;
  bool _pump = false;
  String _lastUpdate = "Never";

  @override
  void initState() {
    super.initState();
    _loadMqttCredentials();
  }

  @override
  void dispose() {
    _disconnectMqtt();
    super.dispose();
  }

  Future<void> _loadMqttCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _serverController.text = prefs.getString('mqtt_server') ?? '28179295773a4f9badc4933f58ae515e.s1.eu.hivemq.cloud';
      _portController.text = prefs.getString('mqtt_port') ?? '8883';
      _usernameController.text = prefs.getString('mqtt_user') ?? 'root360ej';
      _passwordController.text = prefs.getString('mqtt_pass') ?? 'Root360ej';
      _deviceIdController.text = prefs.getString('mqtt_device_id') ?? '1';
    });
  }

  Future<void> _saveMqttCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mqtt_server', _serverController.text);
    await prefs.setString('mqtt_port', _portController.text);
    await prefs.setString('mqtt_user', _usernameController.text);
    await prefs.setString('mqtt_pass', _passwordController.text);
    await prefs.setString('mqtt_device_id', _deviceIdController.text);
  }

  void _disconnectMqtt() {
    if (_client != null) {
      _client!.disconnect();
      _client = null;
    }
    setState(() {
      _connected = false;
      _connecting = false;
    });
  }

  Future<void> _connectMqtt() async {
    if (_connecting) return;
    
    await _saveMqttCredentials();

    setState(() {
      _connecting = true;
    });

    final server = _serverController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 1883;
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final devId = _deviceIdController.text.trim();

    final clientId = 'growsync_client_${DateTime.now().millisecondsSinceEpoch}';
    _client = MqttServerClient.withPort(server, clientId, port);

    // Support TLS if port is standard secure SSL 8883
    if (port == 8883) {
      _client!.secure = true;
      final securityContext = SecurityContext.defaultContext;
      
      // Let's Encrypt / HiveMQ Cloud uses ISRG Root X1 CA
      const isrgRootX1 = '''
-----BEGIN CERTIFICATE-----
MIIFazCCA1OgAwIBAgIRAIIQz7DSQONZRGPgu2OCiwAwDQYJKoZIhvcNAQELBQAw
TzELMAkGA1UEBhMCVVMxKTAnBgNVBAoTIEludGVybmV0IFNlY3VyaXR5IFJlc2Vh
cmNoIEdyb3VwMRUwEwYDVQQDEwxJU1JHIFJvb3QgWDEwHhcNMTUwNjA0MTEwNDM4
WhcNMzUwNjA0MTEwNDM4WjBPMQswCQYDVQQGEwJVUzEpMCcGA1UEChMgSW50ZXJu
ZXQgU2VjdXJpdHkgUmVzZWFyY2ggR3JvdXAxFTATBgNVBAMTDElTUkcgUm9vdCBY
MTCCAiIwDQYJKoZIhvcNAQEBBQADggIPADCCAgoCggIBAK3oJHP0FDfzm54rVygc
h77ct984kIxuPOZXoHj3dcKi/vVqbvYATyjb3miGbESTtrFj/RQSa78f0uoxmyF+
0TM8ukj13Xnfs7j/EvEhmkvBioZxaUpmZmyPfjxwv60pIgbz5MDmgK7iS4+3mX6U
A5/TR5d8mUgjU+g4rk8Kb4Mu0UlXjIB0ttov0DiNewNwIRt18jA8+o+u3dpjq+sW
T8KOEUt+zwvo/7V3LvSye0rgTBIlDHCNAymg4VMk7BPZ7hm/ELNKjD+Jo2FR3qyH
B5T0Y3HsLuJvW5iB4YlcNHlsdu87kGJ55tukmi8mxdAQ4Q7e2RCOFvu396j3x+UC
B5iPNgiV5+I3lg02dZ77DnKxHZu8A/lJBdiB3QW0KtZB6awBdpUKD9jf1b0SHzUv
KBds0pjBqAlkd25HN7rOrFleaJ1/ctaJxQZBKT5ZPt0m9STJEadao0xAH0ahmbWn
OlFuhjuefXKnEgV4We0+UXgVCwOPjdAvBbI+e0ocS3MFEvzG6uBQE3xDk3SzynTn
jh8BCNAw1FtxNrQHusEwMFxIt4I7mKZ9YIqioymCzLq9gwQbooMDQaHWBfEbwrbw
qHyGO0aoSCqI3Haadr8faqU9GY/rOPNk3sgrDQoo//fb4hVC1CLQJ13hef4Y53CI
rU7m2Ys6xt0nUW7/vGT1M0NPAgMBAAGjQjBAMA4GA1UdDwEB/wQEAwIBBjAPBgNV
HRMBAf8EBTADAQH/MB0GA1UdDgQWBBR5tFnme7bl5AFzgAiIyBpY9umbbjANBgkq
hkiG9w0BAQsFAAOCAgEAVR9YqbyyqFDQDLHYGmkgJykIrGF1XIpu+ILlaS/V9lZL
ubhzEFnTIZd+50xx+7LSYK05qAvqFyFWhfFQDlnrzuBZ6brJFe+GnY+EgPbk6ZGQ
3BebYhtF8GaV0nxvwuo77x/Py9auJ/GpsMiu/X1+mvoiBOv/2X/qkSsisRcOj/KK
NFtY2PwByVS5uCbMiogziUwthDyC3+6WVwW6LLv3xLfHTjuCvjHIInNzktHCgKQ5
ORAzI4JMPJ+GslWYHb4phowim57iaztXOoJwTdwJx4nLCgdNbOhdjsnvzqvHu7Ur
TkXWStAmzOVyyghqpZXjFaH3pO3JLF+l+/+sKAIuvtd7u+Nxe5AW0wdeRlN8NwdC
jNPElpzVmbUq4JUagEiuTDkHzsxHpFKVK7q4+63SM1N95R1NbdWhscdCb+ZAJzVc
oyyi3B43njTOQ5yOf+1CceWxG1bQVs5ZufpsMljq4Ui0/1lvh+wjChP4kqKOJ2qxq
4RgqsahDYVvTH9w7jXbyLeiNdd8XM2w9U/t7y0Ff/9yi0GE44Za4rF2LN9d11TPA
mRGunUHBcnWEvgJBQl9nJEiU0Zsnvgc/ubhPgXRR4Xq37Z0j4r7g1SgEEzwxA57d
emyPxgcYxn/eR44/KJ4EBs+lVDR3veyJm+kXQ99b21/+jh5Xos1AnX5iItreGCc=
-----END CERTIFICATE-----
''';
      
      try {
        securityContext.setTrustedCertificatesBytes(utf8.encode(isrgRootX1));
      } catch (_) {}
      
      _client!.securityContext = securityContext;
      // Allow connection if handshake encounters root CA trust issues on mobile devices
      _client!.onBadCertificate = (dynamic cert) => true;
    }
    
    _client!.keepAlivePeriod = 20;
    _client!.logging(on: true);
    
    // Force standard MQTT 3.1.1 protocol. HiveMQ Cloud drops older MQIsdp protocol connection attempts.
    _client!.setProtocolV311();
    
    _client!.onDisconnected = () {
      if (mounted) {
        setState(() {
          _connected = false;
          _connecting = false;
        });
      }
    };

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    if (username.isNotEmpty) {
      connMessage.authenticateAs(username, password);
    }
    _client!.connectionMessage = connMessage;

    try {
      await _client!.connect(username, password);
    } catch (e) {
      print('MQTT Client exception - $e');
      _disconnectMqtt();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('MQTT connection failed: $e')),
        );
      }
      return;
    }

    if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
      print('MQTT client connected');
      if (mounted) {
        setState(() {
          _connected = true;
          _connecting = false;
        });
      }

      // Subscribe to telemetry topic: "<DEVICE_ID>/status"
      final topic = '$devId/status';
      _client!.subscribe(topic, MqttQos.atMostOnce);
      
      _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
        final recMess = c[0].payload as MqttPublishMessage;
        final payload = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

        try {
          final data = jsonDecode(payload) as Map<String, dynamic>;
          if (mounted) {
            setState(() {
              _temp = (data['temperature'] as num?)?.toDouble() ?? 0.0;
              _hum = (data['humidity'] as num?)?.toDouble() ?? 0.0;
              _pump = data['pump_status'] == 'ON';
              _lastUpdate = DateTime.now().toLocal().toString().substring(11, 19);
            });
          }
        } catch (e) {
          print('Payload parser error: $e');
        }
      });
    } else {
      print('MQTT client connection failed - status is ${_client!.connectionStatus}');
      _disconnectMqtt();
    }
  }

  void _publishPumpControl(bool turnOn) {
    if (!_connected || _client == null) return;
    
    final devId = _deviceIdController.text.trim();
    final topic = '$devId/pump/control';
    final payload = turnOn ? 'ON' : 'OFF';

    final builder = MqttClientPayloadBuilder();
    builder.addString(payload);

    _client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
    setState(() {
      _pump = turnOn;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'MQTT Cloud Control',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_connected)
            IconButton(
              icon: const Icon(Icons.link_off, color: Colors.redAccent),
              onPressed: _disconnectMqtt,
              tooltip: 'Disconnect Broker',
            )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_connected) _buildConnectionPanel() else _buildDashboardPanel(isDesktop),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionPanel() {
    return Card(
      color: const Color(0xFF1E293B).withOpacity(0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MQTT Server Configuration',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your credentials to link the Control Center app with the remote HiveMQ Cloud broker.',
              style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _serverController,
              decoration: const InputDecoration(
                labelText: 'MQTT Server Host',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.dns),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _portController,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.settings_ethernet),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _deviceIdController,
                    decoration: const InputDecoration(
                      labelText: 'GrowSync Device ID',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.fingerprint),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _connecting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_queue),
                label: Text(
                  _connecting ? 'Connecting...' : 'Connect to MQTT Broker',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                onPressed: _connecting ? null : _connectMqtt,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardPanel(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Device Header Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0284C7), Color(0xFF0369A1)], // blue themed cloud card
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Remote Device ID: ${_deviceIdController.text.trim()}',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFE0F2FE),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'MQTT Cloud Dashboard',
                    style: GoogleFonts.outfit(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Last Status Update: $_lastUpdate',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              // Pump Actuator Circle
              Column(
                children: [
                  GestureDetector(
                    onTap: () => _publishPumpControl(!_pump),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _pump ? Colors.white : Colors.black26,
                        shape: BoxShape.circle,
                        boxShadow: _pump
                            ? [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                      child: Icon(
                        Icons.power_settings_new,
                        size: 40,
                        color: _pump ? const Color(0xFF0284C7) : Colors.white60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pump: ${_pump ? "ON" : "OFF"}',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  )
                ],
              )
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Telemetry via Cloud Broker',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        isDesktop
            ? Row(
                children: [
                  Expanded(
                    child: _buildCloudTelemetryCard(
                      'Temperature',
                      '${_temp.toStringAsFixed(1)} °C',
                      Icons.thermostat,
                      const Color(0xFFF59E0B),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildCloudTelemetryCard(
                      'Humidity',
                      '${_hum.toStringAsFixed(1)} %',
                      Icons.water_drop,
                      const Color(0xFF3B82F6),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  _buildCloudTelemetryCard(
                    'Temperature',
                    '${_temp.toStringAsFixed(1)} °C',
                    Icons.thermostat,
                    const Color(0xFFF59E0B),
                  ),
                  const SizedBox(height: 16),
                  _buildCloudTelemetryCard(
                    'Humidity',
                    '${_hum.toStringAsFixed(1)} %',
                    Icons.water_drop,
                    const Color(0xFF3B82F6),
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildCloudTelemetryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

