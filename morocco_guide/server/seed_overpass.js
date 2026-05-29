require('dotenv').config({ path: require('node:path').join(__dirname, '.env') });
const mysql = require('mysql2/promise');
const axios = require('axios');

const DB_HOST = process.env.DB_HOST || 'localhost';
const DB_USER = process.env.DB_USER || 'root';
const DB_PASS = process.env.DB_PASS || '';
const DB_NAME = process.env.DB_NAME || 'morocco_guide';
const DB_PORT = Number(process.env.DB_PORT || 3306);

const CITIES = [
  { id: 'city-001', name: 'Marrakech',   region: 'Marrakech-Safi',            lat: 31.6295, lng: -7.9811 },
  { id: 'city-002', name: 'Chefchaouen', region: 'Tanger-Tétouan-Al Hoceïma', lat: 35.1688, lng: -5.2636 },
  { id: 'city-003', name: 'Fès',         region: 'Fès-Meknès',                lat: 34.0181, lng: -5.0078 },
  { id: 'city-004', name: 'Casablanca',  region: 'Casablanca-Settat',         lat: 33.5731, lng: -7.5898 },
  { id: 'city-005', name: 'Rabat',       region: 'Rabat-Salé-Kénitra',        lat: 34.0209, lng: -6.8417 },
  { id: 'city-006', name: 'Tanger',      region: 'Tanger-Tétouan-Al Hoceïma', lat: 35.7595, lng: -5.8340 },
  { id: 'city-007', name: 'Agadir',      region: 'Souss-Massa',               lat: 30.4278, lng: -9.5981 },
  { id: 'city-008', name: 'Essaouira',   region: 'Marrakech-Safi',            lat: 31.5085, lng: -9.7595 },
  { id: 'city-009', name: 'Meknès',      region: 'Fès-Meknès',                lat: 33.8935, lng: -5.5473 },
  { id: 'city-010', name: 'Ouarzazate',  region: 'Drâa-Tafilalet',            lat: 30.9335, lng: -6.9370 },
];

const PLACE_TYPES = [
  // ── déjà présents ──────────────────────────────────────────────
  { label: 'mall',      query: 'centre commercial'  },
  { label: 'salon',     query: 'salon coiffure'     },
  { label: 'guichet',   query: 'banque'             },
  { label: 'gym',       query: 'salle sport'        },
  { label: 'terrain',   query: 'terrain sport'      },
  { label: 'musee',     query: 'musée'              },
  { label: 'bar',       query: 'bar'                },
  { label: 'disco',     query: 'nightclub'          },
  { label: 'mosquee',   query: 'mosquée'            },
  { label: 'hopital',   query: 'hôpital'            },
  { label: 'pharmacie', query: 'pharmacie'          },
  { label: 'police',    query: 'commissariat'       },
  // ── nouveaux ───────────────────────────────────────────────────
  { label: 'monument',  query: 'monument historique' },
  { label: 'restaurant',query: 'restaurant'          },
  { label: 'hotel',     query: 'hôtel'               },
  { label: 'cafe',      query: 'café'                },
  { label: 'activite',  query: 'activité touristique' },
];

function findCityId(lat, lng) {
  let closest = null;
  let minDist = Infinity;
  for (const city of CITIES) {
    const dist = Math.sqrt((lat - city.lat) ** 2 + (lng - city.lng) ** 2);
    if (dist < minDist) { minDist = dist; closest = city; }
  }
  return closest;
}

async function fetchNominatim(query, cityName) {
  try {
    const res = await axios.get('https://nominatim.openstreetmap.org/search', {
      params: {
        q: `${query} ${cityName}`,
        format: 'json',
        limit: 20,
        countrycodes: 'ma',
        addressdetails: 1,
      },
      headers: {
        'User-Agent': 'MoroccoGuideApp/1.0',
        'Accept-Language': 'fr',
      },
      timeout: 15000,
    });
    return res.data || [];
  } catch (e) {
    console.log(`    Erreur réseau: ${e.message}`);
    return [];
  }
}

async function main() {
  const db = await mysql.createPool({
    host: DB_HOST, user: DB_USER, password: DB_PASS,
    database: DB_NAME, port: DB_PORT, connectionLimit: 5,
  });

  let total = 0;
  const seen = new Set();

  for (const city of CITIES) {
    console.log(`\n=== ${city.name} ===`);

    // Vérifier/insérer la ville
    const [cityCheck] = await db.execute('SELECT id FROM cities WHERE id = ?', [city.id]);
    if (cityCheck.length === 0) {
      await db.execute(
        `INSERT IGNORE INTO cities (id, name, description, image_url, region, lat, lng)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [city.id, city.name, '', '', city.region, city.lat, city.lng]
      );
      console.log(`  + Ville ajoutée: ${city.name}`);
    }

    for (const { label, query } of PLACE_TYPES) {
      console.log(`  Fetch: ${label} (${query})...`);

      const results = await fetchNominatim(query, city.name);
      let count = 0;

      for (const el of results) {
        const lat = parseFloat(el.lat);
        const lng = parseFloat(el.lon);
        const name = el.display_name?.split(',')[0]?.trim();

        if (!name || !lat || !lng) continue;

        const key = `${name}-${lat.toFixed(4)}-${lng.toFixed(4)}`;
        if (seen.has(key)) continue;
        seen.add(key);

        const nearestCity = findCityId(lat, lng);
        if (!nearestCity) continue;

        const id = `nom-${label}-${el.place_id}`;

        try {
          await db.execute(
            `INSERT INTO places (id, city_id, name, description, image_url, lat, lng, type, rating)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE
               name = VALUES(name), lat = VALUES(lat), lng = VALUES(lng),
               type = VALUES(type), updated_at = NOW()`,
            [id, nearestCity.id, name, '', '', lat, lng, label, 0.0]
          );
          total++;
          count++;
        } catch (e) {
          console.error(`    Erreur DB: ${e.message}`);
        }
      }

      console.log(`    → ${count} lieux insérés`);
      // Pause obligatoire — Nominatim limite à 1 req/seconde
      await new Promise(r => setTimeout(r, 1100));
    }
  }

  const [countRow] = await db.execute('SELECT COUNT(*) AS c FROM places');
  console.log(`\nTerminé! ${total} lieux ajoutés/mis à jour. Total en base: ${countRow[0].c}`);
  await db.end();
}

main().catch(e => { console.error(e); process.exit(1); });