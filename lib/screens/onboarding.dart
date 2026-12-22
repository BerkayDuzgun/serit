import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  DateTime? date;
  int goal = 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.all(24), children: [
                const SizedBox(height: 24),
                Text('Şerit', style: context.t.displaySmall!.copyWith(fontSize: 52)),
                const SizedBox(height: 12),
                const RoadProgress(.7),
                const SizedBox(height: 20),
                Text('Ehliyet sınavına buradan hazırlan. Bütün sorular açık, internet gerekmez, üyelik yok.',
                    style: context.t.bodyLarge),
                const SizedBox(height: 28),
                Text('Sınavın ne zaman?', style: context.t.titleMedium),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await pickExamDate(context, date);
                    if (d != null) setState(() => date = d);
                  },
                  icon: const Icon(Icons.event_outlined),
                  label: Text(date == null ? 'Tarih seç (belli değilse geç)' : trDate(date!)),
                ),
                const SizedBox(height: 24),
                Text('Günde kaç soru çözmek istersin?', style: context.t.titleMedium),
                const SizedBox(height: 8),
                GoalPicker(value: goal, onChanged: (v) => setState(() => goal = v)),
                const SizedBox(height: 24),
                Text(
                    'Şerit bağımsız bir çalışma uygulamasıdır; Millî Eğitim Bakanlığı veya başka bir resmî kurumla bağlantısı yoktur.',
                    style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    AppStore.I.update(() {
                      AppStore.I
                        ..examDate = date
                        ..dailyGoal = goal
                        ..onboarded = true;
                    });
                    unawaited(Ads.init());
                  },
                  child: const Text('Çalışmaya başla'),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class GoalPicker extends StatelessWidget {
  const GoalPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 15, label: Text('15')),
            ButtonSegment(value: 30, label: Text('30')),
            ButtonSegment(value: 50, label: Text('50')),
            ButtonSegment(value: 100, label: Text('100')),
          ],
          selected: {value},
          showSelectedIcon: false,
          onSelectionChanged: (v) => onChanged(v.first),
        ),
      );
}

Future<DateTime?> pickExamDate(BuildContext context, DateTime? current) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: current != null && !current.isBefore(DateTime(now.year, now.month, now.day))
        ? current
        : now.add(const Duration(days: 14)),
    firstDate: now,
    lastDate: DateTime(now.year + 2, now.month, now.day),
    helpText: 'Sınav tarihi',
  );
}
