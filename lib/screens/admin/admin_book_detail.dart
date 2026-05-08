import 'package:flutter/material.dart';
import '../../services/book_service.dart';
import '../../models/book.dart';
import 'admin_book_form.dart';

class AdminBookDetail extends StatefulWidget {
  final String bookId;
  const AdminBookDetail({super.key, required this.bookId});

  @override
  State<AdminBookDetail> createState() => _AdminBookDetailState();
}

class _AdminBookDetailState extends State<AdminBookDetail> {
  Book? _book;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final book = await BookService.getBookById(widget.bookId);
      setState(() => _book = book);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat detail: $e')));
      Navigator.pop(context);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteBook() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: const Text('Buku akan dihapus secara permanen. Lanjutkan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await BookService.deleteBook(widget.bookId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Buku berhasil dihapus')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal hapus: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_book == null)
      return const Scaffold(body: Center(child: Text('Buku tidak ditemukan')));

    final book = _book!;
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AdminBookForm(book: book)),
              );
              _loadDetail();
            },
          ),
          IconButton(icon: const Icon(Icons.delete), onPressed: _deleteBook),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Penulis: ${book.author}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text('ISBN: ${book.isbn}'),
            Text('Penerbit: ${book.publisher} (${book.publishYear})'),
            Text('Kategori: ${book.category}'),
            Text('Halaman: ${book.pages}'),
            Text('Lokasi: ${book.location}'),
            const Divider(),
            Text('Total eksemplar: ${book.totalCopies}'),
            Text('Tersedia: ${book.availableCopies}'),
            if (book.rating != null)
              Text('Rating: ${book.rating} (${book.totalReviews} ulasan)'),
            const Divider(),
            if (book.description != null && book.description!.isNotEmpty)
              Text('Deskripsi:\n${book.description}'),
            if (book.coverImage != null && book.coverImage!.isNotEmpty)
              Image.network(book.coverImage!, height: 200),
          ],
        ),
      ),
    );
  }
}
