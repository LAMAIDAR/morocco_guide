import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_theme.dart';
import '../../models/city.dart';
import '../../models/place.dart';
import '../../services/data_service.dart';
import '../../services/api_service.dart';

class AdminPlaceFormScreen extends StatefulWidget {
  final Place? place;
  const AdminPlaceFormScreen({super.key, this.place});

  @override
  State<AdminPlaceFormScreen> createState() => _AdminPlaceFormScreenState();
}

class _AdminPlaceFormScreenState extends State<AdminPlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _ratingCtrl = TextEditingController();

  String? _cityId;
  List<City> _availableCities = [];
  PlaceType _type = PlaceType.monument;
  bool _saving = false;
  bool _uploadingPhoto = false;

  bool get _isEdit => widget.place != null;

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    if (place != null) {
      _idCtrl.text = place.id;
      _nameCtrl.text = place.name;
      _descCtrl.text = place.description;
      _imageCtrl.text = place.imageUrl;
      _latCtrl.text = place.lat.toString();
      _lngCtrl.text = place.lng.toString();
      _ratingCtrl.text = place.rating.toString();
      _cityId = place.cityId;
      _type = place.type;
    }
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _imageCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _ratingCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      // Ensure selected city is valid and loaded from the backend
      if (_cityId == null || !_availableCities.any((c) => c.id == _cityId)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ville non valide — attendez le chargement')), 
          );
        }
        return;
      }
      final id = _isEdit
          ? widget.place!.id
          : (_idCtrl.text.trim().isEmpty
              ? DataService.makeId(_nameCtrl.text.trim())
              : _idCtrl.text.trim());
      final lat = double.tryParse(_latCtrl.text.trim()) ?? 0;
      final lng = double.tryParse(_lngCtrl.text.trim()) ?? 0;
      final rating = double.tryParse(_ratingCtrl.text.trim()) ?? 4.0;

      final place = Place(
        id: id,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        imageUrl: _imageCtrl.text.trim(),
        cityId: _cityId ?? '',
        lat: lat,
        lng: lng,
        type: _type,
        rating: rating,
      );
      await DataService.upsertPlace(place, isNew: !_isEdit);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Lieu modifie' : 'Lieu ajoute')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAndUploadPlacePhoto() async {
    if (!ApiService.isReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API non configuree')),
      );
      return;
    }

    // Determine or generate place id
    var id = _isEdit
        ? widget.place!.id
        : (_idCtrl.text.trim().isEmpty
            ? ( _nameCtrl.text.trim().isEmpty ? null : DataService.makeId(_nameCtrl.text.trim()))
            : _idCtrl.text.trim());

    if (id == null || id.isEmpty) {
      id = 'draft_${DateTime.now().millisecondsSinceEpoch}';
      _idCtrl.text = id;
    }

    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final bytes = await image.readAsBytes();

    setState(() => _uploadingPhoto = true);
    try {
      final url = await ApiService.uploadPlacePhoto(
        bytes,
        id,
        fileName: image.name.isEmpty ? 'place.jpg' : image.name,
      );
      if (url != null && mounted) {
        setState(() => _imageCtrl.text = url);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(url != null ? 'Photo téléchargée avec succès' : 'Erreur lors du téléchargement'),
            backgroundColor: url == null ? Colors.red : null,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ApiService.isReady) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin')),
          body: const Center(child: Text('API non configuree')),
      );
    }
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );

    return FutureBuilder<bool>(
      future: ApiService.isAdmin(),
      builder: (ctx, adminSnap) {
        if (adminSnap.data != true) {
          return Scaffold(
            appBar: AppBar(title: const Text('Admin')),
            body: const Center(child: Text('Acces reserve a l admin')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(_isEdit ? 'Modifier le lieu' : 'Ajouter un lieu')),
          body: StreamBuilder<List<City>>(
            stream: DataService.streamCities(),
            builder: (ctx, snap) {
              final cities = snap.data ?? <City>[];
              // keep a local copy of available cities for validation on save
              _availableCities = cities;
              final selectedCityId = cities.any((city) => city.id == _cityId)
                  ? _cityId
                  : null;
              if (_cityId == null && cities.isNotEmpty) {
                _cityId = cities.first.id;
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (!_isEdit)
                        TextFormField(
                          controller: _idCtrl,
                          decoration: InputDecoration(
                            labelText: 'ID (optionnel)',
                            border: border,
                            enabledBorder: border,
                          ),
                        ),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Nom',
                          border: border,
                          enabledBorder: border,
                        ),
                        validator: (v) => v!.isEmpty ? 'Nom requis' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCityId,
                        items: cities
                            .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _cityId = v),
                        decoration: InputDecoration(
                          labelText: 'Ville',
                          border: border,
                          enabledBorder: border,
                        ),
                        validator: (v) => v == null || v.isEmpty ? 'Ville requise' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<PlaceType>(
                        initialValue: _type,
                        items: PlaceType.values
                            .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _type = v ?? PlaceType.monument),
                        decoration: InputDecoration(
                          labelText: 'Type',
                          border: border,
                          enabledBorder: border,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _imageCtrl,
                        decoration: InputDecoration(
                          labelText: 'Image URL',
                          border: border,
                          enabledBorder: border,
                          suffixIcon: _uploadingPhoto
                              ? Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : IconButton(
                                  tooltip: 'Télécharger une photo',
                                  icon: const Icon(Icons.upload_file),
                                  onPressed: _pickAndUploadPlacePhoto,
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          border: border,
                          enabledBorder: border,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _latCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Latitude',
                                border: border,
                                enabledBorder: border,
                              ),
                              validator: (v) => v!.isEmpty ? 'Lat requise' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _lngCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Longitude',
                                border: border,
                                enabledBorder: border,
                              ),
                              validator: (v) => v!.isEmpty ? 'Lng requise' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _ratingCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Note (1-5)',
                          border: border,
                          enabledBorder: border,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          child: _saving
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Enregistrer'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
