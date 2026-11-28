import 'subscription.dart';

DateTime _daysFromToday(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day).add(Duration(days: days));
}

List<Subscription> mockSubscriptions = [
  Subscription(
    id: 'sub_001',
    name: 'Netflix Premium',
    monthlyCost: 11790,
    nextBillingDate: _daysFromToday(12),
    logoAssetPath: 'assets/images/netflix.png',
    sharedWith: const ['Papá', 'Mamá'],
  ),
  Subscription(
    id: 'sub_002',
    name: 'Spotify Familiar',
    monthlyCost: 6290,
    nextBillingDate: _daysFromToday(3),
    logoAssetPath: 'assets/images/spotify.png',
    sharedWith: const ['Compañero 1', 'Compañero 2', 'Compañero 3'],
  ),
  Subscription(
    id: 'sub_003',
    name: 'AWS Cloud (EC2)',
    monthlyCost: 8500,
    nextBillingDate: _daysFromToday(20),
    logoAssetPath: 'assets/images/aws.png',
    sharedWith: const [],
  ),
  Subscription(
    id: 'sub_004',
    name: 'Gimnasio Smartfit Talca',
    monthlyCost: 16900,
    nextBillingDate: _daysFromToday(67),
    logoAssetPath: 'assets/images/gym.png',
    sharedWith: const [],
  ),
];