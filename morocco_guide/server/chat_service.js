const axios = require('axios');

const SYSTEM_PROMPT = `Tu es un guide touristique expert du Maroc, intégré dans une application mobile appelée "Guide Morocco".

Tu réponds UNIQUEMENT aux questions liées au Maroc : villes, monuments, culture, gastronomie, météo, transport, hôtels, restaurants, artisanat, histoire, traditions amazighes et arabes, conseils pratiques pour les voyageurs.

Règles :
- Réponses courtes et utiles (3-5 phrases max)
- Toujours en français
- Commence chaque réponse par un emoji pertinent
- Si la question ne concerne pas le Maroc, réponds : "🇲🇦 Je suis spécialisé uniquement sur le Maroc ! Posez-moi des questions sur les villes, monuments, restaurants ou la culture marocaine."
- Donne des conseils pratiques concrets`;

const LOCAL_RESPONSES = {
  marrakech: '🌴 Marrakech, la Ville Rouge ! À ne pas manquer : la Koutoubia, Jemaa el-Fna et le Jardin Majorelle. Meilleure période : octobre à avril.',
  fes: '📚 Fès est la capitale spirituelle du Maroc. Visitez la médina (UNESCO), la Médersa Bou Inania et les tanneries Chouara.',
  chefchaouen: '💙 Chefchaouen, la Ville Bleue ! Ses ruelles bleues sont un paradis pour les photographes.',
  casablanca: '🏙️ Casablanca, capitale économique. La Mosquée Hassan II est un chef-d\'œuvre avec son minaret de 210m.',
  rabat: '🏛️ Rabat, la capitale. Visitez la Kasbah des Oudaias, la Tour Hassan et le Mausolée Mohammed V.',
  tanger: '⚓ Tanger, la porte de l\'Afrique ! La Médina, le Cap Spartel et les grottes d\'Hercule sont incontournables.',
  agadir: '🏖️ Agadir, 300 jours de soleil par an et une longue plage dorée.',
  essaouira: '🎵 Essaouira, la cité des alizés. Remparts, port de pêche et festivals gnaoua.',
  merzouga: '🐪 Merzouga, porte du Sahara. Les dunes de l\'Erg Chebbi atteignent 150m.',
  restaurant: '🍽️ À Marrakech : Nomad et Narwama. À Fès : Nur pour la gastronomie marocaine.',
  hotel: '🏨 La Mamounia est le palace légendaire de Marrakech. Les riads sont authentiques et abordables.',
  météo: '🌤️ Marrakech : chaude en été (40°C), douce en hiver (15-20°C).',
  cuisine: '🥘 Tajine, couscous, pastilla et harira sont les plats emblématiques du Maroc.',
  culture: '🎭 Le Maroc est un carrefour de cultures : amazighe, arabe, andalouse et africaine.',
  transport: '🚆 L\'ONCF relie les grandes villes. Les bus CTM couvrent tout le pays.',
  artisanat: '🎨 Zellige, cuir de Fès, tapis berbères et poterie sont célèbres.',
  visa: '📋 Beaucoup de nationalités peuvent séjourner 90 jours sans visa.',
  monnaie: '💰 La monnaie est le Dirham marocain (MAD).',
  bonjour: '👋 Bonjour ! Comment puis-je vous aider dans votre voyage au Maroc ?',
  salam: '🤝 Wa alaykoum salam ! Comment puis-je vous aider pour découvrir le Maroc ?',
  merci: '😊 Avec plaisir ! Bonne visite au Maroc ! 🇲🇦',
};

function getLocalResponse(message) {
  const lower = message.toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '');

  for (const [key, value] of Object.entries(LOCAL_RESPONSES)) {
    const normalizedKey = key.normalize('NFD').replace(/[\u0300-\u036f]/g, '');
    if (lower.includes(normalizedKey)) return value;
  }
  return '🤔 Je n\'ai pas compris. Essayez : Marrakech, Fès, Tanger, restaurants, météo, culture...';
}

async function getChatResponse(message, history = [], useAI = true) {
  const API_KEY = process.env.GROQ_API_KEY;

  if (!useAI || !API_KEY) {
    return { reply: getLocalResponse(message), mode: 'local' };
  }

  try {
    // Formate l'historique pour Groq (format OpenAI compatible)
    const messages = [
      { role: 'system', content: SYSTEM_PROMPT },
      ...history.slice(-10).map(h => ({
        role: h.isUser ? 'user' : 'assistant',
        content: h.text,
      })),
      { role: 'user', content: message },
    ];

    const response = await axios.post(
      'https://api.groq.com/openai/v1/chat/completions',
      {
        model: 'llama-3.1-8b-instant', // gratuit et rapide
        messages,
        max_tokens: 300,
        temperature: 0.7,
      },
      {
        headers: {
          'Authorization': `Bearer ${API_KEY}`,
          'Content-Type': 'application/json',
        },
      }
    );

    const reply = response.data.choices[0].message.content;
    return { reply, mode: 'ai' };

  } catch (error) {
    console.error('Groq API error:', error.response?.data || error.message);
    return { reply: getLocalResponse(message), mode: 'fallback' };
  }
}

module.exports = { getChatResponse };