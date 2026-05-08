import 'package:flutter/material.dart';
import '../../services/book_service.dart';
import '../../models/book.dart';

class AdminBookForm extends StatefulWidget {
  final Book? book;
  const AdminBookForm({super.key, this.book});

  @override
  State<AdminBookForm> createState() => _AdminBookFormState();
}

class _AdminBookFormState extends State<AdminBookForm> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};

  final List<String> _categories = [
    'fiksi',
    'nonfiksi',
    'sains',
    'teknologi',
    'sejarah',
    'biografi',
    'agama',
    'anak',
    'komik',
    'lainnya',
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _formData.addAll({
        'title': widget.book!.title,
        'author': widget.book!.author,
        'isbn': widget.book!.isbn,
        'publisher': widget.book!.publisher,
        'publishYear': widget.book!.publishYear,
        'category': widget.book!.category,
        'description': widget.book!.description,
        'pages': widget.book!.pages,
        'totalCopies': widget.book!.totalCopies,
        'location': widget.book!.location,
        'coverImage': widget.book!.coverImage,
      });
    } else {
      _formData['category'] = _categories.first;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      if (widget.book == null) {
        await BookService.createBook(_formData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Buku berhasil ditambahkan')),
        );
      } else {
        await BookService.updateBook(widget.book!.id, _formData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Buku berhasil diperbarui')),
        );
      }
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Tambah Buku Baru' : 'Edit Buku'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _formData['title'],
                decoration: const InputDecoration(labelText: 'Judul Buku'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (v) => _formData['title'] = v,
              ),
              TextFormField(
                initialValue: _formData['author'],
                decoration: const InputDecoration(labelText: 'Penulis'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (v) => _formData['author'] = v,
              ),
              TextFormField(
                initialValue: _formData['isbn'],
                decoration: const InputDecoration(labelText: 'ISBN'),
                onSaved: (v) => _formData['isbn'] = v,
              ),
              TextFormField(
                initialValue: _formData['publisher'],
                decoration: const InputDecoration(labelText: 'Penerbit'),
                onSaved: (v) => _formData['publisher'] = v,
              ),
              TextFormField(
                initialValue: _formData['publishYear']?.toString() ?? '',
                decoration: const InputDecoration(labelText: 'Tahun Terbit'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tahun terbit wajib diisi';
                  }
                  final int? year = int.tryParse(value);
                  if (year == null ||
                      year < 1000 ||
                      year > DateTime.now().year) {
                    return 'Tahun terbit harus antara 1000 - ${DateTime.now().year}';
                  }
                  return null;
                },
                onSaved: (v) {
                  final year = int.tryParse(v ?? '');
                  _formData['publishYear'] = (year != null && year >= 1000)
                      ? year
                      : 1000;
                },
              ),
              DropdownButtonFormField<String>(
                value: _formData['category'],
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _formData['category'] = v),
                onSaved: (v) => _formData['category'] = v,
              ),
              TextFormField(
                initialValue: _formData['description'],
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 3,
                onSaved: (v) => _formData['description'] = v,
              ),
              TextFormField(
                initialValue: _formData['pages']?.toString() ?? '',
                decoration: const InputDecoration(labelText: 'Jumlah Halaman'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jumlah halaman wajib diisi';
                  }
                  final int? pages = int.tryParse(value);
                  if (pages == null || pages < 1) {
                    return 'Jumlah halaman minimal 1';
                  }
                  return null;
                },
                onSaved: (v) {
                  final pages = int.tryParse(v ?? '');
                  _formData['pages'] = (pages != null && pages >= 1)
                      ? pages
                      : 1;
                },
              ),
              TextFormField(
                initialValue: _formData['totalCopies']?.toString(),
                decoration: const InputDecoration(labelText: 'Total Eksemplar'),
                keyboardType: TextInputType.number,
                onSaved: (v) =>
                    _formData['totalCopies'] = int.tryParse(v ?? '') ?? 0,
              ),
              TextFormField(
                initialValue: _formData['location'],
                decoration: const InputDecoration(labelText: 'Lokasi Rak'),
                onSaved: (v) => _formData['location'] = v,
              ),
              TextFormField(
                initialValue: _formData['coverImage'],
                decoration: const InputDecoration(
                  labelText: 'URL Cover (opsional)',
                ),
                onSaved: (v) => _formData['coverImage'] = v,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(widget.book == null ? 'Simpan' : 'Perbarui'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
