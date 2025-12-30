class TranslationService {
  static const Map<String, String> typeTranslations = {
    'normal': 'Normal',
    'fire': 'Fogo',
    'water': 'Água',
    'electric': 'Elétrico',
    'grass': 'Planta',
    'ice': 'Gelo',
    'fighting': 'Lutador',
    'poison': 'Veneno',
    'ground': 'Terra',
    'flying': 'Voador',
    'psychic': 'Psíquico',
    'bug': 'Inseto',
    'rock': 'Pedra',
    'ghost': 'Fantasma',
    'dragon': 'Dragão',
    'dark': 'Sombrio',
    'steel': 'Metálico',
    'fairy': 'Fada',
  };

  static const Map<String, String> moveTranslations = {
    // Basic
    'tackle': 'Investida',
    'growl': 'Rosnar',
    'scratch': 'Arranhão',
    'tail-whip': 'Vibração de Cauda',
    'leer': 'Encarar',
    'peck': 'Bicada',
    'gust': 'Lufada de Vento',
    'quick-attack': 'Ataque Rápido',

    // Grass
    'vine-whip': 'Chicote de Vinha',
    'solar-beam': 'Raio Solar',
    'razor-leaf': 'Folha Navalha',
    'absorb': 'Absorver',

    // Fire
    'ember': 'Brasa',
    'flamethrower': 'Lança-Chamas',
    'fire-blast': 'Rajada de Fogo',
    'fire-spin': 'Redemoinho de Fogo',

    // Water
    'water-gun': 'Jato de Água',
    'hydro-pump': 'Hidro Bomba',
    'bubble': 'Bolha',
    'surf': 'Surf',

    // Electric
    'thunder-shock': 'Trovoada',
    'thunderbolt': 'Relâmpago',
    'thunder': 'Trovão',
    'spark': 'Faísca',

    // Other
    'pysbeam': 'Feixe Psíquico',
    'psychic': 'Psíquico',
    'confusion': 'Confusão',
    'hypnosis': 'Hipnose',

    'bite': 'Mordida',
    'earthquake': 'Terremoto',
    'dig': 'Cavar',
    'rock-slide': 'Deslize de Pedras',
    'ice-beam': 'Raio de Gelo',
    'blizzard': 'Nevasca',

    // Status / Other
    'confuse-ray': 'Raio Confuso',
    'supersonic': 'Supersônico',
    'sing': 'Cantar',
    'sleep-powder': 'Pó do Sono',
    'stun-spore': 'Esporo Atordoante',
    'thunder-wave': 'Onda de Trovão',
    'toxic': 'Tóxico',
    'screech': 'Guincho',
    'harden': 'Endurecer',
    'defense-curl': 'Bola de Defesa',
    'recover': 'Recuperação',
    'rest': 'Descansar',
    'protect': 'Proteger',
    'swift': 'Ataque Certeiro',
    'slam': 'Pancada',
    'horn-attack': 'Ataque de Chifre',
    'fury-attack': 'Ataque de Fúria',
    'wing-attack': 'Ataque de Asa',
    'drill-peck': 'Bico Broca',
    'acid': 'Ácido',
    'sludge': 'Lama',
    'sludge-bomb': 'Bomba de Lama',
    'shadow-ball': 'Bola Sombria',
    'night-shade': 'Sombra Noturna',
    'psybeam': 'Feixe Psíquico', // Fixed typo from original
    'headbutt': 'Cabeçada',
    'body-slam': 'Pancada Corporal',
    'double-edge': 'Faca de Dois Gumes',
    'hyper-beam': 'Hiper Raio',
    'mega-drain': 'Mega Dreno',
    'giga-drain': 'Giga Dreno',
    'razor-wind': 'Vento Cortante',
    'take-down': 'Derrubar',
    'thrash': 'Golpe Baixo',
    'double-slap': 'Tapa Duplo',
    'comet-punch': 'Soco Cometa',
    'mega-punch': 'Mega Soco',
    'mega-kick': 'Mega Chute',
    'karate-chop': 'Golpe de Karatê',
    'rolling-kick': 'Chute Rolante',
    'submission': 'Submissão',
    'seismic-toss': 'Arremesso Sísmico',
    'strength': 'Força',
    'fly': 'Voar',
    'mach-punch': 'Soco Rápido',

    // Punches & Kicks (Gen 1-2)
    'thunder-punch': 'Soco Trovão',
    'fire-punch': 'Soco de Fogo',
    'ice-punch': 'Soco de Gelo',
    'double-kick': 'Chuvas de Chutes',
    'jump-kick': 'Voadora',
    'low-kick': 'Rasteira',

    'extreme-speed': 'Velocidade Extrema',
    'ancient-power': 'Poder Antigo',
    'crunch': 'Triturar',
    'iron-tail': 'Cauda de Ferro',
    'steel-wing': 'Asa de Aço',
    'metal-claw': 'Garra de Metal',
    'outrage': 'Ultraje',
    'dragon-breath': 'Sopro do Dragão',
    'dragon-claw': 'Garra do Dragão',
    'twister': 'Furacão',
    'pound': 'Tapa',
  };

  static String translateType(String type) {
    return typeTranslations[type.toLowerCase()] ?? type;
  }

  static String translateMove(String move) {
    return moveTranslations[move.toLowerCase()] ?? _capitalize(move);
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s
        .split('-')
        .map(
            (w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
        .join(' ');
  }
}
