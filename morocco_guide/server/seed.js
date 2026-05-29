require('dotenv').config({ path: require('node:path').join(__dirname, '.env') });
const mysql = require('mysql2/promise');
const crypto = require('node:crypto');
const path = require('node:path');

const DB_HOST = process.env.DB_HOST || 'localhost';
const DB_USER = process.env.DB_USER || 'root';
const DB_PASS = process.env.DB_PASS || '';
const DB_NAME = process.env.DB_NAME || 'morocco_guide';
const DB_PORT = Number(process.env.DB_PORT || 3306);

function now() {
  return new Date().toISOString().slice(0, 19).replace('T', ' ');
}

function hashPassword(password, salt = crypto.randomBytes(16).toString('hex')) {
  const hash = crypto.pbkdf2Sync(String(password), salt, 120000, 64, 'sha256').toString('hex');
  return `${salt}:${hash}`;
}

async function upsertUser(db, user) {
  await db.execute(
    `INSERT INTO users (id, name, email, role, photo_url, email_verified, password_hash)
     VALUES (?, ?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE
       name = VALUES(name),
       email = VALUES(email),
       role = VALUES(role),
       photo_url = VALUES(photo_url),
       email_verified = VALUES(email_verified),
       password_hash = VALUES(password_hash),
       updated_at = NOW()`,
    [user.id, user.name, user.email, user.role, user.photoUrl || '', user.emailVerified ? 1 : 0, user.passwordHash],
  );
}

async function upsertCity(db, city) {
  await db.execute(
    `INSERT INTO cities (id, name, description, image_url, region, lat, lng)
     VALUES (?, ?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE
       name = VALUES(name),
       description = VALUES(description),
       image_url = VALUES(image_url),
       region = VALUES(region),
       lat = VALUES(lat),
       lng = VALUES(lng),
       updated_at = NOW()`,
    [city.id, city.name, city.description, city.imageUrl, city.region, city.lat, city.lng],
  );
}

async function upsertPlace(db, place) {
  await db.execute(
    `INSERT INTO places (id, city_id, name, description, image_url, lat, lng, type, rating)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE
       city_id = VALUES(city_id),
       name = VALUES(name),
       description = VALUES(description),
       image_url = VALUES(image_url),
       lat = VALUES(lat),
       lng = VALUES(lng),
       type = VALUES(type),
       rating = VALUES(rating),
       updated_at = NOW()`,
    [place.id, place.cityId, place.name, place.description, place.imageUrl, place.lat, place.lng, place.type, place.rating],
  );
}

async function main() {
  const db = await mysql.createPool({
    host: DB_HOST,
    user: DB_USER,
    password: DB_PASS,
    database: DB_NAME,
    port: DB_PORT,
    waitForConnections: true,
    connectionLimit: 5,
    queueLimit: 0,
  });

  const seededAt = now();
  const admin = {
    id: 'admin-id-001',
    name: 'Admin Morocco Guide',
    email: 'admin@morocco.guide',
    role: 'admin',
    photoUrl: '',
    emailVerified: true,
    passwordHash: hashPassword('Admin123!'),
  };
  const visitor = {
    id: 'user-id-001',
    name: 'Salma',
    email: 'salma@gmail.com',
    role: 'visitor',
    photoUrl: '',
    emailVerified: true,
    passwordHash: hashPassword('User123!'),
  };

  const cities = [
    { id: 'city-001', name: 'Marrakech', region: 'Marrakech-Safi', description: 'La ville rouge, ancienne capitale impériale et joyau du Maroc.', imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=1200', lat: 31.6295, lng: -7.9811 },
    { id: 'city-002', name: 'Chefchaouen', region: 'Tanger-Tétouan-Al Hoceïma', description: 'La ville bleue nichée dans le Rif.', imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=1200', lat: 35.1688, lng: -5.2636 },
    { id: 'city-003', name: 'Fès', region: 'Fès-Meknès', description: 'Capitale spirituelle et médina historique classée UNESCO.', imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=1200', lat: 34.0181, lng: -5.0078 },
    { id: 'city-004', name: 'Casablanca', region: 'Casablanca-Settat', description: 'Le cœur économique du Maroc entre modernité et océan.', imageUrl: 'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=1200', lat: 33.5731, lng: -7.5898 },
    { id: 'city-005', name: 'Rabat', region: 'Rabat-Salé-Kénitra', description: 'Capitale du Royaume, entre histoire et modernité.', imageUrl: 'https://images.unsplash.com/photo-1544986581-efac024faf62?w=1200', lat: 34.0209, lng: -6.8417 },
    { id: 'city-006', name: 'Tanger', region: 'Tanger-Tétouan-Al Hoceïma', description: 'Ville du détroit, carrefour entre l’Europe et l’Afrique.', imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=1200', lat: 35.7595, lng: -5.8340 },
    { id: 'city-007', name: 'Agadir', region: 'Souss-Massa', description: 'Station balnéaire réputée pour sa plage et son climat doux.', imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=1200', lat: 30.4278, lng: -9.5981 },
    { id: 'city-008', name: 'Essaouira', region: 'Marrakech-Safi', description: 'Ville portuaire classée UNESCO, artistique et ventée.', imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=1200', lat: 31.5085, lng: -9.7595 },
    { id: 'city-009', name: 'Meknès', region: 'Fès-Meknès', description: 'Ville impériale au riche patrimoine.', imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=1200', lat: 33.8935, lng: -5.5473 },
    { id: 'city-010', name: 'Ouarzazate', region: 'Drâa-Tafilalet', description: 'Porte du désert et capitale du cinéma.', imageUrl: 'https://images.unsplash.com/photo-1585518419759-7fe2e0fbf8a6?w=1200', lat: 30.9335, lng: -6.9370 },
    { id: 'city-011', name: 'Merzouga', region: 'Drâa-Tafilalet', description: 'Aux portes de l’Erg Chebbi et du grand désert.', imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=1200', lat: 31.0994, lng: -4.0127 },
    { id: 'city-012', name: 'Ifrane', region: 'Fès-Meknès', description: 'La Suisse marocaine, verte et rafraîchissante.', imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=1200', lat: 33.5333, lng: -5.1100 },
    { id: 'city-013', name: 'Tétouan', region: 'Tanger-Tétouan-Al Hoceïma', description: 'Ville andalouse à la médina classée UNESCO.', imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=1200', lat: 35.5889, lng: -5.3626 },
    { id: 'city-014', name: 'Asilah', region: 'Tanger-Tétouan-Al Hoceïma', description: 'Médina blanche, remparts et fresques murales.', imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=1200', lat: 35.4650, lng: -6.0340 },
    { id: 'city-015', name: 'El Jadida', region: 'Casablanca-Settat', description: 'La cité portugaise face à l’Atlantique.', imageUrl: 'https://images.unsplash.com/photo-1505761671935-60b3a7427bad?w=1200', lat: 33.2540, lng: -8.5060 },
    { id: 'city-016', name: 'Oujda', region: 'L’Oriental', description: 'Grande ville de l’Oriental à l’ambiance commerçante.', imageUrl: 'https://images.unsplash.com/photo-1518684079-3c830dcef090?w=1200', lat: 34.6814, lng: -1.9086 },
    { id: 'city-017', name: 'Laâyoune', region: 'Laâyoune-Sakia El Hamra', description: 'Capitale du Sud marocain, ouverte sur l’Atlantique.', imageUrl: 'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?w=1200', lat: 27.1536, lng: -13.2033 },
    { id: 'city-018', name: 'Dakhla', region: 'Dakhla-Oued Ed-Dahab', description: 'Lagune, vent et paysages sahariens grandioses.', imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200', lat: 23.7375, lng: -15.9070 },
  ];

  const places = [
    { id: 'place-001', cityId: 'city-001', name: 'Mosquée Koutoubia', type: 'monument', description: 'Grand symbole de Marrakech et chef-d’œuvre almohade.', imageUrl: 'https://images.unsplash.com/photo-1577538928305-3807c3993047?w=1200', lat: 31.6240, lng: -7.9900, rating: 4.8 },
    { id: 'place-002', cityId: 'city-001', name: 'Jemaa el-Fna', type: 'monument', description: 'Place mythique animée jour et nuit.', imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=1200', lat: 31.6259, lng: -8.0019, rating: 4.9 },
    { id: 'place-003', cityId: 'city-001', name: 'Jardin Majorelle', type: 'activite', description: 'Jardin botanique et musée iconique.', imageUrl: 'https://images.unsplash.com/photo-1585518419759-7fe2e0fbf8a6?w=1200', lat: 31.6417, lng: -8.0033, rating: 4.7 },
    { id: 'place-004', cityId: 'city-001', name: 'Palais Bahia', type: 'monument', description: 'Palais du XIXe siècle richement décoré.', imageUrl: 'https://images.unsplash.com/photo-1561625116-5f8675632053?w=1200', lat: 31.6212, lng: -7.9836, rating: 4.6 },
    { id: 'place-005', cityId: 'city-003', name: 'Medersa Bou Inania', type: 'monument', description: 'Chef-d’œuvre mérinide au cœur de Fès.', imageUrl: 'https://images.unsplash.com/photo-1597211684565-dca64d72bdfe?w=1200', lat: 34.0647, lng: -4.9783, rating: 4.7 },
    { id: 'place-006', cityId: 'city-003', name: 'Université Al Quaraouiyine', type: 'monument', description: 'L’une des plus anciennes universités du monde.', imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=1200', lat: 34.0634, lng: -4.9764, rating: 4.6 },
    { id: 'place-007', cityId: 'city-003', name: 'Dar Roumana', type: 'restaurant', description: 'Cuisine raffinée dans un riad élégant.', imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=1200', lat: 34.0649, lng: -4.9792, rating: 4.5 },
    { id: 'place-008', cityId: 'city-003', name: 'Café Clock Fès', type: 'cafe', description: 'Café culturel populaire avec terrasse.', imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=1200', lat: 34.0671, lng: -4.9779, rating: 4.4 },
    { id: 'place-009', cityId: 'city-002', name: 'Place Uta el-Hammam', type: 'monument', description: 'Place centrale de la médina bleue.', imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=1200', lat: 35.1693, lng: -5.2678, rating: 4.6 },
    { id: 'place-010', cityId: 'city-002', name: 'Kasbah de Chefchaouen', type: 'monument', description: 'Forteresse historique au cœur de la ville.', imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=1200', lat: 35.1689, lng: -5.2632, rating: 4.5 },
    { id: 'place-011', cityId: 'city-002', name: 'Café Aladdin', type: 'cafe', description: 'Vue panoramique et ambiance détendue.', imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=1200', lat: 35.1699, lng: -5.2675, rating: 4.4 },
    { id: 'place-012', cityId: 'city-002', name: 'Ras El Maa', type: 'activite', description: 'Source d’eau et balade fraîche près de la médina.', imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=1200', lat: 35.1678, lng: -5.2642, rating: 4.6 },
    { id: 'place-013', cityId: 'city-004', name: 'Mosquée Hassan II', type: 'monument', description: 'La plus grande mosquée d’Afrique.', imageUrl: 'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=1200', lat: 33.6086, lng: -7.6325, rating: 4.9 },
    { id: 'place-014', cityId: 'city-004', name: 'Rick\'s Café', type: 'restaurant', description: 'Adresse iconique inspirée du film Casablanca.', imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=1200', lat: 33.6067, lng: -7.6214, rating: 4.4 },
    { id: 'place-015', cityId: 'city-004', name: 'Ancienne Médina', type: 'monument', description: 'Quartier historique avec ruelles et souks.', imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=1200', lat: 33.5986, lng: -7.6188, rating: 4.3 },
    { id: 'place-016', cityId: 'city-004', name: 'Morocco Mall', type: 'activite', description: 'Grand centre commercial face à l’océan.', imageUrl: 'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?w=1200', lat: 33.6102, lng: -7.9781, rating: 4.2 },
    { id: 'place-017', cityId: 'city-005', name: 'Tour Hassan', type: 'monument', description: 'Minaret emblématique de Rabat.', imageUrl: 'https://images.unsplash.com/photo-1544986581-efac024faf62?w=1200', lat: 34.0208, lng: -6.8346, rating: 4.7 },
    { id: 'place-018', cityId: 'city-005', name: 'Kasbah des Oudayas', type: 'monument', description: 'Kasbah blanche avec vue sur l’Atlantique.', imageUrl: 'https://images.unsplash.com/photo-1505761671935-60b3a7427bad?w=1200', lat: 34.0235, lng: -6.8334, rating: 4.8 },
    { id: 'place-019', cityId: 'city-005', name: 'Mausolée Mohammed V', type: 'monument', description: 'Site royal et architecturalement remarquable.', imageUrl: 'https://images.unsplash.com/photo-1544986581-efac024faf62?w=1200', lat: 34.0206, lng: -6.8240, rating: 4.7 },
    { id: 'place-020', cityId: 'city-006', name: 'Kasbah de Tanger', type: 'monument', description: 'Vue imprenable sur le détroit de Gibraltar.', imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=1200', lat: 35.7905, lng: -5.8139, rating: 4.6 },
    { id: 'place-021', cityId: 'city-006', name: 'Cap Spartel', type: 'activite', description: 'Point de rencontre entre mer et Atlantique.', imageUrl: 'https://images.unsplash.com/photo-1493246507139-91e8fad9978e?w=1200', lat: 35.7805, lng: -5.9310, rating: 4.7 },
    { id: 'place-022', cityId: 'city-006', name: 'Grottes d’Hercule', type: 'activite', description: 'Site naturel légendaire au bord de l’océan.', imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200', lat: 35.7632, lng: -5.9334, rating: 4.6 },
    { id: 'place-023', cityId: 'city-007', name: 'Plage d’Agadir', type: 'activite', description: 'Grande plage urbaine ensoleillée.', imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200', lat: 30.4202, lng: -9.5987, rating: 4.7 },
    { id: 'place-024', cityId: 'city-007', name: 'Kasbah d’Agadir Oufella', type: 'monument', description: 'Ruines historiques avec vue panoramique.', imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=1200', lat: 30.4269, lng: -9.5901, rating: 4.4 },
    { id: 'place-025', cityId: 'city-007', name: 'Marina d’Agadir', type: 'restaurant', description: 'Promenade moderne avec cafés et restaurants.', imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=1200', lat: 30.4144, lng: -9.6062, rating: 4.5 },
    { id: 'place-026', cityId: 'city-008', name: 'Skala de la Ville', type: 'monument', description: 'Remparts et canons face à l’océan.', imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=1200', lat: 31.5150, lng: -9.7680, rating: 4.6 },
    { id: 'place-027', cityId: 'city-008', name: 'Port d’Essaouira', type: 'activite', description: 'Port de pêche coloré et vivant.', imageUrl: 'https://images.unsplash.com/photo-1493246507139-91e8fad9978e?w=1200', lat: 31.5115, lng: -9.7702, rating: 4.5 },
    { id: 'place-028', cityId: 'city-008', name: 'Médina d’Essaouira', type: 'monument', description: 'Centre historique aux ruelles blanches et bleues.', imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=1200', lat: 31.5128, lng: -9.7714, rating: 4.7 },
    { id: 'place-029', cityId: 'city-009', name: 'Bab Mansour', type: 'monument', description: 'Porte monumentale emblématique de Meknès.', imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=1200', lat: 33.8954, lng: -5.5598, rating: 4.8 },
    { id: 'place-030', cityId: 'city-009', name: 'Heri es-Souani', type: 'monument', description: 'Anciennes greniers royaux impressionnants.', imageUrl: 'https://images.unsplash.com/photo-1544986581-efac024faf62?w=1200', lat: 33.8952, lng: -5.5632, rating: 4.6 },
    { id: 'place-031', cityId: 'city-009', name: 'Mausolée Moulay Ismaïl', type: 'monument', description: 'Lieu historique et spirituel de la ville.', imageUrl: 'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=1200', lat: 33.8938, lng: -5.5539, rating: 4.5 },
    { id: 'place-032', cityId: 'city-010', name: 'Kasbah Taourirt', type: 'monument', description: 'Kasbah saharienne classée et très photogénique.', imageUrl: 'https://images.unsplash.com/photo-1585518419759-7fe2e0fbf8a6?w=1200', lat: 30.9301, lng: -6.9258, rating: 4.7 },
    { id: 'place-033', cityId: 'city-010', name: 'Atlas Studios', type: 'activite', description: 'Studios de cinéma utilisés dans de nombreux films.', imageUrl: 'https://images.unsplash.com/photo-1493246507139-91e8fad9978e?w=1200', lat: 30.9325, lng: -6.9071, rating: 4.4 },
    { id: 'place-034', cityId: 'city-011', name: 'Erg Chebbi', type: 'activite', description: 'Dunes spectaculaires aux portes du désert.', imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=1200', lat: 31.0830, lng: -4.0150, rating: 4.9 },
    { id: 'place-035', cityId: 'city-011', name: 'Village de Khamlia', type: 'activite', description: 'Culture gnawa et ambiance saharienne.', imageUrl: 'https://images.unsplash.com/photo-1518684079-3c830dcef090?w=1200', lat: 31.1031, lng: -4.0037, rating: 4.5 },
    { id: 'place-036', cityId: 'city-012', name: 'Cèdre Gouraud', type: 'activite', description: 'Forêt de cèdres et singes magots.', imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=1200', lat: 33.5833, lng: -5.1211, rating: 4.6 },
    { id: 'place-037', cityId: 'city-012', name: 'Lac Dayet Aoua', type: 'activite', description: 'Lac paisible proche d’Ifrane.', imageUrl: 'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?w=1200', lat: 33.5240, lng: -5.0932, rating: 4.4 },
    { id: 'place-038', cityId: 'city-013', name: 'Médina de Tétouan', type: 'monument', description: 'Médina andalouse classée UNESCO.', imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=1200', lat: 35.5747, lng: -5.3746, rating: 4.7 },
    { id: 'place-039', cityId: 'city-013', name: 'Martil', type: 'activite', description: 'Plage et promenade tout près de Tétouan.', imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200', lat: 35.6160, lng: -5.2797, rating: 4.3 },
    { id: 'place-040', cityId: 'city-014', name: 'Médina d’Asilah', type: 'monument', description: 'Vieille ville blanche décorée de fresques.', imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=1200', lat: 35.4640, lng: -6.0350, rating: 4.6 },
    { id: 'place-041', cityId: 'city-014', name: 'Ruelles et remparts d’Asilah', type: 'activite', description: 'Promenade paisible le long des remparts.', imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=1200', lat: 35.4632, lng: -6.0330, rating: 4.4 },
    { id: 'place-042', cityId: 'city-015', name: 'Citerne Portugaise', type: 'monument', description: 'Site historique emblématique d’El Jadida.', imageUrl: 'https://images.unsplash.com/photo-1505761671935-60b3a7427bad?w=1200', lat: 33.2562, lng: -8.5063, rating: 4.7 },
    { id: 'place-043', cityId: 'city-015', name: 'Cité portugaise', type: 'monument', description: 'Quartier historique fortifié face à l’océan.', imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=1200', lat: 33.2549, lng: -8.5082, rating: 4.6 },
    { id: 'place-044', cityId: 'city-016', name: 'Médina d’Oujda', type: 'monument', description: 'Centre historique commerçant de la ville.', imageUrl: 'https://images.unsplash.com/photo-1518684079-3c830dcef090?w=1200', lat: 34.6840, lng: -1.9098, rating: 4.3 },
    { id: 'place-045', cityId: 'city-016', name: 'Parc Lalla Aïcha', type: 'activite', description: 'Grand parc apprécié pour les balades.', imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=1200', lat: 34.6884, lng: -1.9195, rating: 4.2 },
    { id: 'place-046', cityId: 'city-017', name: 'Corniche de Laâyoune', type: 'activite', description: 'Promenade face à l’Atlantique dans le Sud.', imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200', lat: 27.1520, lng: -13.2060, rating: 4.2 },
    { id: 'place-047', cityId: 'city-017', name: 'Place Mechouar', type: 'monument', description: 'Place centrale animée de Laâyoune.', imageUrl: 'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?w=1200', lat: 27.1539, lng: -13.2039, rating: 4.1 },
    { id: 'place-048', cityId: 'city-018', name: 'Lagune de Dakhla', type: 'activite', description: 'Spot magique pour sports nautiques et détente.', imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200', lat: 23.7480, lng: -15.9350, rating: 4.9 },
    { id: 'place-049', cityId: 'city-018', name: 'Dune Blanche', type: 'activite', description: 'Paysage saharien unique au bord de la lagune.', imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=1200', lat: 23.7830, lng: -15.9820, rating: 4.8 },
  ];

  for (const user of [admin, visitor]) {
    await upsertUser(db, user);
  }

  for (const city of cities) {
    await upsertCity(db, city);
  }

  for (const place of places) {
    await upsertPlace(db, place);
  }

  await db.execute('DELETE FROM reviews WHERE id = ?', ['review-seed-001']);
  await db.execute('DELETE FROM favorites WHERE user_id = ? AND place_id IN (?, ?)', ['user-id-001', 'place-001', 'place-003']);

  await db.execute(
    `INSERT INTO reviews (id, place_id, user_id, user_name, rating, comment)
     VALUES (?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE
       place_id = VALUES(place_id),
       user_id = VALUES(user_id),
       user_name = VALUES(user_name),
       rating = VALUES(rating),
       comment = VALUES(comment)`,
    ['review-seed-001', 'place-001', 'user-id-001', 'Salma', 5, 'Ambiance incroyable, à voir absolument.'],
  );

  await db.execute(
    `INSERT IGNORE INTO favorites (user_id, place_id) VALUES (?, ?), (?, ?)`,
    ['user-id-001', 'place-001', 'user-id-001', 'place-003'],
  );

  const [cityCount] = await db.execute('SELECT COUNT(*) AS count FROM cities');
  const [placeCount] = await db.execute('SELECT COUNT(*) AS count FROM places');
  console.log(`Seed complete: ${cityCount[0].count} cities, ${placeCount[0].count} places.`);
  console.log('Admin login: admin@morocco.guide / Admin123!');
  console.log('User login: salma@gmail.com / User123!');
  console.log('Seed timestamp:', seededAt);
  await db.end();
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
