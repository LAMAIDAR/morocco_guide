import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../models/place.dart';
import '../../services/data_service.dart';

class ARScreen extends StatefulWidget {
  const ARScreen({super.key});
  @override
  State<ARScreen> createState() => _ARScreenState();
}

class _ARScreenState extends State<ARScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _showInfo = true;
  Place? _detectedPlace;
  String? _distanceText;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    _controller = CameraController(cameras.first, ResolutionPreset.high);
    await _controller!.initialize();
    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  Future<void> _scanNow(List<Place> places) async {
    if (places.isEmpty) return;
    setState(() => _busy = true);
    await Future.delayed(const Duration(milliseconds: 800));

    final monuments = places.where((p) => p.type == PlaceType.monument).toList();
    final candidates = monuments.isNotEmpty ? monuments : places;
    final target = candidates[DateTime.now().microsecondsSinceEpoch % candidates.length];
    final fakeDistances = ['90 m', '120 m', '220 m', '450 m', '1.1 km'];
    final idx = DateTime.now().millisecond % fakeDistances.length;

    if (!mounted) return;
    setState(() {
      _detectedPlace = target;
      _distanceText = fakeDistances[idx];
      _busy = false;
    });
  }

  Future<void> _captureSouvenir() async {
    if (!_isInitialized || _controller == null || _detectedPlace == null) return;
    final shot = await _controller!.takePicture();
    final bytes = await shot.readAsBytes();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _SouvenirOverlay(
                place: _detectedPlace!,
                distanceText: _distanceText ?? '-',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('AR Scanner'),
        backgroundColor: Colors.black54,
        actions: [
          IconButton(
            icon: Icon(_showInfo ? Icons.visibility : Icons.visibility_off, color: Colors.white),
            onPressed: () => setState(() => _showInfo = !_showInfo),
          ),
        ],
      ),
      body: StreamBuilder<List<Place>>(
        stream: DataService.streamPlaces(),
        builder: (context, snap) {
          final places = snap.data ?? <Place>[];
          return Stack(children: [
            if (_isInitialized)
              SizedBox.expand(child: CameraPreview(_controller!))
            else
              Container(
                color: Colors.black,
                child: const Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            Center(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.primaryColor, width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            if (_showInfo && _detectedPlace != null)
              Positioned(
                top: 70,
                left: 16,
                right: 16,
                child: GestureDetector(
                  onTap: () => context.push('/place/${_detectedPlace!.id}'),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primaryColor, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _detectedPlace!.name,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _detectedPlace!.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.location_on, size: 14, color: Colors.white70),
                          Text(' ${_distanceText ?? '-'}', style: const TextStyle(color: Colors.white70)),
                          const SizedBox(width: 12),
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          Text(' ${_detectedPlace!.rating.toStringAsFixed(1)}', style: const TextStyle(color: Colors.white70)),
                          const Spacer(),
                          const Text('Voir détails', style: TextStyle(color: Colors.white)),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 28,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Text(
                    _detectedPlace == null
                        ? 'Pointez vers un monument puis lancez le scan'
                        : 'Monument reconnu. Touchez la carte pour voir le détail.',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _busy || !_isInitialized ? null : () => _scanNow(places),
                          icon: _busy
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.center_focus_strong),
                          label: Text(_busy ? 'Analyse...' : 'Scanner maintenant'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _detectedPlace == null ? null : _captureSouvenir,
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Photo souvenir'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class _SouvenirOverlay extends StatelessWidget {
  const _SouvenirOverlay({
    required this.place,
    required this.distanceText,
  });

  final Place place;
  final String distanceText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(place.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on, size: 14, color: Colors.white70),
              Text(' $distanceText', style: const TextStyle(color: Colors.white70)),
              const SizedBox(width: 10),
              const Icon(Icons.star, size: 14, color: Colors.amber),
              Text(' ${place.rating.toStringAsFixed(1)}', style: const TextStyle(color: Colors.white70)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Photo souvenir capturée avec les infos du lieu.', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}