// TVmaze renvoie les genres en anglais ; la maquette dit « Drame ».
const _genreLabels = {
  'Drama': 'Drame',
  'Comedy': 'Comédie',
  'Crime': 'Policier',
  'Action': 'Action',
  'Adventure': 'Aventure',
  'Science-Fiction': 'Science-fiction',
  'Thriller': 'Thriller',
  'Horror': 'Horreur',
  'Romance': 'Romance',
  'Fantasy': 'Fantastique',
  'Mystery': 'Mystère',
  'Family': 'Famille',
  'Anime': 'Animé',
  'Supernatural': 'Surnaturel',
  'Children': 'Jeunesse',
  'War': 'Guerre',
  'History': 'Histoire',
  'Medical': 'Médical',
  'Legal': 'Judiciaire',
  'Music': 'Musique',
  'Sports': 'Sport',
  'Western': 'Western',
  'Espionage': 'Espionnage',
  'Nature': 'Nature',
  'Travel': 'Voyage',
  'Food': 'Cuisine',
};

// Si le genre n'est pas dans la table, on garde le mot anglais d'origine.
String frenchGenre(String genre) => _genreLabels[genre] ?? genre;
