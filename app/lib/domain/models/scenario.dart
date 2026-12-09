/// Practice situations from the lives of Arabs in Germany, growing with
/// the level («مواقف العرب في ألمانيا»).
final class Scenario {
  const new({
    required this.id,
    required this.titleAr,
    required this.titleDe,
    required this.level,
  });
  final String id;
  final String titleAr;
  final String titleDe;
  final String level;
}

const List<Scenario> scenarios = [
  Scenario(
    id: 'cafe',
    titleAr: 'تطلب في الكافيه',
    titleDe: 'Im Café',
    level: 'A1',
  ),
  Scenario(
    id: 'intro',
    titleAr: 'تعرّف نفسك',
    titleDe: 'Sich vorstellen',
    level: 'A1',
  ),
  Scenario(
    id: 'baeckerei',
    titleAr: 'في المخبز',
    titleDe: 'In der Bäckerei',
    level: 'A1',
  ),
  Scenario(
    id: 'arzt',
    titleAr: 'عند الدكتور',
    titleDe: 'Beim Arzt',
    level: 'A2',
  ),
  Scenario(
    id: 'wohnung',
    titleAr: 'معاينة شقة',
    titleDe: 'Wohnungsbesichtigung',
    level: 'A2',
  ),
  Scenario(
    id: 'auslaenderbehoerde',
    titleAr: 'في مكتب الأجانب',
    titleDe: 'Ausländerbehörde',
    level: 'B1',
  ),
  Scenario(
    id: 'jobcenter',
    titleAr: 'في الـ Jobcenter',
    titleDe: 'Jobcenter',
    level: 'B1',
  ),
  Scenario(
    id: 'vorstellung',
    titleAr: 'مقابلة شغل',
    titleDe: 'Vorstellungsgespräch',
    level: 'B1',
  ),
];

/// Scenarios open up to one level above the learner's goal start.
List<Scenario> scenariosFor(String level) {
  const order = ['A1', 'A2', 'B1', 'B2'];
  final max = order.indexOf(level).clamp(0, order.length - 1) + 1;
  return [
    for (final s in scenarios)
      if (order.indexOf(s.level) <= max) s,
  ];
}
