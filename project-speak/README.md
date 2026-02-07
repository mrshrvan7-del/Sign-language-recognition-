# Project Speak - Roadmap & Setup

This document outlines the 7-week plan to build a gesture-recognition ecosystem.

## **1. PYTHON** 
**Purpose:** Machine Learning (train gesture recognition model)

**Install:**
- Download: https://www.python.org/downloads/
- ✅ CHECK "Add Python to PATH"

**Libraries:** `pip install tensorflow numpy pandas matplotlib`

---

## **2. C++ (Arduino)**
**Purpose:** Read sensors, send data via Bluetooth

**Install:**
- Arduino IDE: https://www.arduino.cc/en/software
- No separate install needed.

---

## **3. DART (Flutter)**
**Purpose:** Mobile app interface

**Install:**
- Flutter: https://docs.flutter.dev/get-started/install
- `flutter doctor`

---

## **LEARNING ORDER:**
- **Week 1-2:** Python only
- **Week 3-4:** C++ only
- **Week 5-6:** Dart only
- **Week 7+:**  Combine all three

---

## **MINIMUM VIABLE SKILLS:**

### Python:
```python
import tensorflow as tf
x = 5
def my_function():
    pass
data = [1, 2, 3]
for i in range(10):
    print(i)
```

### C++ Arduino:
```cpp
void setup() {
  Serial.begin(115200);
}

void loop() {
  float x = readSensor();
  Serial.println(x);
}
```

### Dart Flutter:
```dart
class MyApp extends StatelessWidget {
  Widget build(BuildContext context) {
    return Text('Hello');
  }
}
```
