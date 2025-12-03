import 'dart:async';
import 'package:flutter/material.dart';

class EagerVsLazyDemo extends StatefulWidget {
  const EagerVsLazyDemo({super.key});

  @override
  State<EagerVsLazyDemo> createState() => _EagerVsLazyDemoState();
}

class _EagerVsLazyDemoState extends State<EagerVsLazyDemo> {
  // Toggle between modes
  bool _isEager = false;
  // Unique Key to force complete rebuild when toggling
  Key _listKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Eager vs Lazy Loading Metrics"),
        actions: [
          Switch(
            value: _isEager,
            onChanged: (val) {
              setState(() {
                _isEager = val;
                _listKey = UniqueKey(); // Force fresh start
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(child: Text(_isEager ? "EAGER" : "LAZY")),
          )
        ],
      ),
      body: Column(
        children: [
          const InfoHeader(),
          Expanded(
            child:
                _isEager ? EagerList(key: _listKey) : LazyList(key: _listKey),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// 1. EAGER IMPLEMENTATION (The "Bad" Way for Lists)
// Uses SingleChildScrollView + Column.
// This forces ALL children to build and request network data immediately.
// ---------------------------------------------------------
class EagerList extends StatefulWidget {
  const EagerList({super.key});

  @override
  State<EagerList> createState() => _EagerListState();
}

class _EagerListState extends State<EagerList> {
  final int _itemCount = 50;
  final Stopwatch _stopwatch = Stopwatch();
  int _imagesLoadedCount = 0;
  String _status = "Loading...";

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
  }

  void _onImageLoaded() {
    _imagesLoadedCount++;
    // Check if ALL images are done
    if (_imagesLoadedCount == _itemCount) {
      _stopwatch.stop();
      if (mounted) {
        setState(() {
          _status =
              "All $_itemCount images loaded in: ${_stopwatch.elapsedMilliseconds}ms";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.red[100],
          padding: const EdgeInsets.all(8),
          width: double.infinity,
          child: Text("METRIC: $_status",
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          // SingleChildScrollView builds its entire child (Column) immediately
          child: SingleChildScrollView(
            child: Column(
              children: List.generate(_itemCount, (index) {
                return TrackedImage(
                  index: index,
                  onLoaded: _onImageLoaded,
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// 2. LAZY IMPLEMENTATION (The Standard Way)
// Uses ListView.builder.
// Only builds children currently inside the viewport.
// ---------------------------------------------------------
class LazyList extends StatefulWidget {
  const LazyList({super.key});

  @override
  State<LazyList> createState() => _LazyListState();
}

class _LazyListState extends State<LazyList> {
  final int _itemCount = 50;
  final Stopwatch _stopwatch = Stopwatch();
  int _imagesLoadedCount = 0;
  String _status = "Monitoring...";

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
  }

  void _onImageLoaded() {
    // In Lazy loading, we will NEVER reach 50 unless the user scrolls to bottom.
    // We update the timer based on the last loaded image.
    _imagesLoadedCount++;
    if (mounted) {
      setState(() {
        _status =
            "Loaded $_imagesLoadedCount visible images (Timer running: ${_stopwatch.elapsedMilliseconds}ms)";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.green[100],
          padding: const EdgeInsets.all(8),
          width: double.infinity,
          child: Text("METRIC: $_status",
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _itemCount,
            itemBuilder: (context, index) {
              return TrackedImage(
                index: index,
                onLoaded: _onImageLoaded,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// HELPER: Widget to track when an image finishes loading
// ---------------------------------------------------------
class TrackedImage extends StatefulWidget {
  final int index;
  final VoidCallback onLoaded;

  const TrackedImage({required this.index, required this.onLoaded, super.key});

  @override
  State<TrackedImage> createState() => _TrackedImageState();
}

class _TrackedImageState extends State<TrackedImage> {
  @override
  void initState() {
    super.initState();
    // Unique URL to prevent caching for this demo
    final imageUrl = "https://picsum.photos/id/${widget.index + 10}/400/200";

    // We use a listener to detect exactly when the image stream completes
    final ImageStream stream =
        NetworkImage(imageUrl).resolve(ImageConfiguration.empty);
    stream.addListener(ImageStreamListener((_, __) {
      if (mounted) widget.onLoaded();
    }));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Text("Image ${widget.index}"),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: Image.network(
              "https://picsum.photos/id/${widget.index + 10}/400/200",
              fit: BoxFit.cover,
              loadingBuilder: (ctx, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ],
      ),
    );
  }
}

class InfoHeader extends StatelessWidget {
  const InfoHeader({super.key});
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(8.0),
      child:
          Text("Switch modes in AppBar. Note network speed affects results."),
    );
  }
}
