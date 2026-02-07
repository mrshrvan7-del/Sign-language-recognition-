/*
 * Project Speak: Firmware Module
 * Purpose: Read IMU/sensor data and stream via Serial/Bluetooth
 * Target: Arduino with MPU6050 or similar IMU
 * Protocol: JSON-formatted data packets
 */

// Simulated sensor values (replace with actual MPU6050 or accelerometer)
float accelX = 0.0, accelY = 0.0, accelZ = 0.0;
float gyroX = 0.0, gyroY = 0.0, gyroZ = 0.0;
unsigned long lastReadTime = 0;
unsigned long sampleCount = 0;

// Configuration
const int SAMPLE_RATE_HZ = 50;  // 50 Hz sampling
const int SAMPLE_INTERVAL_MS = 1000 / SAMPLE_RATE_HZ;  // 20ms
const int BUFFER_SIZE = 256;
char dataBuffer[BUFFER_SIZE];

// Status flags
bool isCalibrated = false;
bool isStreaming = false;

// ============================================================================
// SETUP
// ============================================================================
void setup() {
  // Initialize Serial communication
  Serial.begin(115200);
  delay(1000);
  
  Serial.println("========================================");
  Serial.println("PROJECT SPEAK - FIRMWARE v1.0");
  Serial.println("========================================");
  Serial.println("Initializing sensors...");
  
  // TODO: Initialize actual sensors (MPU6050, etc.)
  // Wire.begin();
  // initMPU6050();
  
  Serial.println("Calibrating sensors...");
  delay(2000);
  isCalibrated = true;
  
  Serial.println("✓ System Ready");
  Serial.println("Commands: START|STOP|CALIBRATE|STATUS");
  Serial.println("========================================");
  
  lastReadTime = millis();
}

// ============================================================================
// MAIN LOOP
// ============================================================================
void loop() {
  // Check for commands from Serial/Bluetooth
  handleSerialInput();
  
  // Stream sensor data if enabled
  if (isStreaming) {
    if (millis() - lastReadTime >= SAMPLE_INTERVAL_MS) {
      readSensors();
      sendDataPacket();
      lastReadTime = millis();
    }
  }
}

// ============================================================================
// SENSOR READING FUNCTIONS
// ============================================================================
void readSensors() {
  /*
   * Read actual sensor values
   * TODO: Replace with actual MPU6050 I2C reading
   * 
   * Example for MPU6050:
   * Wire.beginTransmission(0x68);
   * Wire.write(0x3B);
   * Wire.endTransmission(false);
   * Wire.requestFrom(0x68, 6);
   */
  
  // Simulate realistic sensor data
  accelX = (random(-100, 100) / 100.0);  // -1 to +1 G
  accelY = (random(-100, 100) / 100.0);
  accelZ = 9.81 + (random(-50, 50) / 100.0);  // ~9.81 m/s² gravity + noise
  
  gyroX = (random(-500, 500) / 100.0);   // deg/s
  gyroY = (random(-500, 500) / 100.0);
  gyroZ = (random(-500, 500) / 100.0);
}

// ============================================================================
// DATA PACKET TRANSMISSION
// ============================================================================
void sendDataPacket() {
  /*
   * Send data in JSON format for easy parsing by ML/app
   */
  
  sampleCount++;
  
  // Format: {"ts": timestamp, "accel": [x, y, z], "gyro": [x, y, z], "id": sample_count}
  snprintf(dataBuffer, BUFFER_SIZE,
    "{\"ts\":%lu,\"accel\":[%.2f,%.2f,%.2f],\"gyro\":[%.2f,%.2f,%.2f],\"id\":%lu}",
    millis(),
    accelX, accelY, accelZ,
    gyroX, gyroY, gyroZ,
    sampleCount
  );
  
  Serial.println(dataBuffer);
}

// ============================================================================
// COMMAND HANDLING
// ============================================================================
void handleSerialInput() {
  if (Serial.available() > 0) {
    String command = Serial.readStringUntil('\n');
    command.trim();
    command.toUpperCase();
    
    if (command == "START") {
      startStreaming();
    } 
    else if (command == "STOP") {
      stopStreaming();
    } 
    else if (command == "CALIBRATE") {
      calibrateSensors();
    }
    else if (command == "STATUS") {
      printStatus();
    }
    else if (command == "HELP") {
      printHelp();
    }
    else {
      Serial.println("Unknown command. Type HELP for options.");
    }
  }
}

void startStreaming() {
  if (!isStreaming) {
    isStreaming = true;
    sampleCount = 0;
    Serial.println("✓ Streaming started");
  } else {
    Serial.println("! Already streaming");
  }
}

void stopStreaming() {
  if (isStreaming) {
    isStreaming = false;
    Serial.println("✓ Streaming stopped");
    Serial.print("Total samples transmitted: ");
    Serial.println(sampleCount);
  } else {
    Serial.println("! Not currently streaming");
  }
}

void calibrateSensors() {
  Serial.println("Calibrating sensors (hold still)...");
  delay(2000);
  // TODO: Perform actual calibration
  isCalibrated = true;
  Serial.println("✓ Calibration complete");
}

void printStatus() {
  Serial.println("\n========== STATUS ==========");
  Serial.print("Streaming: ");
  Serial.println(isStreaming ? "ON" : "OFF");
  Serial.print("Calibrated: ");
  Serial.println(isCalibrated ? "YES" : "NO");
  Serial.print("Sample Rate: ");
  Serial.print(SAMPLE_RATE_HZ);
  Serial.println(" Hz");
  Serial.print("Samples Sent: ");
  Serial.println(sampleCount);
  Serial.print("Uptime (ms): ");
  Serial.println(millis());
  Serial.println("=============================\n");
}

void printHelp() {
  Serial.println("\n========== COMMANDS ==========");
  Serial.println("START     - Begin sensor data streaming");
  Serial.println("STOP      - Stop sensor data streaming");
  Serial.println("CALIBRATE - Calibrate IMU sensors");
  Serial.println("STATUS    - Print system status");
  Serial.println("HELP      - Show this message");
  Serial.println("=============================\n");
}

// ============================================================================
// FUTURE: ACTUAL SENSOR INITIALIZATION (MPU6050)
// ============================================================================
/*
void initMPU6050() {
  // Initialize MPU6050 over I2C
  // Wire.beginTransmission(0x68);
  // Wire.write(0x6B);
  // Wire.write(0);
  // Wire.endTransmission();
  // Serial.println("MPU6050 initialized");
}

void readMPU6050() {
  // Read 6 bytes of sensor data (AccelX, Y, Z, GyroX, Y, Z)
  // Wire.beginTransmission(0x68);
  // Wire.write(0x3B);
  // Wire.endTransmission(false);
  // Wire.requestFrom(0x68, 6);
  // while (Wire.available() < 6);
  // ...
}
*/
