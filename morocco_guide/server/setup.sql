-- Créer la base de données Morocco Guide
CREATE DATABASE IF NOT EXISTS morocco_guide DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE morocco_guide;

-- Table des utilisateurs
CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  role ENUM('admin', 'visitor') DEFAULT 'visitor',
  photo_url VARCHAR(500),
  email_verified BOOLEAN DEFAULT FALSE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des sessions
CREATE TABLE IF NOT EXISTS sessions (
  token VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des villes
CREATE TABLE IF NOT EXISTS cities (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  image_url VARCHAR(500),
  region VARCHAR(255),
  lat DECIMAL(10, 8),
  lng DECIMAL(11, 8),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des lieux (places)
CREATE TABLE IF NOT EXISTS places (
  id VARCHAR(36) PRIMARY KEY,
  city_id VARCHAR(36) NOT NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  image_url VARCHAR(500),
  lat DECIMAL(10, 8),
  lng DECIMAL(11, 8),
  type VARCHAR(50),
  rating DECIMAL(3, 1) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des avis (reviews)
CREATE TABLE IF NOT EXISTS reviews (
  id VARCHAR(36) PRIMARY KEY,
  place_id VARCHAR(36) NOT NULL,
  user_id VARCHAR(36) NOT NULL,
  user_name VARCHAR(255),
  rating INT CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (place_id) REFERENCES places(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des favoris
CREATE TABLE IF NOT EXISTS favorites (
  user_id VARCHAR(36) NOT NULL,
  place_id VARCHAR(36) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, place_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (place_id) REFERENCES places(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insérer les données de démo
-- Comptes de test
INSERT IGNORE INTO users (id, name, email, role, email_verified, password_hash) VALUES
('admin-id-001', 'Admin Morocco Guide', 'admin@morocco.guide', 'admin', TRUE, '96a990bdb8ba9541f41d4ebca8f73fb2:afb2062b171741b09775dead99a23298e74114c78fc9880b84e9db5d6a2676ab7e2942fae35d8b269cbab80abcc39aabf60a18cc9a905ea4db94b859e058f87b'),
('user-id-001', 'Salma', 'salma@gmail.com', 'visitor', TRUE, 'e1b6aac8e3dab5f384e1bd6d8ccd7a6f:fbc267a679c071597fa7a150cbedae9beaca2eb64b6f6949401119027fb9a9b3465c627b325369932f37dbacd22555a5ef5a4b7654e4c078f7952166e9e4975d');

-- Villes
INSERT IGNORE INTO cities (id, name, description, image_url, region, lat, lng) VALUES
('city-001', 'Marrakech', 'La ville rouge et ses souks animés.', 'https://picsum.photos/seed/marrakech/1200/800', 'Marrakech-Safi', 31.6295, -7.9811),
('city-002', 'Chefchaouen', 'La perle bleue du nord du Maroc.', 'https://picsum.photos/seed/chefchaouen/1200/800', 'Tanger-Tétouan-Al Hoceïma', 35.1688, -5.2636),
('city-003', 'Fès', 'Ville impériale connue pour sa médina historique.', 'https://picsum.photos/seed/fes/1200/800', 'Fès-Meknès', 34.0331, -5.0003),
('city-004', 'Casablanca', 'Le cœur économique du Maroc, entre modernité et océan.', 'https://picsum.photos/seed/casablanca/1200/800', 'Casablanca-Settat', 33.5731, -7.5898);

-- Lieux
INSERT IGNORE INTO places (id, city_id, name, description, image_url, lat, lng, type, rating) VALUES
('place-001', 'city-001', 'Jemaa el-Fna', 'Place emblématique de Marrakech, pleine de vie jour et nuit.', 'https://picsum.photos/seed/jemaa/1200/800', 31.6258, -7.9892, 'monument', 4.7),
('place-002', 'city-001', 'Jardin Majorelle', 'Jardin botanique et musée, très apprécié des visiteurs.', 'https://picsum.photos/seed/majorelle/1200/800', 31.6418, -8.0029, 'activite', 4.8),
('place-003', 'city-002', 'Kasbah de Chefchaouen', 'Forteresse historique au cœur de la médina bleue.', 'https://picsum.photos/seed/chefchaouen-kasbah/1200/800', 35.1684, -5.263, 'monument', 4.6);

-- Avis
INSERT IGNORE INTO reviews (id, place_id, user_id, user_name, rating, comment) VALUES
('review-001', 'place-001', 'user-id-001', 'Salma', 5, 'Ambiance incroyable, à voir absolument.');

-- Favoris
INSERT IGNORE INTO favorites (user_id, place_id) VALUES
('user-id-001', 'place-001'),
('user-id-001', 'place-002');

-- Index pour améliorer les performances
CREATE INDEX idx_sessions_user_id ON sessions(user_id);
CREATE INDEX idx_places_city_id ON places(city_id);
CREATE INDEX idx_reviews_place_id ON reviews(place_id);
CREATE INDEX idx_reviews_user_id ON reviews(user_id);
CREATE INDEX idx_favorites_user_id ON favorites(user_id);
CREATE INDEX idx_favorites_place_id ON favorites(place_id);
