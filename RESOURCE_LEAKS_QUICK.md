# Resource Leaks Quick Reference

## 🔴 Resource Leak Checklist

Copy this into your StatefulWidget:

```dart
class _MyWidgetState extends State<MyWidget> with TickerProviderStateMixin {
  // Controllers - MUST DISPOSE
  late AnimationController _animController;
  late ScrollController _scrollController;
  late TextEditingController _textController;
  late TabController _tabController;
  
  // Streams - MUST CLOSE
  late StreamController<String> _dataStream;
  StreamSubscription? _subscription;
  
  // Timers - MUST CANCEL
  Timer? _timer;
  Timer? _periodicTimer;
  
  @override
  void initState() {
    super.initState();
    // Initialize all resources here
  }

  @override
  void dispose() {
    // ✅ Close streams FIRST
    _dataStream.close();
    _subscription?.cancel();
    
    // ✅ Dispose controllers
    _animController.dispose();
    _scrollController.dispose();
    _textController.dispose();
    _tabController.dispose();
    
    // ✅ Cancel timers
    _timer?.cancel();
    _periodicTimer?.cancel();
    
    // ✅ Call parent LAST
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
```

---

## ⚡ Quick Disposal Commands

```dart
// Streams
_controller.close();           // ✅ Close stream controller
_subscription?.cancel();        // ✅ Cancel subscription

// Controllers
_animController.dispose();      // ✅ Animation controller
_scrollController.dispose();    // ✅ Scroll controller
_textController.dispose();      // ✅ Text editing controller
_tabController.dispose();       // ✅ Tab controller
_pageController.dispose();      // ✅ Page controller
_focusNode.dispose();          // ✅ Focus node

// Timers
_timer?.cancel();              // ✅ One-time timer
_periodicTimer?.cancel();      // ✅ Periodic timer

// Listeners
_controller.removeListener(_callback);    // ✅ Remove listener first
_controller.dispose();                    // ✅ Then dispose

// External
_camera.dispose();             // ✅ Camera
_database.close();             // ✅ Database
_file.close();                // ✅ File handle
```

---

## 🚨 Resource Leak Indicators

**Memory Usage Signs:**
- App memory grows each time you navigate to screen
- Memory doesn't decrease when navigating away
- App becomes slower over time
- Battery drains rapidly
- Eventually crashes with OOM

**Code Smell Signs:**
- StreamController created but never closed
- Timer.periodic() without cancel()
- AnimationController created but never disposed()
- No dispose() method in StatefulWidget
- Listeners added but never removed

---

## 🧪 Test for Leaks

1. **DevTools Memory Tab:**
   ```
   flutter run --profile
   flutter devtools
   → Memory tab → Take snapshots before/after navigation
   ```

2. **Manual Check:**
   ```dart
   @override
   void dispose() {
     assert(!_dataStream.isClosed, 'Stream not closed!');
     assert(_timer == null, 'Timer still active!');
     super.dispose();
   }
   ```

3. **Print Warnings:**
   ```dart
   @override
   void dispose() {
     if (!_dataStream.isClosed) {
       debugPrint('⚠️ Stream leak in MyWidget!');
     }
     _dataStream.close();
     super.dispose();
   }
   ```

---

## 📊 Memory Impact

```
Screen visits | Without Disposal | With Disposal
     1             5 MB              5 MB
     5            25 MB              5 MB ← Stable
    10            50 MB              5 MB
    50           250 MB              5 MB
   100           500 MB ← CRASH      5 MB ← SAFE
```

---

## ✅ Verification Checklist

Before pushing code:

- [ ] All StreamControllers have `_controller.close()` in dispose()
- [ ] All Timers have `_timer?.cancel()` in dispose()
- [ ] All Controllers have `.dispose()` in dispose()
- [ ] All Listeners have `.removeListener()` before dispose()
- [ ] `super.dispose()` called LAST
- [ ] No compile errors
- [ ] Tested navigation 5+ times without memory growth
- [ ] DevTools shows stable memory usage

---

## 📌 Most Common Leaks

```dart
// ❌ LEAK #1: Stream never closed
_stream = StreamController();
// → Missing _stream.close() in dispose

// ❌ LEAK #2: Periodic timer never cancelled
Timer.periodic(Duration(seconds: 1), (_) { });
// → Store reference: _timer = Timer.periodic(...)
// → Cancel in dispose: _timer?.cancel()

// ❌ LEAK #3: Animation controller not disposed
_controller = AnimationController(vsync: this);
// → Missing _controller.dispose() in dispose

// ❌ LEAK #4: Listener not removed
_scroll.addListener(_onScroll);
// → Missing _scroll.removeListener(_onScroll)

// ❌ LEAK #5: Subscription not cancelled
_sub = stream.listen((_) {});
// → Missing _sub?.cancel() in dispose
```

---

## 🎯 Apply to Memory Optimization

**Non-Optimized (memory_leak_screen.dart):**
- ❌ StreamController created but never closed
- ❌ Periodic timer created but never cancelled
- ❌ Timer triggers setState every 500ms (constant rebuilds)
- ❌ Resources leak → memory grows → OOM crash

**Optimized (optimized_memory_screen.dart):**
- ✅ StreamController properly closed in dispose()
- ✅ Timers cancelled on widget disposal
- ✅ Streams verified as closed before operations
- ✅ All resources disposed → memory stable
