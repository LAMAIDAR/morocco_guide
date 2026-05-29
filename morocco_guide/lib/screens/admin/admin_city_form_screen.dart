import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_theme.dart';
import '../../services/app_texts.dart';
import '../../models/city.dart';
import '../../services/data_service.dart';
import '../../services/api_service.dart';

class AdminCityFormScreen extends StatefulWidget {
  final City? city;
  const AdminCityFormScreen({super.key, this.city});

  @override
  State<AdminCityFormScreen> createState() => _AdminCityFormScreenState();
}

class _AdminCityFormScreenState extends State<AdminCityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _regionCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  bool _saving = false;
  bool _uploadingPhoto = false;

  bool get _isEdit => widget.city != null;

  @override
  void initState() {
    super.initState();
    final city = widget.city;
    if (city != null) {
      _idCtrl.text = city.id;
      _nameCtrl.text = city.name;
      _regionCtrl.text = city.region;
      _descCtrl.text = city.description;
      _imageCtrl.text = city.imageUrl;
      _latCtrl.text = city.lat.toString();
      _lngCtrl.text = city.lng.toString();
    }
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _regionCtrl.dispose();
    _descCtrl.dispose();
    _imageCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final id = _isEdit
          ? widget.city!.id
          : (_idCtrl.text.trim().isEmpty
              ? DataService.makeId(_nameCtrl.text.trim())
              : _idCtrl.text.trim());
      final lat = double.tryParse(_latCtrl.text.trim()) ?? 0;
      final lng = double.tryParse(_lngCtrl.text.trim()) ?? 0;

      final city = City(
        id: id,
        name: _nameCtrl.text.trim(),
        region: _regionCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        imageUrl: _imageCtrl.text.trim(),
        lat: lat,
        lng: lng,
      );
      await DataService.upsertCity(city, isNew: !_isEdit);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEdit ? AppTexts.t('cityUpdated') : AppTexts.t('cityAdded'))),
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

  Future<void> _pickAndUploadCityPhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      
      if (!mounted) return;
      setState(() => _uploadingPhoto = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppTexts.t('uploading'))),
      );
      
      final cityId = _isEdit
          ? widget.city!.id
          : (_idCtrl.text.trim().isEmpty
              ? DataService.makeId(_nameCtrl.text.trim())
              : _idCtrl.text.trim());
      
      final url = await ApiService.uploadCityPhoto(
        bytes,
        cityId,
        fileName: image.name.isEmpty ? 'city.jpg' : image.name,
      );
      if (!mounted) return;
      if (url != null && mounted) {
        _imageCtrl.text = url;
        setState(() {});
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(url != null ? AppTexts.t('photoUploaded') : 'Erreur upload'),
          backgroundColor: url == null ? Colors.red : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppTexts.t('uploadPhotoError')}: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ApiService.isReady) {
      return Scaffold(
        appBar: AppBar(title: Text(AppTexts.t('admin'))),
        body: Center(child: Text(AppTexts.t('apiNotConfigured'))),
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
            appBar: AppBar(title: Text(AppTexts.t('admin'))),
            body: Center(child: Text(AppTexts.t('accessReserved'))),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(_isEdit ? AppTexts.t('manageCities') : AppTexts.t('manageCities'))),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  if (!_isEdit)
                    TextFormField(
                      controller: _idCtrl,
                      decoration: InputDecoration(
                        labelText: AppTexts.t('idOptional'),
                        border: border,
                        enabledBorder: border,
                      ),
                    ),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: AppTexts.t('name'),
                      border: border,
                      enabledBorder: border,
                    ),
                    validator: (v) => v!.isEmpty ? AppTexts.t('nameRequired') : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _regionCtrl,
                    decoration: InputDecoration(
                      labelText: AppTexts.t('region'),
                      border: border,
                      enabledBorder: border,
                    ),
                    validator: (v) => v!.isEmpty ? AppTexts.t('regionRequired') : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imageCtrl,
                    decoration: InputDecoration(
                      labelText: AppTexts.t('imageUrl'),
                      border: border,
                      enabledBorder: border,
                      suffixIcon: IconButton(
                            icon: _uploadingPhoto
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.upload_file),
                            onPressed: _uploadingPhoto ? null : _pickAndUploadCityPhoto,
                            tooltip: AppTexts.t('uploadPhoto'),
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: AppTexts.t('placeDescription'),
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
                            labelText: AppTexts.t('latitude'),
                            border: border,
                            enabledBorder: border,
                          ),
                          validator: (v) => v!.isEmpty ? AppTexts.t('latRequired') : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _lngCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: AppTexts.t('longitude'),
                            border: border,
                            enabledBorder: border,
                          ),
                          validator: (v) => v!.isEmpty ? AppTexts.t('lngRequired') : null,
                        ),
                      ),
                    ],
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
                          : Text(AppTexts.t('save')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
