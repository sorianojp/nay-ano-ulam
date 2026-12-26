import 'dish_types.dart';

/// A dish that comes with the app. [key] never changes, so later versions can
/// find the dish even if the family renames it.
class StarterDish {
  const StarterDish(
    this.key,
    this.name,
    this.meals,
    this.mainIngredient,
    this.style,
  );

  final String key;
  final String name;
  final Set<Meal> meals;
  final MainIngredient mainIngredient;
  final CookingStyle style;
}

const _almusal = {Meal.almusal};
const _almusalMerienda = {Meal.almusal, Meal.merienda};
const _ulam = {Meal.tanghalian, Meal.hapunan};
const _merienda = {Meal.merienda};

const starterDishes = <StarterDish>[
  // Almusal (12)
  StarterDish('tapsilog', 'Tapsilog', _almusal, .baka, .prito),
  StarterDish('longsilog', 'Longsilog', _almusal, .baboy, .prito),
  StarterDish('tosilog', 'Tosilog', _almusal, .baboy, .prito),
  StarterDish('cornsilog', 'Cornsilog', _almusal, .baka, .ginisa),
  StarterDish('hotsilog', 'Hotsilog', _almusal, .iba, .prito),
  StarterDish('bangsilog', 'Bangsilog', _almusal, .isda, .prito),
  StarterDish('tuyo_sinangag', 'Tuyo at sinangag', _almusal, .isda, .prito),
  StarterDish('itlog_sinangag', 'Itlog at sinangag', _almusal, .itlog, .prito),
  StarterDish(
    'pandesal_itlog',
    'Pandesal at itlog',
    _almusal,
    .tinapay,
    .prito,
  ),
  StarterDish('champorado', 'Champorado', _almusalMerienda, .kanin, .iba),
  StarterDish('arroz_caldo', 'Arroz caldo', _almusalMerienda, .kanin, .sabaw),
  StarterDish('lugaw', 'Lugaw', _almusalMerienda, .kanin, .sabaw),

  // Ulam for tanghalian and hapunan (36)
  StarterDish('adobong_manok', 'Adobong manok', _ulam, .manok, .sarsa),
  StarterDish('adobong_baboy', 'Adobong baboy', _ulam, .baboy, .sarsa),
  StarterDish('sinigang_baboy', 'Sinigang na baboy', _ulam, .baboy, .sabaw),
  StarterDish('sinigang_hipon', 'Sinigang na hipon', _ulam, .seafood, .sabaw),
  StarterDish('tinolang_manok', 'Tinolang manok', _ulam, .manok, .sabaw),
  StarterDish('nilagang_baka', 'Nilagang baka', _ulam, .baka, .sabaw),
  StarterDish('bulalo', 'Bulalo', _ulam, .baka, .sabaw),
  StarterDish('kare_kare', 'Kare-kare', _ulam, .baka, .sarsa),
  StarterDish('kaldereta', 'Kalderetang baka', _ulam, .baka, .sarsa),
  StarterDish('mechado', 'Mechadong baka', _ulam, .baka, .sarsa),
  StarterDish('menudo', 'Menudo', _ulam, .baboy, .sarsa),
  StarterDish('afritada', 'Afritadang manok', _ulam, .manok, .sarsa),
  StarterDish('bistek', 'Bistek Tagalog', _ulam, .baka, .sarsa),
  StarterDish('giniling', 'Giniling na baboy', _ulam, .baboy, .ginisa),
  StarterDish('lechon_kawali', 'Lechon kawali', _ulam, .baboy, .prito),
  StarterDish('sisig', 'Pork sisig', _ulam, .baboy, .prito),
  StarterDish('inihaw_liempo', 'Inihaw na liempo', _ulam, .baboy, .ihaw),
  StarterDish('bicol_express', 'Bicol Express', _ulam, .baboy, .gata),
  StarterDish('binagoongan', 'Binagoongang baboy', _ulam, .baboy, .ginisa),
  StarterDish('pritong_manok', 'Pritong manok', _ulam, .manok, .prito),
  StarterDish('chicken_curry', 'Chicken curry', _ulam, .manok, .gata),
  StarterDish('inihaw_bangus', 'Inihaw na bangus', _ulam, .isda, .ihaw),
  StarterDish('daing_bangus', 'Daing na bangus', _ulam, .isda, .prito),
  StarterDish('pritong_tilapia', 'Pritong tilapia', _ulam, .isda, .prito),
  StarterDish('ginataang_tilapia', 'Ginataang tilapia', _ulam, .isda, .gata),
  StarterDish('paksiw_isda', 'Paksiw na isda', _ulam, .isda, .sabaw),
  StarterDish('escabeche', 'Escabeche', _ulam, .isda, .sarsa),
  StarterDish('pigar_pigar', 'Pigar-pigar', _ulam, .baka, .prito),
  StarterDish('pinakbet', 'Pinakbet', _ulam, .gulay, .ginisa),
  StarterDish(
    'ginisang_munggo',
    'Ginisang munggo',
    _ulam,
    .tokwaMunggo,
    .sabaw,
  ),
  StarterDish('chopsuey', 'Chopsuey', _ulam, .gulay, .ginisa),
  StarterDish(
    'kalabasa_sitaw',
    'Ginataang kalabasa at sitaw',
    _ulam,
    .gulay,
    .gata,
  ),
  StarterDish('tortang_talong', 'Tortang talong', _ulam, .gulay, .prito),
  StarterDish(
    'ampalaya_itlog',
    'Ginisang ampalaya at itlog',
    _ulam,
    .gulay,
    .ginisa,
  ),
  StarterDish('ginisang_sayote', 'Ginisang sayote', _ulam, .gulay, .ginisa),
  StarterDish('tokwat_baboy', "Tokwa't baboy", _ulam, .tokwaMunggo, .prito),

  // Merienda (12)
  StarterDish('pancit_canton', 'Pancit canton', _merienda, .noodles, .ginisa),
  StarterDish('pancit_bihon', 'Pancit bihon', _merienda, .noodles, .ginisa),
  StarterDish('palabok', 'Palabok', _merienda, .noodles, .sarsa),
  StarterDish('sopas', 'Sopas', _merienda, .noodles, .sabaw),
  StarterDish('turon', 'Turon', _merienda, .matamis, .prito),
  StarterDish('banana_cue', 'Banana cue', _merienda, .matamis, .prito),
  StarterDish('kamote_cue', 'Kamote cue', _merienda, .matamis, .prito),
  StarterDish('bilo_bilo', 'Ginataang bilo-bilo', _merienda, .matamis, .gata),
  StarterDish('biko', 'Biko', _merienda, .matamis, .gata),
  StarterDish('bibingka', 'Bibingka', _merienda, .matamis, .iba),
  StarterDish('puto_calasiao', 'Puto Calasiao', _merienda, .matamis, .iba),
  StarterDish('lumpiang_togue', 'Lumpiang togue', _merienda, .gulay, .prito),
];
