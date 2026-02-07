import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';

void main() {
  runApp(const ProjectSpeakApp());
}

class ProjectSpeakApp extends StatelessWidget {
  const ProjectSpeakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Project Speak',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isConnected = false;
  bool _isStreaming = false;
  String _currentGesture = "---";
  double _confidence = 0.0;
  List<String> _recognitionHistory = [];
  final int _maxHistoryItems = 20;
  
  // Sensor data
  double _accelX = 0.0, _accelY = 0.0, _accelZ = 0.0;
  double _gyroX = 0.0, _gyroY = 0.0, _gyroZ = 0.0;
  int _sampleCount = 0;
  
  // Connection status
  String _statusMessage = "Disconnected";
  Color _statusColor = Colors.red;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  void _initializeApp() {
    // TODO: Initialize Bluetooth/Serial connection
    // For now, simulate connection
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _statusMessage = "Ready to Connect";
      });
    });
  }

  void _connectToDevice() {
    setState(() {
      _isConnected = true;
      _statusMessage = "Connected to Device";
      _statusColor = Colors.green;
    });
    
    // Simulate sensor data stream
    _simulateSensorData();
  }

  void _startStreaming() {
    if (!_isConnected) {
      _showSnackBar("Please connect to device first");
      return;
    }
    
    setState(() {
      _isStreaming = true;
      _statusMessage = "Streaming...";
    });
    
    _showSnackBar("Streaming started");
  }

  void _stopStreaming() {
    setState(() {
      _isStreaming = false;
      _statusMessage = "Connected (Idle)";
      _statusColor = Colors.green;
    });
    
    _showSnackBar("Streaming stopped");
  }

  void _simulateSensorData() {
    // Simulate receiving sensor data from device
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!_isStreaming) {
        timer.cancel();
        return;
      }
      
      setState(() {
        _accelX = (DateTime.now().millisecond - 500) / 500;
        _accelY = (DateTime.now().millisecond - 500) / 500;
        _accelZ = 9.81 + ((DateTime.now().millisecond - 500) / 1000);
        
        _gyroX = (DateTime.now().millisecond - 500) / 100;
        _gyroY = (DateTime.now().millisecond - 500) / 100;
        _gyroZ = (DateTime.now().millisecond - 500) / 100;
        
        _sampleCount++;
        
        // Simulate gesture recognition
        if (_sampleCount % 10 == 0) {
          _simulateGestureRecognition();
        }
      });
    });
  }

  void _simulateGestureRecognition() {
    final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
    final randomIndex = DateTime.now().millisecond % letters.length;
    final randomGesture = letters[randomIndex];
    final randomConfidence = 0.6 + (DateTime.now().millisecond % 40) / 100;
    
    setState(() {
      _currentGesture = randomGesture;
      _confidence = randomConfidence;
      
      if (randomConfidence > 0.75) {
        _recognitionHistory.insert(0, "$randomGesture (${randomConfidence.toStringAsFixed(2)})");
        if (_recognitionHistory.length > _maxHistoryItems) {
          _recognitionHistory.removeAt(_maxHistoryItems);
        }
      }
    });
  }

  void _clearHistory() {
    setState(() {
      _recognitionHistory.clear();
    });
    _showSnackBar("History cleared");
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Speak'),
        centerTitle: true,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Tooltip(
                message: _statusMessage,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.2),
                    border: Border.all(color: _statusColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _statusMessage,
                        style: TextStyle(color: _statusColor, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Connection Section
                _buildConnectionSection(),
                
                const SizedBox(height: 24),
                
                // Current Gesture Display
                if (_isConnected) ...[
                  _buildGestureDisplay(),
                  
                  const SizedBox(height: 24),
                  
                  // Sensor Data
                  _buildSensorDataSection(),
                  
                  const SizedBox(height: 24),
                  
                  // Controls
                  _buildControlsSection(),
                  
                  const SizedBox(height: 24),
                  
                  // Recognition History
                  _buildHistorySection(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Device Connection',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (!_isConnected)
              Column(
                children: [
                  const Text(
                    'No device connected',
                    style: TextStyle(color: Colors.orange),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _connectToDevice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text('Connect Device'),
                  ),
                ],
              )
            else
              Column(
                children: [
                  const Text(
                    '✓ Connected',
                    style: TextStyle(color: Colors.green),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Samples: $_sampleCount',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGestureDisplay() {
    return Card(
      color: Colors.blue.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              'Current Gesture',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue, width: 3),
              ),
              child: Center(
                child: Text(
                  _currentGesture,
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Confidence: ${(_confidence * 100).toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _confidence,
              minHeight: 8,
              backgroundColor: Colors.grey[800],
              valueColor: AlwaysStoppedAnimation<Color>(
                _confidence > 0.8 ? Colors.green : _confidence > 0.6 ? Colors.yellow : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorDataSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sensor Data',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSensorRow('Accel X', _accelX),
            _buildSensorRow('Accel Y', _accelY),
            _buildSensorRow('Accel Z', _accelZ),
            const Divider(),
            _buildSensorRow('Gyro X', _gyroX),
            _buildSensorRow('Gyro Y', _gyroY),
            _buildSensorRow('Gyro Z', _gyroZ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value.toStringAsFixed(2),
            style: const TextStyle(fontFamily: 'monospace', color: Colors.cyan),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: _isStreaming ? null : _startStreaming,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            disabledBackgroundColor: Colors.grey[700],
          ),
          child: const Text('Start Streaming'),
        ),
        ElevatedButton(
          onPressed: _isStreaming ? _stopStreaming : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            disabledBackgroundColor: Colors.grey[700],
          ),
          child: const Text('Stop Streaming'),
        ),
      ],
    );
  }

  Widget _buildHistorySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recognition History',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _clearHistory,
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_recognitionHistory.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'No recognitions yet',
                  style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _recognitionHistory
                    .map((gesture) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Text(
                            '• $gesture',
                            style: const TextStyle(fontFamily: 'monospace'),
                          ),
                        ))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}
