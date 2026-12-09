import 'package:flutter/material.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';

class GreenTrackFormPage extends StatefulWidget {
  const GreenTrackFormPage({super.key, required this.api});

  final ApiClient api;

  @override
  State<GreenTrackFormPage> createState() => _GreenTrackFormPageState();
}

class _GreenTrackFormPageState extends State<GreenTrackFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nicknameController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _submitting = false;

  static const Color darkGreen = Color(0xFF244C36);
  static const Color sage = Color(0xFF527A52);
  static const Color mint = Color(0xFFE9FFED);

  @override
  void dispose() {
    _nicknameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitGreentrack() async {
    if (!_formKey.currentState!.validate() || _submitting) return;

    setState(() => _submitting = true);
    try {
      await widget.api.createGreentrack(
            nickname: _nicknameController.text.trim(),
            description: _descriptionController.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil bergabung ke GreenTrack!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mint,
      appBar: AppBar(
        title: const Center(
          child: Text(
            "Daftarkan Dirimu ke Greentrack!",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: mint,
            ),
          ),
        ),
        backgroundColor: darkGreen,
        foregroundColor: Colors.black,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _nicknameController,
                  decoration: InputDecoration(
                    hintText: "Masukkan Nickname untuk Greentrack mu",
                    labelText: "Nickname Greentrack",
                    hintStyle: TextStyle(color: darkGreen),
                    labelStyle: TextStyle(color: darkGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3.0),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Mohon isi nickname untuk Greentrack!";
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    hintText:
                        "Ceritakan ketertarikan mu untuk mendaftarkan diri ke Greentrack",
                    labelText: "Deskripsi Greentrack",
                    hintStyle: TextStyle(color: darkGreen),
                    labelStyle: TextStyle(color: darkGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3.0),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Mohon isi deskripsi untuk Greentrack!";
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _submitting ? null : _submitGreentrack,
                style: FilledButton.styleFrom(
                  backgroundColor: sage,
                  foregroundColor: mint,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(_submitting ? 'Menyimpan...' : 'Gabung Greentrack'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
