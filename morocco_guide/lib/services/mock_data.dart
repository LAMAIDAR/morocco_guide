import '../models/city.dart';
import '../models/place.dart';

class MockData {

  static const cities = <City>[

    City(
      id: 'marrakech',
      name: 'Marrakech',
      region: 'Marrakech-Safi',
      description: 'La ville rouge, ancienne capitale impériale '
          'et joyau du Maroc avec sa médina millénaire.',
      imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=800',
      lat: 31.6295, lng: -7.9811,
      placesCount: 12,
    ),

    City(
      id: 'fes',
      name: 'Fès',
      region: 'Fès-Meknès',
      description: 'La capitale spirituelle du Maroc, '
          'abritant la plus ancienne université du monde.',
      imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=800',
      lat: 34.0181, lng: -5.0078,
      placesCount: 8,
    ),

    City(
      id: 'chefchaouen',
      name: 'Chefchaouen',
      region: 'Tanger-Tétouan-Al Hoceïma',
      description: 'La ville bleue nichée dans le Rif, '
          'connue pour ses ruelles bleues envoûtantes.',
      imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=800',
      lat: 35.1688, lng: -5.2636,
      placesCount: 6,
    ),

    City(
      id: 'casablanca',
      name: 'Casablanca',
      region: 'Casablanca-Settat',
      description: 'La capitale économique du Maroc, '
          'ville moderne avec la majestueuse Mosquée Hassan II.',
      imageUrl: 'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=800',
      lat: 33.5731, lng: -7.5898,
      placesCount: 7,
    ),

    City(
      id: 'rabat',
      name: 'Rabat',
      region: 'Rabat-Salé-Kénitra',
      description: 'Capitale du Maroc, entre histoire et modernité. '
          'À découvrir : la Tour Hassan, le Mausolée Mohammed V et la Kasbah des Oudayas.',
      imageUrl: 'https://images.unsplash.com/photo-1544986581-efac024faf62?w=800',
      lat: 34.0209,
      lng: -6.8417,
      placesCount: 9,
    ),

    City(
      id: 'tanger',
      name: 'Tanger',
      region: 'Tanger-Tétouan-Al Hoceïma',
      description: 'Ville du détroit, carrefour entre Europe et Afrique. '
          'Ambiance unique, médina, cafés mythiques et vues sur l’océan.',
      imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800',
      lat: 35.7595,
      lng: -5.8340,
      placesCount: 8,
    ),

    City(
      id: 'agadir',
      name: 'Agadir',
      region: 'Souss-Massa',
      description: 'Station balnéaire réputée pour sa plage, son climat doux '
          'et sa promenade en bord de mer.',
      imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=800',
      lat: 30.4278,
      lng: -9.5981,
      placesCount: 8,
    ),

    City(
      id: 'essaouira',
      name: 'Essaouira',
      region: 'Marrakech-Safi',
      description: 'Ville portuaire classée UNESCO, connue pour sa médina, '
          'ses remparts, et son ambiance artistique.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 31.5085,
      lng: -9.7595,
      placesCount: 8,
    ),

    City(
      id: 'meknes',
      name: 'Meknès',
      region: 'Fès-Meknès',
      description: 'Ville impériale au riche patrimoine : Bab Mansour, '
          'Heri es-Souani et médina authentique.',
      imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=800',
      lat: 33.8935,
      lng: -5.5473,
      placesCount: 7,
    ),

    City(
      id: 'ouarzazate',
      name: 'Ouarzazate',
      region: 'Drâa-Tafilalet',
      description: 'Porte du désert et capitale du cinéma. '
          'Décors de films, kasbahs et paysages grandioses.',
      imageUrl: 'https://images.unsplash.com/photo-1585518419759-7fe2e0fbf8a6?w=800',
      lat: 30.9335,
      lng: -6.9370,
      placesCount: 7,
    ),

    City(
      id: 'merzouga',
      name: 'Merzouga',
      region: 'Drâa-Tafilalet',
      description: 'Village aux portes des dunes de l’Erg Chebbi. '
          'Coucher de soleil dans le désert et nuits en camp.',
      imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
      lat: 31.0994,
      lng: -4.0127,
      placesCount: 6,
    ),

    City(
      id: 'ifrane',
      name: 'Ifrane',
      region: 'Fès-Meknès',
      description: 'Surnommée la “Suisse marocaine”, connue pour son architecture '
          'et ses forêts de cèdres aux alentours.',
      imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800',
      lat: 33.5333,
      lng: -5.1100,
      placesCount: 6,
    ),

    City(
      id: 'tetouan',
      name: 'Tétouan',
      region: 'Tanger-Tétouan-Al Hoceïma',
      description: 'Ville andalouse au nord du Maroc, médina classée UNESCO '
          'et artisanat réputé.',
      imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800',
      lat: 35.5889,
      lng: -5.3626,
      placesCount: 7,
    ),

    City(
      id: 'asilah',
      name: 'Asilah',
      region: 'Tanger-Tétouan-Al Hoceïma',
      description: 'Charmante ville côtière avec médina blanche, remparts '
          'et fresques murales.',
      imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=800',
      lat: 35.4650,
      lng: -6.0340,
      placesCount: 6,
    ),
  ];

  static const places = <Place>[

    // ── MARRAKECH : Monuments ──────────────
    Place(
      id: 'koutoubia', cityId: 'marrakech',
      name: 'Mosquée Koutoubia',
      type: PlaceType.monument,
      description: 'Le plus grand monument de Marrakech, '
          'chef-d\'oeuvre de l\'architecture almohade du XIIe siècle. '
          'Son minaret de 70m est visible depuis toute la ville.',
      imageUrl: 'https://images.unsplash.com/photo-1577538928305-3807c3993047?w=800',
      lat: 31.6240, lng: -7.9900,
      rating: 4.8,
    ),

    Place(
      id: 'jemaa', cityId: 'marrakech',
      name: 'Jemaa el-Fna',
      type: PlaceType.monument,
      description: 'La place la plus célèbre d\'Afrique, '
          'classée patrimoine mondial de l\'UNESCO. '
          'Conteurs, musiciens et marchands s\'y retrouvent chaque soir.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 31.6259, lng: -8.0019,
      rating: 4.9,
    ),

    Place(
      id: 'majorelle', cityId: 'marrakech',
      name: 'Jardin Majorelle',
      type: PlaceType.monument,
      description: 'Jardin botanique exotique créé par le peintre '
          'Jacques Majorelle, restauré par Yves Saint Laurent. '
          'Célèbre pour son bleu cobalt unique.',
      imageUrl: 'https://images.unsplash.com/photo-1585518419759-7fe2e0fbf8a6?w=800',
      lat: 31.6417, lng: -8.0033,
      rating: 4.7,
    ),

    Place(
      id: 'bahia', cityId: 'marrakech',
      name: 'Palais Bahia',
      type: PlaceType.monument,
      description: 'Palais du XIXe siècle, chef-d\'oeuvre de l\'artisanat '
          'marocain avec ses mosaïques et ses jardins intérieurs.',
      imageUrl: 'https://images.unsplash.com/photo-1561625116-5f8675632053?w=800',
      lat: 31.6212, lng: -7.9836,
      rating: 4.6,
    ),
        // ── MARRAKECH : Restaurants ───────────
    Place(
      id: 'nomad', cityId: 'marrakech',
      name: 'Nomad Restaurant',
      type: PlaceType.restaurant,
      description: 'Restaurant contemporain au coeur de la médina, '
          'terrasse avec vue sur les toits. Cuisine marocaine moderne.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 31.6276, lng: -7.9863,
      rating: 4.5,
    ),
    Place(
      id: 'narwama', cityId: 'marrakech',
      name: 'Narwama',
      type: PlaceType.restaurant,
      description: 'Restaurant fusion sur la place Jemaa el-Fna.',
      imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      lat: 31.6257, lng: -8.0015,
      rating: 4.3,
    ),
    Place(
      id: 'mamounia', cityId: 'marrakech',
      name: 'La Mamounia',
      type: PlaceType.hotel,
      description: 'Palace légendaire classé parmi les meilleurs hôtels du monde.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 31.6198, lng: -8.0054,
      rating: 4.9,
    ),
    Place(
      id: 'cafe_arabe', cityId: 'marrakech',
      name: 'Café Arabe',
      type: PlaceType.cafe,
      description: 'Café emblématique de la médina sur 3 étages.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 31.6314, lng: -7.9882,
      rating: 4.4,
    ),
    Place(
      id: 'bou_inania', cityId: 'fes',
      name: 'Medersa Bou Inania',
      type: PlaceType.monument,
      description: 'École coranique du XIVe siècle.',
      imageUrl: 'https://images.unsplash.com/photo-1597211684565-dca64d72bdfe?w=800',
      lat: 34.0647, lng: -4.9783,
      rating: 4.7,
    ),
    Place(
      id: 'qarawiyyin', cityId: 'fes',
      name: 'Université Al Quaraouiyine',
      type: PlaceType.monument,
      description: 'L une des plus anciennes universités du monde.',
      imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=800',
      lat: 34.0634, lng: -4.9764,
      rating: 4.6,
    ),
    Place(
      id: 'dar_roumana', cityId: 'fes',
      name: 'Dar Roumana',
      type: PlaceType.restaurant,
      description: 'Cuisine marocaine raffinée dans un riad élégant.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 34.0649, lng: -4.9792,
      rating: 4.5,
    ),
    Place(
      id: 'cafe_clock_fes', cityId: 'fes',
      name: 'Café Clock',
      type: PlaceType.cafe,
      description: 'Café culturel populaire avec terrasse.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 34.0671, lng: -4.9779,
      rating: 4.4,
    ),
    Place(
      id: 'riad_fes', cityId: 'fes',
      name: 'Riad Fès',
      type: PlaceType.hotel,
      description: 'Riad de luxe au coeur de la médina.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 34.0616, lng: -4.9811,
      rating: 4.8,
    ),
    Place(
      id: 'hassan2', cityId: 'casablanca',
      name: 'Mosquée Hassan II',
      type: PlaceType.monument,
      description: 'La plus grande mosquée d\'Afrique.',
      imageUrl: 'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=800',
      lat: 33.6086, lng: -7.6325,
      rating: 4.9,
    ),
    Place(
      id: 'ancienne_medina', cityId: 'casablanca',
      name: 'Ancienne Médina',
      type: PlaceType.monument,
      description: 'Quartier historique avec ruelles et souks.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 33.5986, lng: -7.6188,
      rating: 4.3,
    ),
    Place(
      id: 'ricks_cafe', cityId: 'casablanca',
      name: 'Rick\'s Café',
      type: PlaceType.restaurant,
      description: 'Restaurant iconique inspiré du film Casablanca.',
      imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      lat: 33.6067, lng: -7.6214,
      rating: 4.4,
    ),
    Place(
      id: 'cafe_maure', cityId: 'casablanca',
      name: 'Café Maure',
      type: PlaceType.cafe,
      description: 'Pause thé et pâtisseries avec vue sur la mer.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 33.6061, lng: -7.6339,
      rating: 4.2,
    ),
    Place(
      id: 'hyatt_casa', cityId: 'casablanca',
      name: 'Hyatt Regency Casablanca',
      type: PlaceType.hotel,
      description: 'Hôtel central près de la place des Nations Unies.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 33.5949, lng: -7.6197,
      rating: 4.6,
    ),
    Place(
      id: 'place_uta', cityId: 'chefchaouen',
      name: 'Place Uta el-Hammam',
      type: PlaceType.monument,
      description: 'La place centrale de Chefchaouen.',
      imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=800',
      lat: 35.1693, lng: -5.2678,
      rating: 4.6,
    ),
    Place(
      id: 'kasbah', cityId: 'chefchaouen',
      name: 'Kasbah de Chefchaouen',
      type: PlaceType.monument,
      description: 'Forteresse historique au coeur de la ville.',
      imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=800',
      lat: 35.1689, lng: -5.2632,
      rating: 4.5,
    ),
    Place(
      id: 'bab_ssour', cityId: 'chefchaouen',
      name: 'Bab Ssour',
      type: PlaceType.restaurant,
      description: 'Restaurant local connu pour sa cuisine marocaine.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 35.1710, lng: -5.2662,
      rating: 4.3,
    ),
    Place(
      id: 'cafe_aladdin', cityId: 'chefchaouen',
      name: 'Café Aladdin',
      type: PlaceType.cafe,
      description: 'Café avec terrasse panoramique.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 35.1699, lng: -5.2675,
      rating: 4.4,
    ),
    Place(
      id: 'lina_ryad', cityId: 'chefchaouen',
      name: 'Lina Ryad & Spa',
      type: PlaceType.hotel,
      description: 'Hôtel traditionnel avec vue sur les montagnes.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 35.1682, lng: -5.2657,
      rating: 4.7,
    ),

    // ── RABAT ─────────────────────────────
    Place(
      id: 'tour_hassan', cityId: 'rabat',
      name: 'Tour Hassan',
      type: PlaceType.monument,
      description: 'Symbole historique de Rabat, minaret inachevé du XIIe siècle '
          'avec esplanade et colonnes emblématiques.',
      imageUrl: 'https://images.unsplash.com/photo-1544986581-efac024faf62?w=800',
      lat: 34.0139, lng: -6.8335,
      rating: 4.7,
    ),
    Place(
      id: 'kasbah_oudayas', cityId: 'rabat',
      name: 'Kasbah des Oudayas',
      type: PlaceType.monument,
      description: 'Forteresse et quartier pittoresque surplombant l’océan, '
          'ruelles blanches et bleues et vues superbes.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 34.0323, lng: -6.8355,
      rating: 4.7,
    ),
    Place(
      id: 'le_dhow', cityId: 'rabat',
      name: 'Le Dhow',
      type: PlaceType.restaurant,
      description: 'Restaurant sur un bateau amarré au Bouregreg, ambiance '
          'agréable et vue sur Rabat et Salé.',
      imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      lat: 34.0201, lng: -6.8424,
      rating: 4.3,
    ),
    Place(
      id: 'cafe_maure_rabat', cityId: 'rabat',
      name: 'Café Maure (Oudayas)',
      type: PlaceType.cafe,
      description: 'Thé à la menthe et pâtisseries avec vue sur l’embouchure du Bouregreg.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 34.0307, lng: -6.8367,
      rating: 4.4,
    ),
    Place(
      id: 'sofitel_rabat', cityId: 'rabat',
      name: 'Sofitel Rabat Jardin des Roses',
      type: PlaceType.hotel,
      description: 'Hôtel haut de gamme avec jardins et spa, idéal pour un séjour confort.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 33.9652, lng: -6.8683,
      rating: 4.6,
    ),

    // ── TANGER ────────────────────────────
    Place(
      id: 'cap_spartel', cityId: 'tanger',
      name: 'Cap Spartel',
      type: PlaceType.monument,
      description: 'Point panoramique où l’Atlantique rencontre la Méditerranée. '
          'Phare, falaises et vues spectaculaires.',
      imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800',
      lat: 35.7870, lng: -5.9360,
      rating: 4.6,
    ),
    Place(
      id: 'grottes_hercule', cityId: 'tanger',
      name: 'Grottes d’Hercule',
      type: PlaceType.monument,
      description: 'Grottes marines célèbres près de Tanger, site naturel et mythique.',
      imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
      lat: 35.7778, lng: -5.9333,
      rating: 4.4,
    ),
    Place(
      id: 'cafe_hafa', cityId: 'tanger',
      name: 'Café Hafa',
      type: PlaceType.cafe,
      description: 'Café mythique avec terrasses en escalier et vue sur le détroit de Gibraltar.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 35.7942, lng: -5.8169,
      rating: 4.5,
    ),
    Place(
      id: 'el_morocco_club', cityId: 'tanger',
      name: 'El Morocco Club',
      type: PlaceType.restaurant,
      description: 'Restaurant élégant dans la Kasbah, cuisine raffinée et ambiance cosy.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 35.7890, lng: -5.8100,
      rating: 4.4,
    ),
    Place(
      id: 'hilton_tangier', cityId: 'tanger',
      name: 'Hilton Tangier City Center',
      type: PlaceType.hotel,
      description: 'Hôtel moderne proche de la corniche et du centre-ville.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 35.7670, lng: -5.8030,
      rating: 4.5,
    ),

    // ── AGADIR ────────────────────────────
    Place(
      id: 'agadir_oufella', cityId: 'agadir',
      name: 'Agadir Oufella (Kasbah)',
      type: PlaceType.monument,
      description: 'Point de vue incontournable sur la baie d’Agadir, surtout au coucher du soleil.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 30.4270, lng: -9.6240,
      rating: 4.5,
    ),
    Place(
      id: 'souk_el_had', cityId: 'agadir',
      name: 'Souk El Had',
      type: PlaceType.monument,
      description: 'Grand souk traditionnel pour découvrir artisanat, épices et produits locaux.',
      imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=800',
      lat: 30.4159, lng: -9.5751,
      rating: 4.4,
    ),
    Place(
      id: 'pure_passion', cityId: 'agadir',
      name: 'Pure Passion',
      type: PlaceType.restaurant,
      description: 'Restaurant réputé pour fruits de mer et cuisine méditerranéenne à Agadir.',
      imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      lat: 30.4092, lng: -9.5986,
      rating: 4.5,
    ),
    Place(
      id: 'cafe_promenade_agadir', cityId: 'agadir',
      name: 'Café de la Promenade',
      type: PlaceType.cafe,
      description: 'Pause café sur la corniche, idéale après une balade au bord de mer.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 30.4146, lng: -9.6032,
      rating: 4.2,
    ),
    Place(
      id: 'sofitel_agadir', cityId: 'agadir',
      name: 'Sofitel Agadir Royal Bay Resort',
      type: PlaceType.hotel,
      description: 'Resort en bord de plage avec piscine et spa.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 30.3990, lng: -9.6100,
      rating: 4.6,
    ),

    // ── ESSAOUIRA ─────────────────────────
    Place(
      id: 'skala_essaouira', cityId: 'essaouira',
      name: 'Skala de la Ville',
      type: PlaceType.monument,
      description: 'Remparts et canons face à l’océan, décor de films et vues magnifiques.',
      imageUrl: 'https://images.unsplash.com/photo-1553603227-2358aabe821e?w=800',
      lat: 31.5147, lng: -9.7680,
      rating: 4.6,
    ),
    Place(
      id: 'medina_essaouira', cityId: 'essaouira',
      name: 'Médina d’Essaouira',
      type: PlaceType.monument,
      description: 'Médina classée UNESCO, ruelles, galeries d’art et artisanat.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 31.5120, lng: -9.7710,
      rating: 4.5,
    ),
    Place(
      id: 'la_table_madada', cityId: 'essaouira',
      name: 'La Table by Madada',
      type: PlaceType.restaurant,
      description: 'Cuisine de la mer et produits locaux dans une ambiance chaleureuse.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 31.5140, lng: -9.7692,
      rating: 4.5,
    ),
    Place(
      id: 'cafe_des_arts_essaouira', cityId: 'essaouira',
      name: 'Café des Arts',
      type: PlaceType.cafe,
      description: 'Café apprécié au coeur de la médina, parfait pour une pause.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 31.5129, lng: -9.7703,
      rating: 4.3,
    ),
    Place(
      id: 'sofitel_essaouira', cityId: 'essaouira',
      name: 'Sofitel Essaouira Mogador Golf & Spa',
      type: PlaceType.hotel,
      description: 'Hôtel avec golf, spa et vue sur l’Atlantique.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 31.4565, lng: -9.7869,
      rating: 4.4,
    ),

    // ── MEKNÈS ────────────────────────────
    Place(
      id: 'bab_mansour', cityId: 'meknes',
      name: 'Bab منصور (Bab Mansour)',
      type: PlaceType.monument,
      description: 'Une des plus belles portes monumentales du Maroc, symbole de Meknès.',
      imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=800',
      lat: 33.8938, lng: -5.5625,
      rating: 4.7,
    ),
    Place(
      id: 'heri_souani', cityId: 'meknes',
      name: 'Heri es-Souani',
      type: PlaceType.monument,
      description: 'Greniers et écuries royales, impressionnante architecture.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 33.8806, lng: -5.5640,
      rating: 4.5,
    ),
    Place(
      id: 'aisha_meknes', cityId: 'meknes',
      name: 'Aïsha',
      type: PlaceType.restaurant,
      description: 'Restaurant proposant cuisine marocaine traditionnelle dans une ambiance conviviale.',
      imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      lat: 33.8972, lng: -5.5570,
      rating: 4.4,
    ),
    Place(
      id: 'cafe_terrasse_meknes', cityId: 'meknes',
      name: 'Café Terrasse',
      type: PlaceType.cafe,
      description: 'Café calme pour se reposer après la visite de la médina.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 33.8959, lng: -5.5597,
      rating: 4.2,
    ),
    Place(
      id: 'riad_yacout_meknes', cityId: 'meknes',
      name: 'Riad Yacout',
      type: PlaceType.hotel,
      description: 'Riad charmant au coeur de la ville, idéal pour une expérience authentique.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 33.8961, lng: -5.5650,
      rating: 4.6,
    ),

    // ── OUARZAZATE ────────────────────────
    Place(
      id: 'ait_benhaddou', cityId: 'ouarzazate',
      name: 'Aït Benhaddou',
      type: PlaceType.monument,
      description: 'Ksar classé UNESCO, décor de nombreux films, à proximité de Ouarzazate.',
      imageUrl: 'https://images.unsplash.com/photo-1585518419759-7fe2e0fbf8a6?w=800',
      lat: 31.0470, lng: -7.1290,
      rating: 4.8,
    ),
    Place(
      id: 'atlas_studios', cityId: 'ouarzazate',
      name: 'Atlas Studios',
      type: PlaceType.monument,
      description: 'Studios de cinéma célèbres, visites de décors et coulisses de tournages.',
      imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
      lat: 30.9112, lng: -6.9106,
      rating: 4.4,
    ),
    Place(
      id: 'douyria_ouarzazate', cityId: 'ouarzazate',
      name: 'Douyria',
      type: PlaceType.restaurant,
      description: 'Cuisine marocaine maison et accueil chaleureux.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 30.9171, lng: -6.8938,
      rating: 4.4,
    ),
    Place(
      id: 'cafe_ouarzazate', cityId: 'ouarzazate',
      name: 'Café du Centre',
      type: PlaceType.cafe,
      description: 'Café simple pour une pause thé/café au centre-ville.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 30.9207, lng: -6.9102,
      rating: 4.1,
    ),
    Place(
      id: 'berbere_palace', cityId: 'ouarzazate',
      name: 'Berbère Palace',
      type: PlaceType.hotel,
      description: 'Hôtel confortable et bien situé, souvent choisi par des équipes de tournage.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 30.9336, lng: -6.9379,
      rating: 4.6,
    ),

    // ── MERZOUGA ──────────────────────────
    Place(
      id: 'erg_chebbi', cityId: 'merzouga',
      name: 'Dunes de l’Erg Chebbi',
      type: PlaceType.monument,
      description: 'Immenses dunes de sable, balades à dos de dromadaire et couchers de soleil magiques.',
      imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
      lat: 31.1239, lng: -4.0067,
      rating: 4.9,
    ),
    Place(
      id: 'dayet_srij', cityId: 'merzouga',
      name: 'Dayet Srij (lac saisonnier)',
      type: PlaceType.monument,
      description: 'Lac saisonnier près de Merzouga, parfois fréquenté par des oiseaux migrateurs.',
      imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800',
      lat: 31.1108, lng: -4.0014,
      rating: 4.3,
    ),
    Place(
      id: 'restaurant_merzouga', cityId: 'merzouga',
      name: 'Restaurant Merzouga',
      type: PlaceType.restaurant,
      description: 'Cuisine locale simple après une journée dans le désert.',
      imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      lat: 31.0996, lng: -4.0129,
      rating: 4.2,
    ),
    Place(
      id: 'cafe_yasmina', cityId: 'merzouga',
      name: 'Café Yasmina',
      type: PlaceType.cafe,
      description: 'Petit café apprécié des voyageurs, ambiance désert.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 31.0957, lng: -4.0098,
      rating: 4.3,
    ),
    Place(
      id: 'kasbah_tombouctou', cityId: 'merzouga',
      name: 'Kasbah Hotel Tombouctou',
      type: PlaceType.hotel,
      description: 'Hôtel-kasbah pour séjourner au bord des dunes.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 31.1070, lng: -4.0120,
      rating: 4.5,
    ),

    // ── IFRANE ────────────────────────────
    Place(
      id: 'lion_ifrane', cityId: 'ifrane',
      name: 'Lion d’Ifrane',
      type: PlaceType.monument,
      description: 'Statue emblématique au centre-ville, point photo incontournable.',
      imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800',
      lat: 33.5322, lng: -5.1108,
      rating: 4.4,
    ),
    Place(
      id: 'al_akhawayn', cityId: 'ifrane',
      name: 'Université Al Akhawayn',
      type: PlaceType.monument,
      description: 'Campus réputé dans un cadre verdoyant (visite extérieure).',
      imageUrl: 'https://images.unsplash.com/photo-1548013146-72479768bada?w=800',
      lat: 33.5305, lng: -5.1087,
      rating: 4.5,
    ),
    Place(
      id: 'forest_ifrane', cityId: 'ifrane',
      name: 'Restaurant Forest',
      type: PlaceType.restaurant,
      description: 'Restaurant apprécié à Ifrane, idéal en hiver après une balade.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 33.5280, lng: -5.1115,
      rating: 4.3,
    ),
    Place(
      id: 'cafe_ifrane', cityId: 'ifrane',
      name: 'Café Central Ifrane',
      type: PlaceType.cafe,
      description: 'Café calme au centre d’Ifrane.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 33.5310, lng: -5.1099,
      rating: 4.2,
    ),
    Place(
      id: 'michlifen', cityId: 'ifrane',
      name: 'Michlifen Resort & Golf',
      type: PlaceType.hotel,
      description: 'Hôtel haut de gamme avec spa, golf et vues sur les montagnes.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 33.5424, lng: -5.1062,
      rating: 4.7,
    ),

    // ── TÉTOUAN ───────────────────────────
    Place(
      id: 'medina_tetouan', cityId: 'tetouan',
      name: 'Médina de Tétouan',
      type: PlaceType.monument,
      description: 'Médina classée UNESCO, ruelles andalouses et artisanat.',
      imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800',
      lat: 35.5785, lng: -5.3680,
      rating: 4.6,
    ),
    Place(
      id: 'palais_royal_tetouan', cityId: 'tetouan',
      name: 'Palais Royal (extérieur)',
      type: PlaceType.monument,
      description: 'Place Hassan II et architecture remarquable (visite extérieure).',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 35.5796, lng: -5.3720,
      rating: 4.4,
    ),
    Place(
      id: 'el_reducto', cityId: 'tetouan',
      name: 'El Reducto',
      type: PlaceType.restaurant,
      description: 'Restaurant apprécié pour cuisine méditerranéenne et marocaine.',
      imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      lat: 35.5788, lng: -5.3650,
      rating: 4.5,
    ),
    Place(
      id: 'cafe_la_union_tetouan', cityId: 'tetouan',
      name: 'Café La Union',
      type: PlaceType.cafe,
      description: 'Café classique au centre-ville.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 35.5735, lng: -5.3722,
      rating: 4.2,
    ),
    Place(
      id: 'blanco_riad_tetouan', cityId: 'tetouan',
      name: 'Blanco Riad',
      type: PlaceType.hotel,
      description: 'Riad/hôtel élégant, bien situé pour visiter la médina.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 35.5719, lng: -5.3693,
      rating: 4.6,
    ),

    // ── ASILAH ────────────────────────────
    Place(
      id: 'medina_asilah', cityId: 'asilah',
      name: 'Médina d’Asilah',
      type: PlaceType.monument,
      description: 'Médina blanche, remparts et ruelles décorées de fresques.',
      imageUrl: 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=800',
      lat: 35.4656, lng: -6.0343,
      rating: 4.6,
    ),
    Place(
      id: 'remparts_asilah', cityId: 'asilah',
      name: 'Remparts portugais',
      type: PlaceType.monument,
      description: 'Promenade sur les remparts avec vue sur l’Atlantique.',
      imageUrl: 'https://images.unsplash.com/photo-1503152394-c571994fd383?w=800',
      lat: 35.4662, lng: -6.0355,
      rating: 4.5,
    ),
    Place(
      id: 'casa_garcia_asilah', cityId: 'asilah',
      name: 'Casa Garcia',
      type: PlaceType.restaurant,
      description: 'Restaurant convivial, cuisine de la mer et plats marocains.',
      imageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      lat: 35.4668, lng: -6.0350,
      rating: 4.4,
    ),
    Place(
      id: 'cafe_asilah', cityId: 'asilah',
      name: 'Café Daya',
      type: PlaceType.cafe,
      description: 'Café simple dans la médina, pause thé à la menthe.',
      imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800',
      lat: 35.4654, lng: -6.0334,
      rating: 4.2,
    ),
    Place(
      id: 'al_khaima', cityId: 'asilah',
      name: 'Hotel Al Khaima',
      type: PlaceType.hotel,
      description: 'Hôtel proche de la médina, pratique pour visiter Asilah.',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      lat: 35.4690, lng: -6.0340,
      rating: 4.3,
    ),
  ];

  static List<Place> getPlacesByCity(String cityId) =>
      places.where((p) => p.cityId == cityId).toList();

  static List<Place> getPlacesByType(String cityId, PlaceType type) =>
      places.where((p) => p.cityId == cityId && p.type == type).toList();

  static City? getCityById(String id) {
    for (final c in cities) {
      if (c.id == id) return c;
    }
    return null;
  }

  static Place? getPlaceById(String id) {
    for (final p in places) {
      if (p.id == id) return p;
    }
    return null;
  }
}