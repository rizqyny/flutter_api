import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/book_service.dart';
import '../../models/book.dart';
import 'admin_book_form.dart';
import 'admin_book_detail.dart';

class AdminBookList extends StatefulWidget {
  const AdminBookList({super.key});

  @override
  State<AdminBookList> createState() => _AdminBookListState();
}

class _AdminBookListState extends State<AdminBookList> {
  List<Book> _books = [];
  bool _isLoading = false;
  int _currentPage = 1;
  int _totalPages = 1;
  final int _limit = 10;

  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  String? _searchQuery;
  String? _authorFilter;
  bool? _availableFilter;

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

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    try {
      final data = await BookService.getBooks(
        page: _currentPage,
        limit: _limit,
        category: _selectedCategory,
        author: _authorFilter,
        available: _availableFilter,
        search: _searchQuery,
      );
      setState(() {
        // data['books'] sudah berupa List<Book>, langsung assign
        _books = data['books'] as List<Book>;
        _totalPages = data['pagination']['totalPages'] as int;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat buku: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _search() {
    setState(() {
      _searchQuery = _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim();
      _currentPage = 1;
    });
    _loadBooks();
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      setState(() => _currentPage++);
      _loadBooks();
    }
  }

  void _prevPage() {
    if (_currentPage > 1) {
      setState(() => _currentPage--);
      _loadBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Buku'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadBooks),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Cari judul, penulis, ISBN',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.search),
                        ),
                        onSubmitted: (_) => _search(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _search,
                      child: const Text('Cari'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text('Kategori: '),
                      DropdownButton<String>(
                        value: _selectedCategory,
                        hint: const Text('Semua'),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Semua'),
                          ),
                          ..._categories.map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          ),
                        ],
                        onChanged: (val) {
                          setState(() => _selectedCategory = val);
                          _currentPage = 1;
                          _loadBooks();
                        },
                      ),
                      const SizedBox(width: 16),
                      const Text('Tersedia: '),
                      DropdownButton<bool?>(
                        value: _availableFilter,
                        hint: const Text('Semua'),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Semua')),
                          DropdownMenuItem(value: true, child: Text('Ya')),
                          DropdownMenuItem(value: false, child: Text('Tidak')),
                        ],
                        onChanged: (val) {
                          setState(() => _availableFilter = val);
                          _currentPage = 1;
                          _loadBooks();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // List Buku
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _books.isEmpty
                ? const Center(child: Text('Tidak ada buku'))
                : ListView.builder(
                    itemCount: _books.length,
                    itemBuilder: (ctx, idx) {
                      final book = _books[idx];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(book.title[0].toUpperCase()),
                        ),
                        title: Text(book.title),
                        subtitle: Text(
                          '${book.author} | Tersedia: ${book.availableCopies}/${book.totalCopies}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AdminBookDetail(bookId: book.id),
                              ),
                            ).then((_) => _loadBooks());
                          },
                        ),
                      );
                    },
                  ),
          ),
          // Pagination
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _prevPage,
                ),
                Text('Halaman $_currentPage dari $_totalPages'),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _nextPage,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AdminBookForm()),
          ).then((_) => _loadBooks());
        },
      ),
    );
  }
}
