require('dotenv').config();
const express = require('express');
const cors = require('cors');
const multer = require('multer');
const fs = require('node:fs');
const { getChatResponse } = require('./chat_service');
const fsp = require('node:fs/promises');
const path = require('node:path');
const crypto = require('node:crypto');
const mysql = require('mysql2/promise');
const { sendMail, randomPassword } = require('./mail_service');

const app = express();
const upload = multer({ storage: multer.memoryStorage() });

const PORT = Number(process.env.PORT || 8080);
const ALLOWED_ORIGINS = new Set((process.env.ALLOWED_ORIGINS || '').split(',').map((s) => s.trim()).filter(Boolean));
const UPLOAD_DIR = path.join(__dirname, 'uploads');
const BASE_URL = (process.env.BASE_URL || `http://localhost:${PORT}`).replace(/\/+$/, '');
const JWT_SECRET = process.env.JWT_SECRET || 'change-me-in-production';

// Database config
const DB_HOST = process.env.DB_HOST || 'localhost';
const DB_USER = process.env.DB_USER || 'root';
const DB_PASS = process.env.DB_PASS || '';
const DB_NAME = process.env.DB_NAME || 'morocco_guide';
const DB_PORT = Number(process.env.DB_PORT || 3306);

let db;

// Create MySQL connection pool
function initDb() {
  db = mysql.createPool({
    host: DB_HOST,
    user: DB_USER,
    password: DB_PASS,
    database: DB_NAME,
    port: DB_PORT,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
  });
  console.log(`Connected to MySQL: ${DB_HOST}:${DB_PORT}/${DB_NAME}`);
}

app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.use(express.json({ limit: '2mb' }));
app.use('/uploads', express.static(UPLOAD_DIR));

function ensureDir(dir) {
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
}

function uid() {
  return crypto.randomUUID();
}

function now() {
  return new Date().toISOString();
}

function normalizeEmail(email = '') {
  return String(email).trim().toLowerCase();
}

function hashPassword(password, salt = crypto.randomBytes(16).toString('hex')) {
  const hash = crypto.pbkdf2Sync(String(password), salt, 120000, 64, 'sha256').toString('hex');
  return `${salt}:${hash}`;
}

function verifyPassword(password, stored) {
  if (!stored?.includes(':')) return false;
  const [salt, hash] = stored.split(':');
  const candidate = crypto.pbkdf2Sync(String(password), salt, 120000, 64, 'sha256').toString('hex');
  return crypto.timingSafeEqual(Buffer.from(hash, 'hex'), Buffer.from(candidate, 'hex'));
}

function signToken(userId) {
  const raw = `${userId}.${uid()}.${Date.now()}.${JWT_SECRET}`;
  return crypto.createHash('sha256').update(raw).digest('hex');
}

function sanitizeFilename(name) {
  return String(name || 'file').replaceAll(/[^A-Za-z0-9._-]/g, '_');
}

function publicUrlFor(filePath) {
  return `${BASE_URL}/uploads/${filePath}`;
}

function sendError(res, status, message) {
  return res.status(status).json({ error: message });
}

async function getAuthUser(req) {
  const auth = String(req.headers.authorization || '');
  const token = auth.startsWith('Bearer ') ? auth.slice(7) : null;
  if (!token) return null;
  const [sessions] = await db.query('SELECT user_id FROM sessions WHERE token = ?', [token]);
  if (!sessions.length) return null;
  const [users] = await db.query('SELECT id, name, email, role, photo_url, email_verified, created_at FROM users WHERE id = ?', [sessions[0].user_id]);
  if (!users.length) return null;
  const user = users[0];
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    photoUrl: user.photo_url,
    emailVerified: user.email_verified,
    createdAt: user.created_at,
  };
}

async function authRequired(req, res, next) {
  const user = await getAuthUser(req);
  if (!user) return sendError(res, 401, 'Unauthorized');
  req.user = user;
  next();
}

async function adminRequired(req, res, next) {
  const user = await getAuthUser(req);
  if (user?.role !== 'admin') return sendError(res, 403, 'Admin only');
  req.user = user;
  next();
}

function publicUser(user) {
  if (!user) return null;
  const { passwordHash, password_hash, ...safe } = user;
  return safe;
}

ensureDir(UPLOAD_DIR);

app.get('/health', (req, res) => res.json({ ok: true }));

app.post('/auth/register', async (req, res) => {
  try {
    const { name, email, password } = req.body || {};
    if (!name || !email || !password) return sendError(res, 400, 'name, email, password required');
    
    const [existing] = await db.query('SELECT id FROM users WHERE LOWER(email) = ?', [normalizeEmail(email)]);
    if (existing.length) return sendError(res, 409, 'Email already used');
    
    const [adminCheck] = await db.query('SELECT id FROM users WHERE role = "admin" LIMIT 1');
    const role = adminCheck.length ? 'visitor' : 'admin';
    
    const userId = uid();
    const token = signToken(userId);
    const passwordHash = hashPassword(password);
    
    await db.query('INSERT INTO users (id, name, email, role, password_hash) VALUES (?, ?, ?, ?, ?)', 
      [userId, name, normalizeEmail(email), role, passwordHash]);
    await db.query('INSERT INTO sessions (token, user_id) VALUES (?, ?)', [token, userId]);
    
    const user = { id: userId, name, email: normalizeEmail(email), role, photoUrl: '', emailVerified: false };
    return res.json({ token, user });
  } catch (e) {
    console.error('Register error:', e);
    return sendError(res, 500, e.message || 'register failed');
  }
});

app.post('/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body || {};
    if (!email || !password) return sendError(res, 400, 'email and password required');
    
    const [users] = await db.query('SELECT id, role, password_hash FROM users WHERE LOWER(email) = ?', [normalizeEmail(email)]);
    if (!users.length || !verifyPassword(password, users[0].password_hash)) {
      return sendError(res, 401, 'Invalid credentials');
    }
    
    const user = users[0];
    const token = signToken(user.id);
    await db.query('INSERT INTO sessions (token, user_id) VALUES (?, ?)', [token, user.id]);
    
    const [fullUser] = await db.query('SELECT id, name, email, role, photo_url, email_verified, created_at FROM users WHERE id = ?', [user.id]);
    const userData = fullUser[0];
    const userResp = { id: userData.id, name: userData.name, email: userData.email, role: userData.role, photoUrl: userData.photo_url, emailVerified: userData.email_verified, createdAt: userData.created_at };
    return res.json({ token, user: userResp });
  } catch (e) {
    console.error('Login error:', e);
    return sendError(res, 500, e.message || 'login failed');
  }
});

app.post('/auth/logout', authRequired, async (req, res) => {
  const auth = String(req.headers.authorization || '');
  const token = auth.startsWith('Bearer ') ? auth.slice(7) : null;
  if (token) {
    await db.query('DELETE FROM sessions WHERE token = ?', [token]);
  }
  res.json({ ok: true });
});

app.get('/me', authRequired, async (req, res) => {
  try {
    const [users] = await db.query('SELECT id, name, email, role, photo_url, email_verified, created_at FROM users WHERE id = ?', [req.user.id]);
    if (!users.length) return sendError(res, 404, 'User not found');
    
    const [favRows] = await db.query('SELECT place_id FROM favorites WHERE user_id = ?', [req.user.id]);
    const favorites = favRows.map(f => f.place_id);
    
    const userData = users[0];
    const user = { id: userData.id, name: userData.name, email: userData.email, role: userData.role, photoUrl: userData.photo_url, emailVerified: userData.email_verified, createdAt: userData.created_at };
    res.json({ user, favorites });
  } catch (e) {
    console.error('GET /me error:', e);
    return sendError(res, 500, e.message);
  }
});

app.patch('/me', authRequired, async (req, res) => {
  try {
    const { name, photoUrl, password } = req.body || {};
    const updates = [];
    const params = [];
    
    if (name !== undefined) {
      updates.push('name = ?');
      params.push(String(name).trim());
    }
    if (photoUrl !== undefined) {
      updates.push('photo_url = ?');
      params.push(String(photoUrl).trim());
    }
    if (password) {
      updates.push('password_hash = ?');
      params.push(hashPassword(password));
    }
    
    if (updates.length) {
      updates.push('updated_at = NOW()');
      params.push(req.user.id);
      await db.query(`UPDATE users SET ${updates.join(', ')} WHERE id = ?`, params);
    }
    
    const [users] = await db.query('SELECT id, name, email, role, photo_url, email_verified, created_at FROM users WHERE id = ?', [req.user.id]);
    const userData = users[0];
    const user = { id: userData.id, name: userData.name, email: userData.email, role: userData.role, photoUrl: userData.photo_url, emailVerified: userData.email_verified, createdAt: userData.created_at };
    res.json({ user });
  } catch (e) {
    console.error('PATCH /me error:', e);
    return sendError(res, 500, e.message);
  }
});

app.patch('/me/change-password', authRequired, async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body || {};
    if (!currentPassword || !newPassword) return sendError(res, 400, 'currentPassword and newPassword required');
    
    const [users] = await db.query('SELECT password_hash FROM users WHERE id = ?', [req.user.id]);
    if (!users.length) return sendError(res, 404, 'User not found');
    if (!verifyPassword(currentPassword, users[0].password_hash)) return sendError(res, 401, 'Current password incorrect');
    
    const newHash = hashPassword(newPassword);
    await db.query('UPDATE users SET password_hash = ?, updated_at = NOW() WHERE id = ?', [newHash, req.user.id]);

    try {
      await sendMail({
        to: req.user.email,
        subject: 'Your Morocco Guide password was changed',
        text: `Hello ${req.user.name || ''},\n\nYour Morocco Guide password was successfully changed. If this was not you, contact support immediately.`,
        html: `<p>Hello ${req.user.name || ''},</p><p>Your Morocco Guide password was successfully changed.</p><p>If this was not you, contact support immediately.</p>`,
      });
    } catch (mailError) {
      console.warn('Password change email failed:', mailError.message);
    }

    res.json({ ok: true });
  } catch (e) {
    console.error('PATCH /me/change-password error:', e);
    return sendError(res, 500, e.message);
  }
});

app.post('/me/verify-email', authRequired, async (req, res) => {
  try {
    try {
      await sendMail({
        to: req.user.email,
        subject: 'Verify your Morocco Guide email',
        text: `Hello ${req.user.name || ''},\n\nYour email has been marked as verified in Morocco Guide.`,
        html: `<p>Hello ${req.user.name || ''},</p><p>Your email has been marked as verified in Morocco Guide.</p>`,
      });
    } catch (mailError) {
      console.warn('Verification email failed:', mailError.message);
    }
    await db.query('UPDATE users SET email_verified = TRUE, updated_at = NOW() WHERE id = ?', [req.user.id]);
    res.json({ ok: true });
  } catch (e) {
    console.error('POST /me/verify-email error:', e);
    return sendError(res, 500, e.message);
  }
});

app.post('/auth/reset-password', async (req, res) => {
  try {
    const { email } = req.body || {};
    if (!email) return sendError(res, 400, 'email required');

    const normalizedEmail = normalizeEmail(email);
    const [users] = await db.query('SELECT id, name, email FROM users WHERE LOWER(email) = ?', [normalizedEmail]);
    if (!users.length) return sendError(res, 404, 'Email not found');

    const tempPassword = randomPassword(12);
    await db.query('UPDATE users SET password_hash = ?, updated_at = NOW() WHERE id = ?', [hashPassword(tempPassword), users[0].id]);

    await sendMail({
      to: users[0].email,
      subject: 'Morocco Guide password reset',
      text: `Hello ${users[0].name || ''},\n\nA temporary password was created for your Morocco Guide account.\n\nTemporary password: ${tempPassword}\n\nPlease sign in and change it immediately.`,
      html: `<p>Hello ${users[0].name || ''},</p><p>A temporary password was created for your Morocco Guide account.</p><p><strong>Temporary password:</strong> ${tempPassword}</p><p>Please sign in and change it immediately.</p>`,
    });

    return res.json({ ok: true, message: 'Temporary password sent by email' });
  } catch (e) {
    console.error('POST /auth/reset-password error:', e);
    return sendError(res, 500, e.message || 'reset password failed');
  }
});

app.post('/uploads', authRequired, upload.single('file'), async (req, res) => {
  try {
    if (!req.file) return sendError(res, 400, 'file required');
    const folder = String(req.body.folder || '').split('/').filter(Boolean).join('/');
    const safeOriginal = sanitizeFilename(req.file.originalname || 'file');
    const filename = `${Date.now()}_${uid()}_${safeOriginal}`;
    const targetDir = folder ? path.join(UPLOAD_DIR, folder) : UPLOAD_DIR;
    ensureDir(targetDir);
    const finalPath = path.join(targetDir, filename);
    await fsp.writeFile(finalPath, req.file.buffer);
    const relativePath = path.relative(UPLOAD_DIR, finalPath).split(path.sep).join('/');
    return res.json({ url: publicUrlFor(relativePath), path: relativePath });
  } catch (e) {
    console.error('Upload failed:', e);
    return sendError(res, 500, e.message || 'upload failed');
  }
});

app.get('/cities', async (req, res) => {
  try {
    const [cities] = await db.query('SELECT id, name, description, image_url, region, lat, lng FROM cities ORDER BY name');
    const mapped = cities.map(c => ({
      id: c.id,
      name: c.name,
      description: c.description,
      imageUrl: c.image_url,
      region: c.region,
      lat: c.lat,
      lng: c.lng,
    }));
    res.json({ cities: mapped });
  } catch (e) {
    console.error('GET /cities error:', e);
    return sendError(res, 500, e.message);
  }
});

app.get('/cities/:id', async (req, res) => {
  try {
    const [cities] = await db.query('SELECT id, name, description, image_url, region, lat, lng FROM cities WHERE id = ?', [req.params.id]);
    if (!cities.length) return sendError(res, 404, 'City not found');
    
    const [places] = await db.query('SELECT id, city_id, name, description, image_url, lat, lng, type, rating FROM places WHERE city_id = ?', [req.params.id]);
    
    const city = cities[0];
    const cityResp = { id: city.id, name: city.name, description: city.description, imageUrl: city.image_url, region: city.region, lat: city.lat, lng: city.lng };
    const placesResp = places.map(p => ({
      id: p.id,
      cityId: p.city_id,
      name: p.name,
      description: p.description,
      imageUrl: p.image_url,
      lat: p.lat,
      lng: p.lng,
      type: p.type,
      rating: p.rating,
    }));
    res.json({ city: cityResp, places: placesResp });
  } catch (e) {
    console.error('GET /cities/:id error:', e);
    return sendError(res, 500, e.message);
  }
});

app.post('/admin/cities', adminRequired, async (req, res) => {
  try {
    const { name, description = '', imageUrl = '', region = '' } = req.body || {};
    if (!name) return sendError(res, 400, 'name required');
    
    const cityId = uid();
    await db.query('INSERT INTO cities (id, name, description, image_url, region) VALUES (?, ?, ?, ?, ?)',
      [cityId, name, description, imageUrl, region]);
    
    const city = { id: cityId, name, description, imageUrl, region };
    res.json({ city });
  } catch (e) {
    console.error('POST /admin/cities error:', e);
    return sendError(res, 500, e.message);
  }
});

app.put('/admin/cities/:id', adminRequired, async (req, res) => {
  try {
    const { name, description, imageUrl, region } = req.body || {};
    const updates = [];
    const params = [];
    
    if (name !== undefined) {
      updates.push('name = ?');
      params.push(name);
    }
    if (description !== undefined) {
      updates.push('description = ?');
      params.push(description);
    }
    if (imageUrl !== undefined) {
      updates.push('image_url = ?');
      params.push(imageUrl);
    }
    if (region !== undefined) {
      updates.push('region = ?');
      params.push(region);
    }
    
    if (updates.length) {
      updates.push('updated_at = NOW()');
      params.push(req.params.id);
      await db.query(`UPDATE cities SET ${updates.join(', ')} WHERE id = ?`, params);
    }
    
    const [cities] = await db.query('SELECT id, name, description, image_url, region FROM cities WHERE id = ?', [req.params.id]);
    if (!cities.length) return sendError(res, 404, 'City not found');
    
    const c = cities[0];
    const city = { id: c.id, name: c.name, description: c.description, imageUrl: c.image_url, region: c.region };
    res.json({ city });
  } catch (e) {
    console.error('PUT /admin/cities/:id error:', e);
    return sendError(res, 500, e.message);
  }
});

app.patch('/admin/cities/:id', adminRequired, async (req, res) => {
  try {
    const { name, description, imageUrl, region, lat, lng } = req.body || {};
    const updates = [];
    const params = [];

    if (name        !== undefined) { updates.push('name = ?');        params.push(name); }
    if (description !== undefined) { updates.push('description = ?'); params.push(description); }
    if (imageUrl    !== undefined) { updates.push('image_url = ?');   params.push(imageUrl); }
    if (region      !== undefined) { updates.push('region = ?');      params.push(region); }
    if (lat         !== undefined) { updates.push('lat = ?');         params.push(lat); }
    if (lng         !== undefined) { updates.push('lng = ?');         params.push(lng); }

    if (updates.length) {
      updates.push('updated_at = NOW()');
      params.push(req.params.id);
      await db.query(`UPDATE cities SET ${updates.join(', ')} WHERE id = ?`, params);
    }

    const [cities] = await db.query(
      'SELECT id, name, description, image_url, region, lat, lng FROM cities WHERE id = ?',
      [req.params.id]
    );
    if (!cities.length) return sendError(res, 404, 'City not found');

    const c = cities[0];
    res.json({ city: {
      id: c.id, name: c.name, description: c.description,
      imageUrl: c.image_url, region: c.region, lat: c.lat, lng: c.lng,
    }});
  } catch (e) {
    console.error('PATCH /admin/cities/:id error:', e);
    return sendError(res, 500, e.message);
  }
});

app.delete('/admin/cities/:id', adminRequired, async (req, res) => {
  try {
    await db.query('DELETE FROM cities WHERE id = ?', [req.params.id]);
    res.json({ ok: true });
  } catch (e) {
    console.error('DELETE /admin/cities/:id error:', e);
    return sendError(res, 500, e.message);
  }
});

app.get('/places', async (req, res) => {
  try {
    let query = 'SELECT id, city_id, name, description, image_url, lat, lng, type, rating FROM places';
    let params = [];
    
    if (req.query.cityId) {
      query += ' WHERE city_id = ?';
      params.push(req.query.cityId);
    }
    
    const [places] = await db.query(query, params);
    const mapped = places.map(p => ({
      id: p.id,
      cityId: p.city_id,
      name: p.name,
      description: p.description,
      imageUrl: p.image_url,
      lat: p.lat,
      lng: p.lng,
      type: p.type,
      rating: p.rating,
    }));
    res.json({ places: mapped });
  } catch (e) {
    console.error('GET /places error:', e);
    return sendError(res, 500, e.message);
  }
});

app.post('/admin/places', adminRequired, async (req, res) => {
  try {
    const { cityId, name, description = '', imageUrl = '', lat = null, lng = null, type = 'monument', rating = 4.0 } = req.body || {};
    if (!cityId || !name) return sendError(res, 400, 'cityId and name required');
    
    const [cities] = await db.query('SELECT id FROM cities WHERE id = ?', [cityId]);
    if (!cities.length) return sendError(res, 400, 'invalid cityId');
    
    const placeId = uid();
    await db.query(
      'INSERT INTO places (id, city_id, name, description, image_url, lat, lng, type, rating) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [placeId, cityId, name, description, imageUrl, lat, lng, type, rating]
    );
    
    const place = { id: placeId, cityId, name, description, imageUrl, lat, lng, type, rating };
    res.json({ place });
  } catch (e) {
    console.error('POST /admin/places error:', e);
    return sendError(res, 500, e.message);
  }
});

app.put('/admin/places/:id', adminRequired, async (req, res) => {
  try {
    const { cityId, name, description, imageUrl, lat, lng, type, rating } = req.body || {};
    const updates = [];
    const params = [];
    
    if (cityId !== undefined) {
      updates.push('city_id = ?');
      params.push(cityId);
    }
    if (name !== undefined) {
      updates.push('name = ?');
      params.push(name);
    }
    if (description !== undefined) {
      updates.push('description = ?');
      params.push(description);
    }
    if (imageUrl !== undefined) {
      updates.push('image_url = ?');
      params.push(imageUrl);
    }
    if (lat !== undefined) {
      updates.push('lat = ?');
      params.push(lat);
    }
    if (lng !== undefined) {
      updates.push('lng = ?');
      params.push(lng);
    }
    
    if (type !== undefined) {
      updates.push('type = ?');
      params.push(type);
    }
    if (rating !== undefined) {
      updates.push('rating = ?');
      params.push(rating);
    }

    if (updates.length) {
      updates.push('updated_at = NOW()');
      params.push(req.params.id);
      await db.query(`UPDATE places SET ${updates.join(', ')} WHERE id = ?`, params);
    }
    
    const [places] = await db.query('SELECT id, city_id, name, description, image_url, lat, lng FROM places WHERE id = ?', [req.params.id]);
    if (!places.length) return sendError(res, 404, 'Place not found');
    
    const p = places[0];
    const place = { id: p.id, cityId: p.city_id, name: p.name, description: p.description, imageUrl: p.image_url, lat: p.lat, lng: p.lng, type: p.type, rating: p.rating };
    res.json({ place });
  } catch (e) {
    console.error('PUT /admin/places/:id error:', e);
    return sendError(res, 500, e.message);
  }
});
// Après la route PUT existante, ajoute :
app.patch('/admin/places/:id', adminRequired, async (req, res) => {
  try {
    const { cityId, name, description, imageUrl, lat, lng, type, rating } = req.body || {};
    const updates = [];
    const params = [];

    if (cityId     !== undefined) { updates.push('city_id = ?');    params.push(cityId); }
    if (name       !== undefined) { updates.push('name = ?');        params.push(name); }
    if (description!== undefined) { updates.push('description = ?'); params.push(description); }
    if (imageUrl   !== undefined) { updates.push('image_url = ?');   params.push(imageUrl); }
    if (lat        !== undefined) { updates.push('lat = ?');         params.push(lat); }
    if (lng        !== undefined) { updates.push('lng = ?');         params.push(lng); }
    if (type       !== undefined) { updates.push('type = ?');        params.push(type); }
    if (rating     !== undefined) { updates.push('rating = ?');      params.push(rating); }

    if (updates.length) {
      updates.push('updated_at = NOW()');
      params.push(req.params.id);
      await db.query(`UPDATE places SET ${updates.join(', ')} WHERE id = ?`, params);
    }

    const [places] = await db.query(
      'SELECT id, city_id, name, description, image_url, lat, lng, type, rating FROM places WHERE id = ?',
      [req.params.id]
    );
    if (!places.length) return sendError(res, 404, 'Place not found');

    const p = places[0];
    res.json({ place: {
      id: p.id, cityId: p.city_id, name: p.name,
      description: p.description, imageUrl: p.image_url,
      lat: p.lat, lng: p.lng, type: p.type, rating: p.rating,
    }});
  } catch (e) {
    console.error('PATCH /admin/places/:id error:', e);
    return sendError(res, 500, e.message);
  }
});

app.delete('/admin/places/:id', adminRequired, async (req, res) => {
  try {
    await db.query('DELETE FROM places WHERE id = ?', [req.params.id]);
    res.json({ ok: true });
  } catch (e) {
    console.error('DELETE /admin/places/:id error:', e);
    return sendError(res, 500, e.message);
  }
});

app.get('/reviews', async (req, res) => {
  try {
    let query = 'SELECT id, place_id, user_id, user_name, rating, comment, created_at FROM reviews';
    let params = [];
    
    if (req.query.placeId) {
      query += ' WHERE place_id = ?';
      params.push(req.query.placeId);
    }
    
    const [reviews] = await db.query(query + ' ORDER BY created_at DESC', params);
    const mapped = reviews.map(r => ({
      id: r.id,
      placeId: r.place_id,
      userId: r.user_id,
      userName: r.user_name,
      rating: r.rating,
      comment: r.comment,
      createdAt: r.created_at,
    }));
    res.json({ reviews: mapped });
  } catch (e) {
    console.error('GET /reviews error:', e);
    return sendError(res, 500, e.message);
  }
});

app.post('/reviews', authRequired, async (req, res) => {
  try {
    const { placeId, rating, comment } = req.body || {};
    if (!placeId || !rating) return sendError(res, 400, 'placeId and rating required');
    const reviewId = uid();
    await db.query('INSERT INTO reviews (id, place_id, user_id, user_name, rating, comment) VALUES (?, ?, ?, ?, ?, ?)',
      [reviewId, placeId, req.user.id, req.user.name, rating, comment || '']);

    const [rows] = await db.query(
      'SELECT AVG(rating) as avg FROM reviews WHERE place_id = ?', [placeId]
    );
    const avg = parseFloat(rows[0].avg).toFixed(2);
    await db.query('UPDATE places SET rating = ? WHERE id = ?', [avg, placeId]);

    const review = { id: reviewId, placeId, userId: req.user.id, userName: req.user.name, rating, comment, createdAt: now() };
    res.json({ review });
  } catch (e) {
    console.error('POST /reviews error:', e);
  }
});

app.get('/favorites', authRequired, async (req, res) => {
  try {
    const [favs] = await db.query('SELECT place_id FROM favorites WHERE user_id = ?', [req.user.id]);
    const favorites = favs.map(f => f.place_id);
    res.json({ favorites });
  } catch (e) {
    console.error('GET /favorites error:', e);
    return sendError(res, 500, e.message);
  }
});

app.post('/favorites/:placeId', authRequired, async (req, res) => {
  try {
    const { placeId } = req.params;
    
    const [existing] = await db.query('SELECT * FROM favorites WHERE user_id = ? AND place_id = ?', [req.user.id, placeId]);
    
    if (existing.length) {
      await db.query('DELETE FROM favorites WHERE user_id = ? AND place_id = ?', [req.user.id, placeId]);
      res.json({ ok: true, action: 'removed' });
    } else {
      await db.query('INSERT INTO favorites (user_id, place_id) VALUES (?, ?)', [req.user.id, placeId]);
      res.json({ ok: true, action: 'added' });
    }
  } catch (e) {
    console.error('POST /favorites/:placeId error:', e);
    return sendError(res, 500, e.message);
  }
});

app.get('/admin/users', adminRequired, async (req, res) => {
  try {
    const [users] = await db.query('SELECT id, name, email, role, photo_url, email_verified, created_at FROM users');
    const mapped = users.map(u => ({
      id: u.id,
      name: u.name,
      email: u.email,
      role: u.role,
      photoUrl: u.photo_url,
      emailVerified: u.email_verified,
      createdAt: u.created_at,
    }));
    res.json({ users: mapped });
  } catch (e) {
    console.error('GET /admin/users error:', e);
    return sendError(res, 500, e.message);
  }
});

app.patch('/admin/users/:uid/role', adminRequired, async (req, res) => {
  try {
    const { role } = req.body || {};
    if (!role || !['admin', 'visitor'].includes(role)) return sendError(res, 400, 'invalid role');
    
    await db.query('UPDATE users SET role = ? WHERE id = ?', [role, req.params.uid]);
    res.json({ ok: true });
  } catch (e) {
    console.error('PATCH /admin/users/:uid/role error:', e);
    return sendError(res, 500, e.message);
  }
});

app.delete('/admin/users/:uid', adminRequired, async (req, res) => {
  try {
    await db.query('DELETE FROM users WHERE id = ?', [req.params.uid]);
    res.json({ ok: true });
  } catch (e) {
    console.error('DELETE /admin/users/:uid error:', e);
    return sendError(res, 500, e.message);
  }
});

app.get('/admin/stats', adminRequired, async (req, res) => {
  try {
    const [users] = await db.query('SELECT COUNT(*) as count FROM users');
    const [cities] = await db.query('SELECT COUNT(*) as count FROM cities');
    const [places] = await db.query('SELECT COUNT(*) as count FROM places');
    const [reviews] = await db.query('SELECT COUNT(*) as count FROM reviews');
    const [favs] = await db.query('SELECT COUNT(*) as count FROM favorites');
    
    res.json({
      userCount: users[0].count,
      cityCount: cities[0].count,
      placeCount: places[0].count,
      reviewCount: reviews[0].count,
      totalFavorites: favs[0].count,
      favoritesCount: favs[0].count,
    });
  } catch (e) {
    console.error('GET /admin/stats error:', e);
    return sendError(res, 500, e.message);
  }
});

// ═══════════════════════════════════════════════════════════════
//  CHATBOT — Colle ce bloc dans index.js
//  Emplacement : juste AVANT la ligne app.use((req, res) => sendError(res, 404, ...))
// ═══════════════════════════════════════════════════════════════

// 1. En haut du fichier index.js, ajoute cet import (ligne ~5, avec les autres require) :
//    const { getChatResponse } = require('./chat_service');

// 2. Dans package.json, ajoute dans "dependencies" :
//    "@anthropic-ai/sdk": "^0.39.0"
//    puis fais : npm install

// 3. Dans ton fichier .env, ajoute :
//    ANTHROPIC_API_KEY=sk-ant-XXXXXXXXXXXXXXXX

// 4. Colle ce bloc de routes juste avant le handler 404 :

// ── Rate limiter simple en mémoire ───────────────────────────────
const _chatRateMap = new Map();
function chatRateLimiter(req, res, next) {
  const ip = req.ip || req.connection.remoteAddress;
  const now = Date.now();
  const entry = _chatRateMap.get(ip) || { count: 0, start: now };
  if (now - entry.start > 60000) { entry.count = 1; entry.start = now; }
  else entry.count++;
  _chatRateMap.set(ip, entry);
  if (entry.count > 30) return sendError(res, 429, 'Trop de requêtes. Attendez 1 minute.');
  next();
}

// ── GET /chat/health ─────────────────────────────────────────────
app.get('/chat/health', (req, res) => {
  res.json({
    ok: true,
    aiEnabled: !!process.env.GEMINI_API_KEY,
    timestamp: new Date().toISOString(),
  });
});

// ── POST /chat ───────────────────────────────────────────────────
app.post('/chat', chatRateLimiter, async (req, res) => {
  try {
    const { message, history = [], useAI = true } = req.body || {};

    if (!message || typeof message !== 'string' || !message.trim()) {
      return sendError(res, 400, 'Le champ "message" est requis.');
    }
    if (message.trim().length > 500) {
      return sendError(res, 400, 'Message trop long (500 caractères max).');
    }

    const result = await getChatResponse(message.trim(), history, useAI);

    return res.json({
      success: true,
      reply: result.reply,
      mode: result.mode, // 'ai' | 'local' | 'local_fallback'
    });
  } catch (error) {
    console.error('POST /chat error:', error);
    return sendError(res, 500, 'Erreur serveur. Veuillez réessayer.');
  }
});

app.use((req, res) => sendError(res, 404, 'Route not found'));

async function startServer() {
  try {
    initDb();
    app.listen(PORT, () => {
      console.log(`Express API listening on http://localhost:${PORT}`);
      console.log(`Connected to MySQL: ${DB_HOST}/${DB_NAME}`);
    });
  } catch (e) {
    console.error('Failed to start server:', e);
    process.exit(1);
  }
}

startServer();
