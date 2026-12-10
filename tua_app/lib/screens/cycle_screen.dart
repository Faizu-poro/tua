import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/cycle_content.dart';
import '../core/cycle_predictor.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';
import 'cycle_learn_tabs.dart';
import 'cycle_widgets.dart';

class CycleScreen extends StatelessWidget {
  const CycleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Cycle',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Track'),
              Tab(text: 'Phases'),
              Tab(text: 'Discharge'),
              Tab(text: 'Birth control'),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _TrackTab(),
                PhasesTab(),
                DischargeTab(),
                ContraceptionTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

RoundedRectangleBorder _cardShape() => RoundedRectangleBorder(borderRadius: BorderRadius.circular(22));

int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

class _TrackTab extends ConsumerStatefulWidget {
  const _TrackTab();

  @override
  ConsumerState<_TrackTab> createState() => _TrackTabState();
}

class _TrackTabState extends ConsumerState<_TrackTab> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  final Set<String> _symptoms = {};

  void _logStart(DateTime date) {
    final state = ref.read(tuaStateProvider);
    final corrected = state.logPeriodStart(date);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          corrected
              ? 'Updated the start date of that period to ${fmtDate(date)}.'
              : 'Period start saved: ${fmtDate(date)}. Stored privately on this phone.',
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2, now.month, now.day),
      lastDate: now,
      helpText: 'First day of your period',
    );
    if (picked != null && mounted) _logStart(picked);
  }

  void _dayTapped(DateTime day) {
    final state = ref.read(tuaStateProvider);
    final today = CyclePredictor.dateOnly(DateTime.now());
    final isFuture = day.isAfter(today);
    final isStart = state.periodStarts.any((s) => _key(s) == _key(day));

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fmtDate(day), style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (isFuture)
              const Text('You can log a period once it has started. Predicted days are shown lighter on the calendar.')
            else if (isStart) ...[
              const Text('This is marked as the first day of a period.'),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    state.removePeriodStart(day);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Remove this period start'),
                ),
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _logStart(day);
                  },
                  child: const Text('My period started on this day'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRemove(DateTime start) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove this period?'),
        content: Text('The period that started on ${fmtDate(start)} will be removed from your history and predictions.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
        ],
      ),
    );
    if (ok == true && mounted) ref.read(tuaStateProvider).removePeriodStart(start);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tuaStateProvider);
    final forecast = CyclePredictor.forecast(starts: state.periodStarts, periodLength: state.periodLength);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _predictionCard(forecast),
        if (forecast != null) ...[
          const SizedBox(height: 12),
          _todayCard(forecast),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: TuaColors.blush, foregroundColor: TuaColors.ink),
                onPressed: () => _logStart(DateTime.now()),
                child: const Text('Period started today'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: _pickDate, child: const Text('Pick a date')),
          ],
        ),
        const SizedBox(height: 12),
        _calendarCard(state, forecast),
        const SizedBox(height: 12),
        _periodLengthCard(state),
        const SizedBox(height: 12),
        _historyCard(state),
        const SizedBox(height: 12),
        _symptomCard(),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(
            'Predictions are estimates based on the periods you log. They can be off, especially with irregular cycles, '
            'and must never be used to prevent pregnancy. Your cycle data is stored encrypted on this phone only.',
            style: TextStyle(fontSize: 11, color: TuaColors.muted),
          ),
        ),
      ],
    );
  }

  Widget _predictionCard(CycleForecast? f) {
    if (f == null) {
      return Card(
        color: TuaColors.blush.withValues(alpha: 0.75),
        shape: _cardShape(),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TuaPill('NEXT PERIOD'),
              const SizedBox(height: 10),
              Text(
                'No prediction yet',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: TuaColors.ink),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tell Tua when your last period started and it will estimate your next one. The more periods you log, the better it gets.',
                style: TextStyle(color: TuaColors.ink),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _pickDate,
                child: const Text('Set my last period date'),
              ),
            ],
          ),
        ),
      );
    }

    final String headline;
    if (f.daysUntilNext > 1) {
      headline = 'Next period in ${f.daysUntilNext} days';
    } else if (f.daysUntilNext == 1) {
      headline = 'Next period tomorrow';
    } else if (f.daysUntilNext == 0) {
      headline = 'Your period is expected today';
    } else {
      final daysLate = -f.daysUntilNext;
      headline = daysLate == 1 ? 'Your period is 1 day late' : 'Your period is $daysLate days late';
    }

    return Card(
      color: TuaColors.blush.withValues(alpha: 0.75),
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const TuaPill('NEXT PERIOD'),
                const SizedBox(width: 8),
                TuaPill(f.lowConfidence ? 'Low confidence' : 'Based on ${f.completedCycles} cycles'),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              headline,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: TuaColors.ink),
            ),
            const SizedBox(height: 4),
            Text(
              'Expected ${fmtDate(f.expectedNext)} · likely between ${fmtShort(f.earliestNext)} and ${fmtShort(f.latestNext)}',
              style: const TextStyle(color: TuaColors.ink),
            ),
            const SizedBox(height: 10),
            Text('🌿 Ovulation (estimate): ${fmtDate(f.ovulation)}', style: const TextStyle(color: TuaColors.ink, fontSize: 13)),
            Text('🌱 Fertile window (estimate): ${fmtShort(f.fertileStart)} to ${fmtShort(f.fertileEnd)}',
                style: const TextStyle(color: TuaColors.ink, fontSize: 13)),
            const SizedBox(height: 8),
            Text(
              f.completedCycles == 0
                  ? 'Using a typical 28-day cycle for now. Log your next period to personalise this.'
                  : 'Average cycle: ${f.averageLength} days. '
                      '${f.lowConfidence ? 'Log a few more periods to make this more reliable.' : ''}',
              style: const TextStyle(color: TuaColors.muted, fontSize: 12),
            ),
            if (f.daysUntilNext < 0) ...[
              const SizedBox(height: 8),
              const Text(
                'Cycles can run late for many reasons, like stress, illness, travel or hormones. If pregnancy is possible, consider a test, '
                'and see a doctor if your periods are often irregular or very late.',
                style: TextStyle(color: TuaColors.ink, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _todayCard(CycleForecast f) {
    final guide = CycleContent.guideFor(f.cycleDay, f.averageLength);
    final color = phaseColor(f.phase);
    return Card(
      color: color.withValues(alpha: 0.6),
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TuaPill('${f.phase.label.toUpperCase()} PHASE · DAY ${f.cycleDay}'),
            const SizedBox(height: 10),
            const Text('Today you might feel', style: TextStyle(fontWeight: FontWeight.w700, color: TuaColors.ink)),
            Text(guide.feel, style: const TextStyle(color: TuaColors.ink)),
            const SectionLabel('Hormones'),
            Text(guide.hormones, style: const TextStyle(color: TuaColors.ink)),
            const SectionLabel('Common symptoms'),
            Text(guide.symptoms, style: const TextStyle(color: TuaColors.ink)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => DefaultTabController.of(context).animateTo(1),
              child: const Text('Learn more about this phase'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _calendarCard(TuaAppState state, CycleForecast? f) {
    final today = CyclePredictor.dateOnly(DateTime.now());
    final len = state.periodLength;

    final logged = <int>{};
    for (final s in state.periodStarts) {
      for (var i = 0; i < len; i++) {
        logged.add(_key(_addDays(s, i)));
      }
    }
    final predicted = <int>{};
    final ovulation = <int>{};
    final fertile = <int>{};
    if (f != null) {
      for (final u in f.upcomingStarts) {
        for (var i = 0; i < len; i++) {
          predicted.add(_key(_addDays(u, i)));
        }
        final ov = _addDays(u, -14);
        ovulation.add(_key(ov));
        for (var i = -5; i <= 1; i++) {
          fertile.add(_key(_addDays(ov, i)));
        }
      }
      predicted.removeAll(logged);
    }

    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final blanks = first.weekday - 1; // Monday first

    final cells = <Widget>[];
    for (var i = 0; i < blanks; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_month.year, _month.month, d);
      final k = _key(date);
      final isLogged = logged.contains(k);
      final isPredicted = predicted.contains(k);
      final isOvulation = ovulation.contains(k);
      final isFertile = fertile.contains(k);
      final isToday = k == _key(today);

      Color? fill;
      Border? border;
      if (isLogged) {
        fill = TuaColors.blush;
      } else if (isPredicted) {
        fill = TuaColors.blush.withValues(alpha: 0.25);
        border = Border.all(color: TuaColors.blush, width: 1.5);
      } else if (isOvulation) {
        fill = TuaColors.sage;
      } else if (isFertile) {
        fill = TuaColors.sage.withValues(alpha: 0.4);
      }
      if (isToday) border = Border.all(color: TuaColors.ink, width: 1.8);

      cells.add(
        GestureDetector(
          onTap: () => _dayTapped(date),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(12),
              border: border,
            ),
            child: Text(
              '$d',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fill == null ? null : TuaColors.ink,
              ),
            ),
          ),
        ),
      );
    }

    return Card(
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                ),
                Expanded(
                  child: Text(
                    '${monthNames[_month.month - 1]} ${_month.year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                ),
              ],
            ),
            Row(
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                  .map((l) => Expanded(child: Center(child: Text(l, style: const TextStyle(fontSize: 11, color: TuaColors.muted)))))
                  .toList(),
            ),
            const SizedBox(height: 6),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: cells,
            ),
            const SizedBox(height: 10),
            const Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _Legend(TuaColors.blush, 'Period'),
                _Legend(Color(0x40F7D6DC), 'Predicted period', outlined: true),
                _Legend(TuaColors.sage, 'Ovulation (est.)'),
                _Legend(Color(0x66CFE0CF), 'Fertile window (est.)'),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Tap a day to log or remove a period start.', style: TextStyle(fontSize: 11, color: TuaColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _periodLengthCard(TuaAppState state) {
    return Card(
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Typical period length', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('Used to draw your period on the calendar', style: TextStyle(fontSize: 12, color: TuaColors.muted)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: state.periodLength > 2 ? () => state.setPeriodLength(state.periodLength - 1) : null,
            ),
            Text('${state.periodLength} days', style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: state.periodLength < 10 ? () => state.setPeriodLength(state.periodLength + 1) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyCard(TuaAppState state) {
    final starts = state.periodStarts;
    final lengths = CyclePredictor.cycleLengthsFromStarts(starts);
    final recent = starts.reversed.take(6).toList();

    String statsLine;
    if (lengths.isEmpty) {
      statsLine = 'Log at least two periods to see your cycle length.';
    } else {
      final avg = (lengths.reduce((a, b) => a + b) / lengths.length).round();
      final shortest = lengths.reduce((a, b) => a < b ? a : b);
      final longest = lengths.reduce((a, b) => a > b ? a : b);
      statsLine = 'Average $avg days · shortest $shortest · longest $longest';
    }

    return Card(
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your period history', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            Text(statsLine, style: const TextStyle(fontSize: 12, color: TuaColors.muted)),
            const SizedBox(height: 6),
            if (recent.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Nothing logged yet.'),
              )
            else
              ...recent.map((s) {
                final idx = starts.indexOf(s);
                String sub;
                if (idx + 1 < starts.length) {
                  final gap = CyclePredictor.daysBetween(s, starts[idx + 1]);
                  sub = 'Cycle length: $gap days';
                } else {
                  sub = 'Current cycle';
                }
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(fmtDate(s)),
                  subtitle: Text(sub),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    tooltip: 'Remove',
                    onPressed: () => _confirmRemove(s),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _symptomCard() {
    const options = ['Cramps', 'Low energy', 'Headache', 'Bloating', 'Mood swings', 'Calm', 'Clear skin', 'Tender breasts'];
    return Card(
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How are you feeling today?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((s) {
                return FilterChip(
                  label: Text(s),
                  selected: _symptoms.contains(s),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _symptoms.add(s);
                    } else {
                      _symptoms.remove(s);
                    }
                  }),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label, {this.outlined = false});
  final Color color;
  final String label;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: outlined ? Border.all(color: TuaColors.blush, width: 1.5) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
