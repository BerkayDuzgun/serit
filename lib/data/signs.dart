import 'models.dart';

SignGroup signGroupOf(String id) => trafficSigns.firstWhere((s) => s.id == id).group;

const trafficSigns = <TrafficSign>[
  TrafficSign('T-1a', 'Sağa tehlikeli viraj', SignGroup.tehlike, 'x'),
];
