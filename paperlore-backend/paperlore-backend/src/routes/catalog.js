import { Router } from 'express';
import { Readable } from 'stream';

import db from '../config/database.js';
import { authenticate, allowRoles } from '../middleware/auth.js';
import cloudinary from '../config/cloudinary.js';
import { upload } from '../middleware/upload.js';

const router = Router();

// Semua endpoint katalog wajib login.
router.use(authenticate);

// ==========================================
// CATEGORY ROUTES
// ==========================================

// GET semua kategori
router.get('/categories', async (req, res) => {
  try {
    const [categories] = await db.execute(
      `SELECT id, name, description, created_at, updated_at
       FROM categories
       ORDER BY name ASC`
    );

    return res.json({
      success: true,
      data: categories,
    });
  } catch (error) {
    console.error('GET categories error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil data kategori.',
    });
  }
});

// POST tambah kategori (admin)
router.post('/categories', allowRoles('admin'), async (req, res) => {
  try {
    const { name, description = '' } = req.body;

    if (!name || !name.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Nama kategori wajib diisi.',
      });
    }

    const [existing] = await db.execute(
      'SELECT id FROM categories WHERE name = ?',
      [name.trim()]
    );

    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Kategori sudah tersedia.',
      });
    }

    const [result] = await db.execute(
      `INSERT INTO categories (name, description)
       VALUES (?, ?)`,
      [name.trim(), description]
    );

    return res.status(201).json({
      success: true,
      message: 'Kategori berhasil ditambahkan.',
      data: {
        id: result.insertId,
        name: name.trim(),
        description,
      },
    });
  } catch (error) {
    console.error('POST category error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menambahkan kategori.',
    });
  }
});

// PUT edit kategori (admin)
router.put('/categories/:id', allowRoles('admin'), async (req, res) => {
  try {
    const { id } = req.params;
    const { name, description } = req.body;

    if (!name || !name.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Nama kategori wajib diisi.',
      });
    }

    const [existing] = await db.execute(
      'SELECT id FROM categories WHERE id = ?',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Kategori tidak ditemukan.',
      });
    }

    const [duplicate] = await db.execute(
      'SELECT id FROM categories WHERE name = ? AND id != ?',
      [name.trim(), id]
    );

    if (duplicate.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Nama kategori sudah digunakan.',
      });
    }

    await db.execute(
      `UPDATE categories
       SET name = ?, description = ?
       WHERE id = ?`,
      [name.trim(), description ?? '', id]
    );

    return res.json({
      success: true,
      message: 'Kategori berhasil diperbarui.',
    });
  } catch (error) {
    console.error('PUT category error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui kategori.',
    });
  }
});

// DELETE kategori (admin)
router.delete('/categories/:id', allowRoles('admin'), async (req, res) => {
  try {
    const { id } = req.params;

    const [existing] = await db.execute(
      'SELECT id FROM categories WHERE id = ?',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Kategori tidak ditemukan.',
      });
    }

    await db.execute(
      'DELETE FROM categories WHERE id = ?',
      [id]
    );

    return res.json({
      success: true,
      message: 'Kategori berhasil dihapus.',
    });
  } catch (error) {
    console.error('DELETE category error:', error);

    return res.status(400).json({
      success: false,
      message:
        'Kategori tidak dapat dihapus karena masih digunakan oleh buku.',
    });
  }
});

// ==========================================
// BOOK ROUTES
// ==========================================

// GET semua buku + pencarian + filter kategori
router.get('/books', async (req, res) => {
  try {
    const { search, category_id } = req.query;

    let sql = `
      SELECT
        books.id,
        books.category_id,
        books.title,
        books.author,
        books.publisher,
        books.description,
        books.price,
        books.stock,
        books.cover_url,
        books.created_at,
        books.updated_at,
        categories.name AS category_name
      FROM books
      LEFT JOIN categories
        ON books.category_id = categories.id
      WHERE 1 = 1
    `;

    const params = [];

    if (search && search.trim()) {
      sql += `
        AND (
          books.title LIKE ?
          OR books.author LIKE ?
          OR books.publisher LIKE ?
        )
      `;

      const keyword = `%${search.trim()}%`;

      params.push(keyword, keyword, keyword);
    }

    if (category_id) {
      sql += ' AND books.category_id = ?';
      params.push(category_id);
    }

    sql += ' ORDER BY books.created_at DESC';

    const [books] = await db.execute(sql, params);

    return res.json({
      success: true,
      data: books,
    });
  } catch (error) {
    console.error('GET books error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil data buku.',
    });
  }
});

// GET detail satu buku
router.get('/books/:id', async (req, res) => {
  try {
    const { id } = req.params;

    const [books] = await db.execute(
      `SELECT
        books.id,
        books.category_id,
        books.title,
        books.author,
        books.publisher,
        books.description,
        books.price,
        books.stock,
        books.cover_url,
        books.created_at,
        books.updated_at,
        categories.name AS category_name
       FROM books
       LEFT JOIN categories
         ON books.category_id = categories.id
       WHERE books.id = ?`,
      [id]
    );

    if (books.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Buku tidak ditemukan.',
      });
    }

    return res.json({
      success: true,
      data: books[0],
    });
  } catch (error) {
    console.error('GET book detail error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil detail buku.',
    });
  }
});

// POST tambah buku (admin)
router.post('/books', allowRoles('admin'), async (req, res) => {
  try {
    const {
      category_id,
      title,
      author,
      publisher = '',
      description = '',
      price,
      stock = 0,
      cover_url = '',
    } = req.body;

    const parsedPrice = Number(price);
    const parsedStock = Number(stock);
    const parsedCategory = Number(category_id);

    if (
      !title ||
      !title.trim() ||
      !author ||
      !author.trim() ||
      !category_id ||
      !Number.isInteger(parsedCategory) ||
      !Number.isFinite(parsedPrice) ||
      parsedPrice <= 0 ||
      !Number.isInteger(parsedStock) ||
      parsedStock < 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Data buku tidak valid atau belum lengkap.',
      });
    }

    const [category] = await db.execute(
      'SELECT id FROM categories WHERE id = ?',
      [parsedCategory]
    );

    if (category.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Kategori buku tidak ditemukan.',
      });
    }

    const [result] = await db.execute(
      `INSERT INTO books (
        category_id,
        title,
        author,
        publisher,
        description,
        price,
        stock,
        cover_url
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        parsedCategory,
        title.trim(),
        author.trim(),
        publisher,
        description,
        parsedPrice,
        parsedStock,
        cover_url,
      ]
    );

    return res.status(201).json({
      success: true,
      message: 'Buku berhasil ditambahkan.',
      data: {
        id: result.insertId,
      },
    });
  } catch (error) {
    console.error('POST book error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menambahkan buku.',
    });
  }
});

// PUT edit buku (admin)
// cover_url lama tetap dipertahankan jika tidak ada cover baru.
router.put('/books/:id', allowRoles('admin'), async (req, res) => {
  try {
    const { id } = req.params;

    const {
      category_id,
      title,
      author,
      publisher,
      description,
      price,
      stock,
      cover_url,
    } = req.body;

    const parsedPrice = Number(price);
    const parsedStock = Number(stock);
    const parsedCategory = Number(category_id);

    if (
      !title ||
      !title.trim() ||
      !author ||
      !author.trim() ||
      !category_id ||
      !Number.isInteger(parsedCategory) ||
      !Number.isFinite(parsedPrice) ||
      parsedPrice <= 0 ||
      !Number.isInteger(parsedStock) ||
      parsedStock < 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Data buku tidak valid atau belum lengkap.',
      });
    }

    const [existingBook] = await db.execute(
      'SELECT id FROM books WHERE id = ?',
      [id]
    );

    if (existingBook.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Buku tidak ditemukan.',
      });
    }

    const [category] = await db.execute(
      'SELECT id FROM categories WHERE id = ?',
      [parsedCategory]
    );

    if (category.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Kategori buku tidak ditemukan.',
      });
    }

    await db.execute(
      `UPDATE books SET
        category_id = ?,
        title = ?,
        author = ?,
        publisher = COALESCE(?, publisher),
        description = ?,
        price = ?,
        stock = ?,
        cover_url = COALESCE(?, cover_url)
       WHERE id = ?`,
      [
        parsedCategory,
        title.trim(),
        author.trim(),
        publisher ?? null,
        description ?? '',
        parsedPrice,
        parsedStock,
        cover_url ?? null,
        id,
      ]
    );

    return res.json({
      success: true,
      message: 'Buku berhasil diperbarui.',
    });
  } catch (error) {
    console.error('PUT book error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui buku.',
    });
  }
});

// DELETE buku (admin)
router.delete('/books/:id', allowRoles('admin'), async (req, res) => {
  try {
    const { id } = req.params;

    const [existing] = await db.execute(
      'SELECT id FROM books WHERE id = ?',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Buku tidak ditemukan.',
      });
    }

    await db.execute(
      'DELETE FROM books WHERE id = ?',
      [id]
    );

    return res.json({
      success: true,
      message: 'Buku berhasil dihapus.',
    });
  } catch (error) {
    console.error('DELETE book error:', error);

    return res.status(400).json({
      success: false,
      message:
        'Buku tidak dapat dihapus karena sudah digunakan dalam transaksi.',
    });
  }
});

// ==========================================
// BOOK COVER UPLOAD
// ==========================================

// POST upload cover buku ke Cloudinary (admin)
router.post(
  '/books/:id/cover',
  allowRoles('admin'),
  upload.single('cover'),
  async (req, res) => {
    try {
      const { id } = req.params;

      if (!req.file) {
        return res.status(400).json({
          success: false,
          message: 'File cover belum dipilih.',
        });
      }

      const [existingBook] = await db.execute(
        'SELECT id FROM books WHERE id = ?',
        [id]
      );

      if (existingBook.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Buku tidak ditemukan.',
        });
      }

      if (
        !process.env.CLOUDINARY_CLOUD_NAME ||
        !process.env.CLOUDINARY_API_KEY ||
        !process.env.CLOUDINARY_API_SECRET
      ) {
        return res.status(500).json({
          success: false,
          message: 'Konfigurasi Cloudinary belum lengkap.',
        });
      }

      const result = await new Promise((resolve, reject) => {
        const stream = cloudinary.uploader.upload_stream(
          {
            folder: 'paperlore/covers',
            resource_type: 'image',
          },
          (error, uploadedImage) => {
            if (error) {
              reject(error);
            } else {
              resolve(uploadedImage);
            }
          }
        );

        Readable.from(req.file.buffer).pipe(stream);
      });

      await db.execute(
        'UPDATE books SET cover_url = ? WHERE id = ?',
        [result.secure_url, id]
      );

      return res.json({
        success: true,
        message: 'Cover buku berhasil diunggah.',
        data: {
          cover_url: result.secure_url,
        },
      });
    } catch (error) {
      console.error('UPLOAD cover error:', error);

      return res.status(500).json({
        success: false,
        message: 'Gagal mengunggah cover buku.',
      });
    }
  }
);

export default router;