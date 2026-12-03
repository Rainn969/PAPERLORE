import multer from 'multer';

const allowedMimeTypes = [
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
];

const storage = multer.memoryStorage();

const fileFilter = (req, file, cb) => {
  const mimeType = file.mimetype?.toLowerCase();

  if (allowedMimeTypes.includes(mimeType)) {
    return cb(null, true);
  }

  console.log('File upload ditolak:', {
    originalname: file.originalname,
    mimetype: file.mimetype,
  });

  cb(new Error('Only JPG, PNG, and WEBP images are allowed.'));
};

export const upload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024,
  },
});