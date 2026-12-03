
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/api_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const Color ink = Color(0xFF171816);
  static const Color panel = Color(0xFF242520);
  static const Color ivory = Color(0xFFEDE4D4);
  static const Color burgundy = Color(0xFF873F46);
  static const Color olive = Color(0xFF85866A);
  static const Color gold = Color(0xFFB69A68);
  static const Color muted = Color(0xFF99958B);
  static const Color border = Color(0xFF3A3A33);

  List<Map<String, dynamic>> books = [];
  List<Map<String, dynamic>> categories = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final booksResult = await ApiService.get('/books');
      final categoriesResult = await ApiService.get('/categories');

      if (!mounted) return;

      setState(() {
        books = List<Map<String, dynamic>>.from(booksResult);
        categories = List<Map<String, dynamic>>.from(categoriesResult);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Gagal mengambil data: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: panel,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String formatPrice(dynamic value) {
    final price = double.tryParse(value.toString()) ?? 0;
    final formatted = price.toStringAsFixed(0);
    final reversed = formatted.split('').reversed.toList();

    final result = <String>[];

    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) {
        result.add('.');
      }
      result.add(reversed[i]);
    }

    return 'Rp ${result.reversed.join()}';
  }

  Future<void> deleteBook(Map<String, dynamic> book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: panel,
          title: const Text(
            'Hapus Buku',
            style: TextStyle(color: ivory),
          ),
          content: Text(
            'Yakin ingin menghapus "${book['title']}"?',
            style: const TextStyle(color: muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: muted),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Hapus',
                style: TextStyle(color: burgundy),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await ApiService.delete('/books/${book['id']}');

      if (!mounted) return;

      showMessage('Buku berhasil dihapus.');
      await loadData();
    } catch (e) {
      if (!mounted) return;
      showMessage('Gagal menghapus buku: $e');
    }
  }

  Future<void> showBookForm({Map<String, dynamic>? book}) async {
    final isEditing = book != null;

    final titleController = TextEditingController(
      text: book?['title']?.toString() ?? '',
    );

    final authorController = TextEditingController(
      text: book?['author']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: book?['description']?.toString() ?? '',
    );

    final priceController = TextEditingController(
      text: book?['price']?.toString() ?? '',
    );

    final stockController = TextEditingController(
      text: book?['stock']?.toString() ?? '0',
    );

    int? selectedCategory = int.tryParse(
      book?['category_id']?.toString() ?? '',
    );

    XFile? selectedImage;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> pickImage() async {
              try {
                final picker = ImagePicker();

                final image = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 85,
                );

                if (image == null) return;

                final bytes = await image.readAsBytes();

                if (bytes.length > 5 * 1024 * 1024) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Ukuran gambar maksimal 5 MB.',
                      ),
                    ),
                  );
                  return;
                }

                setDialogState(() {
                  selectedImage = image;
                });
              } catch (e) {
                if (!dialogContext.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal memilih gambar: $e'),
                  ),
                );
              }
            }

            Widget coverPreview() {
              final existingCover = book?['cover_url']?.toString() ?? '';

              if (selectedImage != null) {
                return FutureBuilder(
                  future: selectedImage!.readAsBytes(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Image.memory(
                        snapshot.data!,
                        width: 110,
                        height: 145,
                        fit: BoxFit.cover,
                      );
                    }

                    return const SizedBox(
                      width: 110,
                      height: 145,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: gold,
                        ),
                      ),
                    );
                  },
                );
              }

              if (existingCover.isNotEmpty) {
                return Image.network(
                  existingCover,
                  width: 110,
                  height: 145,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return coverPlaceholder();
                  },
                );
              }

              return coverPlaceholder();
            }

            return AlertDialog(
              backgroundColor: panel,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 24,
              ),
              title: Text(
                isEditing ? 'Edit Buku' : 'Tambah Buku',
                style: const TextStyle(
                  color: ivory,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cover Buku',
                        style: TextStyle(
                          color: ivory,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: coverPreview(),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Pilih gambar cover buku.',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: isSaving ? null : pickImage,
                                  icon: const Icon(
                                    Icons.image_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Pilih Gambar'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: gold,
                                    side: const BorderSide(color: gold),
                                  ),
                                ),
                                if (selectedImage != null)
                                  const Text(
                                    'Gambar baru dipilih',
                                    style: TextStyle(
                                      color: olive,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      buildTextField(
                        controller: titleController,
                        label: 'Judul Buku',
                        hint: 'Masukkan judul buku',
                      ),

                      buildTextField(
                        controller: authorController,
                        label: 'Penulis',
                        hint: 'Masukkan nama penulis',
                      ),

                      buildTextField(
                        controller: descriptionController,
                        label: 'Deskripsi',
                        hint: 'Masukkan deskripsi buku',
                        maxLines: 3,
                      ),

                      buildTextField(
                        controller: priceController,
                        label: 'Harga',
                        hint: 'Contoh: 75000',
                        keyboardType: TextInputType.number,
                      ),

                      buildTextField(
                        controller: stockController,
                        label: 'Stok',
                        hint: 'Masukkan jumlah stok',
                        keyboardType: TextInputType.number,
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Kategori',
                        style: TextStyle(
                          color: ivory,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),

                      DropdownButtonFormField<int>(
                        initialValue: selectedCategory,
                        dropdownColor: panel,
                        style: const TextStyle(color: ivory),
                        decoration: inputDecoration(
                          'Pilih kategori buku',
                        ),
                        items: categories.map((category) {
                          final id = int.tryParse(
                            category['id'].toString(),
                          );

                          return DropdownMenuItem<int>(
                            value: id,
                            child: Text(
                              category['name']?.toString() ??
                                  category['category_name']?.toString() ??
                                  'Kategori',
                            ),
                          );
                        }).where((item) => item.value != null).toList(),
                        onChanged: isSaving
                            ? null
                            : (value) {
                                setDialogState(() {
                                  selectedCategory = value;
                                });
                              },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: muted),
                  ),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final title = titleController.text.trim();
                          final author = authorController.text.trim();
                          final price = double.tryParse(
                            priceController.text.trim(),
                          );
                          final stock = int.tryParse(
                            stockController.text.trim(),
                          );

                          if (title.isEmpty ||
                              author.isEmpty ||
                              price == null ||
                              price <= 0 ||
                              stock == null ||
                              stock < 0 ||
                              selectedCategory == null) {
                            showMessage(
                              'Periksa kembali data buku yang diisi.',
                            );
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            final body = <String, dynamic>{
                              'title': title,
                              'author': author,
                              'description':
                                  descriptionController.text.trim(),
                              'price': price,
                              'stock': stock,
                              'category_id': selectedCategory,
                              // Pertahankan cover lama saat tidak mengganti gambar.
                              'cover_url':
                                  book?['cover_url']?.toString() ?? '',
                            };

                            dynamic bookId;

                            if (isEditing) {
                              bookId = book['id'];

                              await ApiService.put(
                                '/books/$bookId',
                                body: body,
                              );
                            } else {
                              final result = await ApiService.post(
                                '/books',
                                body: body,
                              );

                              bookId = result['id'];
                            }

                            if (selectedImage != null) {
                              await ApiService.uploadBookCover(
                                '/books/$bookId/cover',
                                selectedImage!,
                              );
                            }

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            showMessage(
                              isEditing
                                  ? 'Buku berhasil diperbarui.'
                                  : 'Buku berhasil ditambahkan.',
                            );

                            await loadData();
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });

                            if (!dialogContext.mounted) return;

                            showMessage('Gagal menyimpan buku: $e');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: burgundy,
                    foregroundColor: ivory,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ivory,
                          ),
                        )
                      : Text(isEditing ? 'Simpan' : 'Tambah Buku'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    authorController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: ivory,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(color: ivory),
            decoration: inputDecoration(hint),
          ),
        ],
      ),
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: muted, fontSize: 13),
      filled: true,
      fillColor: ink,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: gold),
      ),
    );
  }

  Widget coverPlaceholder() {
    return Container(
      width: 110,
      height: 145,
      color: ink,
      child: const Icon(
        Icons.menu_book_rounded,
        color: olive,
        size: 38,
      ),
    );
  }

  Widget buildBookCard(Map<String, dynamic> book) {
    final coverUrl = book['cover_url']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: coverUrl.isNotEmpty
                ? Image.network(
                    coverUrl,
                    width: 68,
                    height: 92,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return coverPlaceholderSmall();
                    },
                  )
                : coverPlaceholderSmall(),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book['title']?.toString() ?? 'Tanpa Judul',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ivory,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  book['author']?.toString() ?? 'Penulis tidak diketahui',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatPrice(book['price']),
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Stok: ${book['stock'] ?? 0}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Column(
            children: [
              IconButton(
                tooltip: 'Edit buku',
                onPressed: () => showBookForm(book: book),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: gold,
                  size: 20,
                ),
              ),
              IconButton(
                tooltip: 'Hapus buku',
                onPressed: () => deleteBook(book),
                icon: const Icon(
                  Icons.delete_outline,
                  color: burgundy,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget coverPlaceholderSmall() {
    return Container(
      width: 68,
      height: 92,
      color: ink,
      child: const Icon(
        Icons.menu_book_rounded,
        color: olive,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ink,
      appBar: AppBar(
        backgroundColor: ink,
        elevation: 0,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            color: ivory,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(
              Icons.refresh_rounded,
              color: ivory,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showBookForm(),
        backgroundColor: burgundy,
        foregroundColor: ivory,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Buku'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: gold),
            )
          : RefreshIndicator(
              color: gold,
              backgroundColor: panel,
              onRefresh: loadData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
                children: [
                  const Text(
                    'Kelola Katalog',
                    style: TextStyle(
                      color: ivory,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Atur koleksi buku yang tersedia di PAPERLORE.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: burgundy.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.library_books_outlined,
                            color: gold,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Buku',
                              style: TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${books.length} Buku',
                              style: const TextStyle(
                                color: ivory,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Buku',
                        style: TextStyle(
                          color: ivory,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${books.length} item',
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  if (books.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            color: olive,
                            size: 42,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Belum ada buku',
                            style: TextStyle(
                              color: ivory,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Tambahkan buku pertama ke katalog.',
                            style: TextStyle(
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...books.map(buildBookCard),
                ],
              ),
            ),
    );
  }
}