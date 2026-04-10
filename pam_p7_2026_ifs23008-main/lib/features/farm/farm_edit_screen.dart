// lib/features/farm/farm_edit_screen.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../data/models/farm_model.dart';
import '../../providers/farm_provider.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class FarmEditScreen extends StatefulWidget {
  const FarmEditScreen({super.key, required this.farmId});

  final String farmId;

  @override
  State<FarmEditScreen> createState() => _FarmEditScreenState();
}

class _FarmEditScreenState extends State<FarmEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _pakanController = TextEditingController();

  File? _newImageFile;
  Uint8List? _newImageBytes;
  String _newImageFilename = 'image.jpg';
  bool _isLoading = false;
  bool _isInitialized = false;

  bool get _hasNewImage => _newImageBytes != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isInitialized) {
        context.read<FarmProvider>().loadFarmById(widget.farmId);
      }
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _jumlahController.dispose();
    _pakanController.dispose();
    super.dispose();
  }

  void _populateForm(FarmModel farm) {
    if (_isInitialized) return;
    _namaController.text = farm.nama;
    _deskripsiController.text = farm.deskripsi;
    _jumlahController.text = farm.jumlah.toString();
    _pakanController.text = farm.pakan;
    _isInitialized = true;
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      _newImageBytes = bytes;
      _newImageFilename = picked.name;
      _newImageFile = kIsWeb ? null : File(picked.path);
    });
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil Foto'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(FarmModel original) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await context.read<FarmProvider>().editFarm(
      id: original.id!,
      nama: _namaController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      jumlah: int.tryParse(_jumlahController.text.trim()) ?? original.jumlah,
      pakan: _pakanController.text.trim(),
      imageFile: _newImageFile,
      imageBytes: _newImageBytes,
      imageFilename: _newImageFilename,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hewan ternak berhasil diperbarui.')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<FarmProvider>().errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<FarmProvider>(
      builder: (context, provider, _) {
        final farm = provider.selectedFarm;

        if (farm != null) _populateForm(farm);

        return Scaffold(
          appBar: const TopAppBarWidget(
            title: 'Edit Hewan Ternak',
            showBackButton: true,
          ),
          body: farm == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Preview Gambar
                  GestureDetector(
                    onTap: _showImageSourceSheet,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _hasNewImage
                                ? Image.memory(
                              _newImageBytes!,
                              fit: BoxFit.cover,
                            )
                                : Image.network(
                              farm.gambar,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.pets,
                                size: 48,
                                color: colorScheme.primary,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                color: Colors.black45,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 6),
                                child: const Text(
                                  'Ketuk untuk ganti gambar (opsional)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildField(
                    controller: _namaController,
                    label: 'Nama Hewan',
                    icon: Icons.pets_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _deskripsiController,
                    label: 'Deskripsi',
                    icon: Icons.description_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _jumlahController,
                    label: 'Jumlah Populasi',
                    icon: Icons.groups_outlined,
                    keyboardType: TextInputType.number,
                    extraValidator: (value) {
                      if (int.tryParse(value ?? '') == null) {
                        return 'Jumlah harus berupa angka.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _pakanController,
                    label: 'Pakan',
                    icon: Icons.grass_outlined,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isLoading ? null : () => _submit(farm),
                    icon: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2),
                    )
                        : const Icon(Icons.save_outlined),
                    label:
                    Text(_isLoading ? 'Menyimpan...' : 'Simpan'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? extraValidator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label tidak boleh kosong.';
        }
        return extraValidator?.call(value);
      },
    );
  }
}
