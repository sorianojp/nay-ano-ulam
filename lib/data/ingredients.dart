/// What to buy for each dish that comes with the app, by its key. No amounts,
/// because those depend on the size of the family.
const starterIngredients = <String, List<String>>{
  // Almusal
  'tapsilog': ['Tapa', 'Itlog', 'Bigas', 'Bawang', 'Mantika'],
  'longsilog': ['Longganisa', 'Itlog', 'Bigas', 'Bawang', 'Mantika'],
  'tosilog': ['Tocino', 'Itlog', 'Bigas', 'Bawang', 'Mantika'],
  'cornsilog': [
    'Corned beef', 'Itlog', 'Bigas', 'Sibuyas', 'Bawang', 'Mantika', //
  ],
  'hotsilog': ['Hotdog', 'Itlog', 'Bigas', 'Bawang', 'Mantika'],
  'bangsilog': ['Bangus', 'Itlog', 'Bigas', 'Bawang', 'Suka', 'Mantika'],
  'tuyo_sinangag': ['Tuyo', 'Bigas', 'Bawang', 'Suka', 'Mantika'],
  'itlog_sinangag': ['Itlog', 'Bigas', 'Bawang', 'Mantika'],
  'pandesal_itlog': ['Pandesal', 'Itlog', 'Mantika'],
  'champorado': ['Malagkit na bigas', 'Tablea', 'Asukal', 'Gatas na evaporada'],
  'arroz_caldo': [
    'Manok', 'Bigas', 'Luya', 'Sibuyas', 'Bawang', 'Dahon ng sibuyas', //
    'Kalamansi', 'Patis',
  ],
  'lugaw': ['Bigas', 'Itlog', 'Luya', 'Bawang', 'Dahon ng sibuyas', 'Asin'],

  // Ulam
  'adobong_manok': ['Manok', 'Bawang', 'Toyo', 'Suka', 'Paminta', 'Laurel'],
  'adobong_baboy': ['Baboy', 'Bawang', 'Toyo', 'Suka', 'Paminta', 'Laurel'],
  'sinigang_baboy': [
    'Baboy', 'Kangkong', 'Labanos', 'Sitaw', 'Kamatis', 'Sibuyas', //
    'Siling haba', 'Sinigang mix',
  ],
  'sinigang_hipon': [
    'Hipon', 'Kangkong', 'Labanos', 'Sitaw', 'Kamatis', 'Sibuyas', //
    'Siling haba', 'Sinigang mix',
  ],
  'tinolang_manok': [
    'Manok', 'Sayote', 'Malunggay', 'Luya', 'Sibuyas', 'Bawang', 'Patis', //
  ],
  'nilagang_baka': [
    'Baka', 'Repolyo', 'Patatas', 'Pechay', 'Saging na saba', 'Sibuyas', //
    'Paminta', 'Patis',
  ],
  'bulalo': [
    'Bulalong baka', 'Mais', 'Repolyo', 'Pechay', 'Sibuyas', 'Paminta', //
    'Patis',
  ],
  'kare_kare': [
    'Buntot ng baka', 'Talong', 'Sitaw', 'Pechay', 'Puso ng saging', //
    'Sibuyas', 'Bawang', 'Peanut butter', 'Atsuete', 'Bagoong alamang',
  ],
  'kaldereta': [
    'Baka', 'Patatas', 'Carrots', 'Bell pepper', 'Sibuyas', 'Bawang', //
    'Liver spread', 'Keso', 'Tomato sauce',
  ],
  'mechado': [
    'Baka', 'Patatas', 'Carrots', 'Sibuyas', 'Bawang', 'Kalamansi', 'Toyo', //
    'Tomato sauce', 'Laurel',
  ],
  'menudo': [
    'Baboy', 'Atay ng baboy', 'Hotdog', 'Patatas', 'Carrots', 'Bell pepper', //
    'Sibuyas', 'Bawang', 'Tomato sauce',
  ],
  'afritada': [
    'Manok', 'Patatas', 'Carrots', 'Bell pepper', 'Sibuyas', 'Bawang', //
    'Tomato sauce',
  ],
  'bistek': ['Baka', 'Sibuyas', 'Kalamansi', 'Toyo', 'Paminta', 'Mantika'],
  'giniling': [
    'Giniling na baboy', 'Patatas', 'Carrots', 'Sibuyas', 'Bawang', 'Toyo', //
    'Tomato sauce',
  ],
  'lechon_kawali': ['Liempo', 'Bawang', 'Laurel', 'Paminta', 'Asin', 'Mantika'],
  'sisig': [
    'Maskara ng baboy', 'Atay ng manok', 'Sibuyas', 'Kalamansi', //
    'Siling labuyo', 'Toyo', 'Mayonnaise',
  ],
  'inihaw_liempo': [
    'Liempo',
    'Bawang',
    'Kalamansi',
    'Uling',
    'Toyo',
    'Paminta',
  ],
  'bicol_express': [
    'Baboy', 'Siling haba', 'Sibuyas', 'Bawang', 'Luya', 'Gata', //
    'Bagoong alamang',
  ],
  'binagoongan': [
    'Baboy', 'Talong', 'Kamatis', 'Sibuyas', 'Bawang', 'Suka', //
    'Bagoong alamang',
  ],
  'pritong_manok': [
    'Manok', 'Kalamansi', 'Harina', 'Asin', 'Paminta', 'Mantika', //
  ],
  'chicken_curry': [
    'Manok',
    'Patatas',
    'Carrots',
    'Bell pepper',
    'Sibuyas',
    'Bawang',
    'Gata', //
    'Curry powder',
  ],
  'inihaw_bangus': ['Bangus', 'Kamatis', 'Sibuyas', 'Kalamansi', 'Uling'],
  'daing_bangus': ['Bangus', 'Bawang', 'Suka', 'Paminta', 'Mantika'],
  'pritong_tilapia': ['Tilapia', 'Kalamansi', 'Asin', 'Mantika'],
  'ginataang_tilapia': [
    'Tilapia', 'Pechay', 'Luya', 'Sibuyas', 'Bawang', 'Siling haba', 'Gata', //
  ],
  'paksiw_isda': [
    'Isda', 'Talong', 'Ampalaya', 'Luya', 'Bawang', 'Siling haba', 'Suka', //
  ],
  'escabeche': [
    'Isda', 'Carrots', 'Bell pepper', 'Luya', 'Sibuyas', 'Suka', 'Asukal', //
    'Mantika',
  ],
  'pigar_pigar': [
    'Baka', 'Atay ng baka', 'Repolyo', 'Sibuyas', 'Toyo', 'Paminta', //
    'Mantika',
  ],
  'pinakbet': [
    'Baboy', 'Kalabasa', 'Talong', 'Ampalaya', 'Okra', 'Sitaw', 'Kamatis', //
    'Sibuyas', 'Bawang', 'Bagoong isda',
  ],
  'ginisang_munggo': [
    'Munggo', 'Baboy', 'Malunggay', 'Kamatis', 'Sibuyas', 'Bawang', 'Patis', //
  ],
  'chopsuey': [
    'Atay ng manok', 'Itlog ng pugo', 'Repolyo', 'Carrots', 'Cauliflower', //
    'Sayote', 'Bell pepper', 'Baby corn', 'Sibuyas', 'Bawang', 'Cornstarch',
    'Toyo',
  ],
  'kalabasa_sitaw': ['Hipon', 'Kalabasa', 'Sitaw', 'Sibuyas', 'Bawang', 'Gata'],
  'tortang_talong': ['Talong', 'Itlog', 'Sibuyas', 'Asin', 'Mantika'],
  'ampalaya_itlog': [
    'Ampalaya', 'Itlog', 'Kamatis', 'Sibuyas', 'Bawang', 'Mantika', //
  ],
  'ginisang_sayote': [
    'Sayote', 'Carrots', 'Giniling na baboy', 'Sibuyas', 'Bawang', 'Patis', //
  ],
  'tokwat_baboy': ['Tokwa', 'Baboy', 'Sibuyas', 'Suka', 'Toyo', 'Mantika'],

  // Merienda
  'pancit_canton': [
    'Pancit canton', 'Manok', 'Repolyo', 'Carrots', 'Baguio beans', //
    'Sibuyas', 'Bawang', 'Kalamansi', 'Toyo',
  ],
  'pancit_bihon': [
    'Bihon', 'Manok', 'Repolyo', 'Carrots', 'Baguio beans', 'Sibuyas', //
    'Bawang', 'Kalamansi', 'Toyo',
  ],
  'palabok': [
    'Bihon', 'Giniling na baboy', 'Hipon', 'Tinapa', 'Itlog', 'Chicharon', //
    'Dahon ng sibuyas', 'Bawang', 'Kalamansi', 'Atsuete', 'Cornstarch',
    'Patis',
  ],
  'sopas': [
    'Macaroni', 'Manok', 'Hotdog', 'Repolyo', 'Carrots', 'Sibuyas', 'Bawang', //
    'Gatas na evaporada',
  ],
  'turon': [
    'Saging na saba', 'Langka', 'Lumpia wrapper', 'Asukal na pula', //
    'Mantika',
  ],
  'banana_cue': [
    'Saging na saba', 'Barbecue stick', 'Asukal na pula', 'Mantika', //
  ],
  'kamote_cue': ['Kamote', 'Barbecue stick', 'Asukal na pula', 'Mantika'],
  'bilo_bilo': [
    'Malagkit na harina', 'Saging na saba', 'Kamote', 'Langka', 'Sago', //
    'Gata', 'Asukal',
  ],
  'biko': ['Malagkit na bigas', 'Gata', 'Asukal na pula'],
  'bibingka': [
    'Rice flour', 'Itlog', 'Itlog na maalat', 'Keso', 'Mantikilya', //
    'Dahon ng saging', 'Gata', 'Asukal', 'Baking powder',
  ],
  // Most families buy this one ready-made.
  'puto_calasiao': ['Puto Calasiao'],
  'lumpiang_togue': [
    'Togue', 'Tokwa', 'Carrots', 'Sibuyas', 'Bawang', 'Lumpia wrapper', //
    'Suka', 'Mantika',
  ],
};
