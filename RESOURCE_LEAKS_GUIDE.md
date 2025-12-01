# Resource Leaks & Proper Disposal Guide

## Overview

Resource leaks occur when you fail to properly release objects that consume system resources. This includes:
- **Streams** that aren't closed
- **Timers** that aren't cancelled
- **Controllers** (Animation, Text, Scroll) that aren't disposed
- **Database connections** that remain open
- **File handles** that aren't closed
- **Event listeners** that aren't unregistered

Unreleased resources accumulate in memory and can cause:
1. **Memory leaks** - Growing memory usage until OOM crash
2. **Battery drain** - Timers/listeners consuming CPU
3. **Performance degradation** - Accumulation of zombie objects
4. **App crashes** - When memory is exhausted

---

## ❌ Memory Leak Example (BAD)

### Stream Not Closed
```dart
class BadStreamExample extends StatefulWidget {
  @override
  State<BadStreamExample> createState() => _BadStreamExampleState();
}

class _BadStreamExampleState extends State<BadStreamExample> {
  late StreamController<String> _dataStream;

  @override
  void initState() {
    super.initState();
    // ❌ BAD: Stream created
    _dataStream = StreamController<String>();
    
    // ❌ BAD: Periodic updates not cancelled
    Timer.periodic(const Duration(seconds: 1), (timer) {
      _dataStream.add('Data: ${DateTime.now()}');
    });
  }

  @override
  void dispose() {
    // ❌ MISSING: _dataStream.close(); ← MEMORY LEAK!
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String>(
      stream: _dataStream.stream,
      builder: (context, snapshot) => Text(snapshot.data ?? ''),
    );
  }
}
```

**Problems:**
- Stream remains open after widget disposal
- Timer continues running in background
- Memory references held indefinitely
- Each navigation back increases leaked resources

---

## ✅ Proper Resource Disposal (GOOD)

### Complete Disposal Pattern

```dart
class GoodResourceExample extends StatefulWidget {
  @override
  State<GoodResourceExample> createState() => _GoodResourceExampleState();
}

class _GoodResourceExampleState extends State<GoodResourceExample> {
  late StreamController<String> _dataStream;
  Timer? _periodicTimer;
  late ScrollController _scrollController;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    
    // ✅ GOOD: Initialize stream
    _dataStream = StreamController<String>();
    
    // ✅ GOOD: Store timer reference for cancellation
    _periodicTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_dataStream.isClosed) {
        _dataStream.add('Data: ${DateTime.now()}');
      }
    });
    
    // ✅ GOOD: Initialize scroll controller with listener
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    
    // ✅ GOOD: Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
  }

  void _onScroll() {
    // Handle scroll
  }

  @override
  void dispose() {
    // ✅ GOOD: Close stream (releases all listeners)
    _dataStream.close();
    
    // ✅ GOOD: Cancel all timers
    _periodicTimer?.cancel();
    
    // ✅ GOOD: Remove listeners and dispose
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    
    // ✅ GOOD: Dispose animation controller
    _animationController.dispose();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String>(
      stream: _dataStream.stream,
      builder: (context, snapshot) => Text(snapshot.data ?? ''),
    );
  }
}
```

---

## Resource Disposal Checklist

### Controllers

```dart
// ✅ Always dispose these:

// AnimationController
_animationController.dispose();

// TextEditingController
_textController.dispose();

// ScrollController
_scrollController.dispose();

// PageController
_pageController.dispose();

// TabController
_tabController.dispose();

// FocusNode
_focusNode.dispose();
```

### Streams & Async

```dart
// ✅ Close StreamControllers
_streamController.close();

// ✅ Cancel Timers
_timer?.cancel();

// ✅ Cancel periodic timers
_periodicTimer?.cancel();

// ✅ Remove stream listeners
subscription?.cancel();
```

### Listeners & Callbacks

```dart
// ✅ Remove listeners before dispose
_scrollController.removeListener(_onScroll);
_animationController.removeListener(_onAnimationUpdate);
_textController.removeListener(_onTextChanged);
```

### External Resources

```dart
// ✅ Close database connections
await _database.close();

// ✅ Close file handles
await _file.close();

// ✅ Release camera/permissions
await _camera.dispose();

// ✅ Stop location tracking
_locationService.stopListening();
```

---

## Disposal Pattern by Widget Type

### StatefulWidget
```dart
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();  // ✅ Always first
    super.dispose();        // ✅ Call parent last
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
```

### ChangeNotifier (Provider)
```dart
class MyNotifier extends ChangeNotifier {
  late StreamSubscription _subscription;

  MyNotifier() {
    _subscription = someStream.listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();  // ✅ Cancel stream
    super.dispose();
  }
}
```

### Service with Singleton Pattern
```dart
class LocationService {
  static final LocationService _instance = LocationService._internal();
  
  StreamSubscription? _locationSubscription;

  LocationService._internal();

  factory LocationService() => _instance;

  void startTracking() {
    _locationSubscription = Geolocator.getPositionStream().listen((_) {
      // Handle position
    });
  }

  void stopTracking() {
    _locationSubscription?.cancel();  // ✅ Cancel subscription
  }

  void dispose() {
    stopTracking();
  }
}
```

---

## Common Leak Scenarios

### 1. Stream Never Closed
```dart
// ❌ BAD
_dataStream = StreamController<String>();
// ... never close it

// ✅ GOOD
@override
void dispose() {
  _dataStream.close();
  super.dispose();
}
```

### 2. Timer Running Forever
```dart
// ❌ BAD
Timer.periodic(Duration(seconds: 1), (timer) {
  // Keeps running even after widget is disposed!
});

// ✅ GOOD
_timer = Timer.periodic(Duration(seconds: 1), (timer) {
  if (mounted) {
    setState(() {});
  }
});

@override
void dispose() {
  _timer?.cancel();
  super.dispose();
}
```

### 3. Animation Controller Not Disposed
```dart
// ❌ BAD
_animationController = AnimationController(vsync: this);
_animationController.repeat();
// ... never dispose

// ✅ GOOD
@override
void dispose() {
  _animationController.dispose();
  super.dispose();
}
```

### 4. Event Listener Accumulation
```dart
// ❌ BAD
_scrollController.addListener(_onScroll);
// ... navigate away without removing listener

// ✅ GOOD
@override
void dispose() {
  _scrollController.removeListener(_onScroll);
  _scrollController.dispose();
  super.dispose();
}
```

### 5. Stream Subscriptions Not Cancelled
```dart
// ❌ BAD
myStream.listen((event) {
  setState(() {});
});
// ... subscription never cancelled

// ✅ GOOD
late StreamSubscription _subscription;

@override
void initState() {
  super.initState();
  _subscription = myStream.listen((event) {
    if (mounted) {
      setState(() {});
    }
  });
}

@override
void dispose() {
  _subscription.cancel();
  super.dispose();
}
```

---

## Memory Impact Comparison

### Without Proper Disposal (Navigating 5 times)
```
Navigation Count | Memory Growth
    1st visit    | ~5 MB (streams + timers)
    2nd visit    | ~10 MB (accumulates)
    3rd visit    | ~15 MB
    4th visit    | ~20 MB
    5th visit    | ~25 MB
    ...
    100th visit  | ~500 MB ← OOM CRASH
```

### With Proper Disposal
```
Navigation Count | Memory Usage
    1st visit    | ~5 MB
    2nd visit    | ~5 MB (cleaned up)
    3rd visit    | ~5 MB
    4th visit    | ~5 MB
    5th visit    | ~5 MB
    ...
    100th visit  | ~5 MB ✅ STABLE
```

---

## Best Practices

### 1. Use `mounted` Check in Callbacks
```dart
_timer = Timer.periodic(Duration(seconds: 1), (timer) {
  if (mounted) {  // ✅ Check before setState
    setState(() {});
  }
});
```

### 2. Verify Stream is Open Before Adding
```dart
_periodicTimer = Timer.periodic(Duration(seconds: 1), (timer) {
  if (!_dataStream.isClosed) {  // ✅ Check before add
    _dataStream.add(data);
  }
});
```

### 3. Always Call Super Dispose Last
```dart
@override
void dispose() {
  _controller.dispose();  // ✅ Clean up resources first
  _timer?.cancel();       // ✅ Then cancel async operations
  super.dispose();        // ✅ Always call parent last
}
```

### 4. Document Resource Ownership
```dart
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  // Resources owned by this widget:
  // - _animationController (created in initState)
  // - _dataStream (created in initState)
  // - _timer (created in initState)
  
  late AnimationController _animationController;
  late StreamController<String> _dataStream;
  Timer? _timer;

  @override
  void dispose() {
    // Dispose all owned resources:
    _animationController.dispose();
    _dataStream.close();
    _timer?.cancel();
    super.dispose();
  }
}
```

### 5. Use try-finally for Complex Operations
```dart
late StreamSubscription _subscription;

@override
void initState() {
  super.initState();
  try {
    _subscription = expensiveStream.listen(
      (event) {
        if (mounted) {
          setState(() {});
        }
      },
      onError: (error) {
        print('Error: $error');
      },
    );
  } catch (e) {
    print('Failed to subscribe: $e');
  }
}

@override
void dispose() {
  try {
    _subscription.cancel();
  } catch (e) {
    print('Error cancelling subscription: $e');
  }
  super.dispose();
}
```

---

## Testing for Leaks

### 1. DevTools Memory Profiler
```
1. Run app in profile mode: flutter run --profile
2. Open DevTools: flutter devtools
3. Navigate to Memory tab
4. Use Dart DevTools to take heap snapshots
5. Navigate between screens multiple times
6. Take another snapshot and compare
```

### 2. Manual Memory Tracking
```dart
import 'dart:developer' as developer;

void _trackMemory() {
  var info = developer.Service.getInfo();
  print('Memory: ${info.serverUri}');
}
```

### 3. Check for Active Listeners
```dart
// Print if resources are still active
@override
void dispose() {
  if (!_dataStream.isClosed) {
    print('⚠️ WARNING: Stream not closed!');
  }
  if (_timer != null && _timer?.isActive ?? false) {
    print('⚠️ WARNING: Timer still active!');
  }
  // ... dispose resources
}
```

---

## Integration with Memory Optimization Screens

### Non-Optimized Screen (memory_leak_screen.dart)
Shows resource leak examples:
- StreamController created but never closed
- Timers not properly cancelled
- Continuous data emissions with no cleanup
- Memory leak indicator showing continuous stream updates

### Optimized Screen (optimized_memory_screen.dart)
Shows proper disposal patterns:
- StreamController properly closed in dispose()
- All timers cancelled on widget disposal
- Stream verified as closed before operations
- Clean resource management with zero leaks

---

## Summary

| Aspect | Bad ❌ | Good ✅ |
|--------|-------|--------|
| **Streams** | Created, never closed | Close in dispose() |
| **Timers** | Created, never cancelled | Store ref, cancel in dispose() |
| **Controllers** | No disposal | Disposed in dispose() |
| **Listeners** | Not removed | removeListener() then dispose() |
| **Memory** | Grows with each visit | Stable memory usage |
| **Performance** | Degrades over time | Consistent performance |
| **Battery** | Drained by leaks | Normal consumption |
| **App stability** | OOM crashes | Never crashes |

**Golden Rule:** *Every resource you create must be explicitly released when no longer needed.*
