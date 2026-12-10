import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/cycle_content.dart';
import '../core/cycle_predictor.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';
import 'cycle_widgets.dart';

Color phaseColor(CyclePhase p) {
  switch (p) {
    case CyclePhase.menstrual:
      return TuaColors.blush;
    case CyclePhase.follicular:
      return TuaColors.sage;
    case CyclePhase.ovulatory:
      return TuaColors.butter;
    case CyclePhase.luteal:
      return TuaColors.lavender;
  }
}

RoundedRectangleBorder _cardShape() =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));

class _Disclaimer extends StatelessWidget {
  const _Disclaimer(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(text,
          style: const TextStyle(fontSize: 11, color: TuaColors.muted)),
    );
  }
}

// ---------------------------------------------------------------- Phases

class PhasesTab extends ConsumerStatefulWidget {
  const PhasesTab({super.key});

  @override
  ConsumerState<PhasesTab> createState() => _PhasesTabState();
}

class _PhasesTabState extends ConsumerState<PhasesTab> {
  int? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tuaStateProvider);
    final forecast = CyclePredictor.forecast(
        starts: state.periodStarts, periodLength: state.periodLength);
    final todayTemplateDay = forecast == null
        ? null
        : CycleContent.guideFor(forecast.cycleDay, forecast.averageLength).day;
    final selected = _selectedDay ?? todayTemplateDay ?? 1;
    final guide = CycleContent.days[selected - 1];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          shape: _cardShape(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Hormones across your cycle',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 10),
                HormoneChart(highlightDay: selected),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          shape: _cardShape(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Day by day',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  forecast == null
                      ? 'Tap a day of a typical 28-day cycle to see what is happening.'
                      : 'Tap a day. Your own day today is highlighted.',
                  style: const TextStyle(fontSize: 12, color: TuaColors.muted),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: CycleContent.days.map((d) {
                    final isSel = d.day == selected;
                    final isToday = d.day == todayTemplateDay;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDay = d.day),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: phaseColor(d.phase)
                              .withValues(alpha: isSel ? 1.0 : 0.45),
                          borderRadius: BorderRadius.circular(12),
                          border: isSel
                              ? Border.all(color: TuaColors.ink, width: 2)
                              : (isToday
                                  ? Border.all(
                                      color: TuaColors.ink,
                                      width: 1,
                                      strokeAlign: BorderSide.strokeAlignInside)
                                  : null),
                        ),
                        child: Text(
                          '${d.day}',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: TuaColors.ink),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: phaseColor(guide.phase).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Day ${guide.day} · ${guide.phase.emoji} ${guide.phase.label} phase',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      const SectionLabel('Hormones'),
                      Text(guide.hormones),
                      const SectionLabel('You might feel'),
                      Text(guide.feel),
                      const SectionLabel('Common symptoms'),
                      Text(guide.symptoms),
                    ],
                  ),
                ),
                const _Disclaimer(
                    'Based on a typical 28-day cycle with ovulation near day 14. Your own cycle may differ by several days.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 8, 4, 6),
          child: Text('THE FOUR PHASES',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: TuaColors.muted)),
        ),
        ...CycleContent.phases.map(
            (p) => _PhaseCard(info: p, isCurrent: forecast?.phase == p.phase)),
        const SizedBox(height: 6),
        Card(
          shape: _cardShape(),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Good to know',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                SizedBox(height: 8),
                Bullets(CycleContent.basics),
                SectionLabel('When to see a doctor'),
                Text(CycleContent.basicsHelp),
              ],
            ),
          ),
        ),
        const _Disclaimer(CycleContent.disclaimer),
      ],
    );
  }
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({required this.info, required this.isCurrent});
  final PhaseInfo info;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final color = phaseColor(info.phase);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: _cardShape(),
      child: ExpansionTile(
        initiallyExpanded: isCurrent,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading:
            CircleAvatar(backgroundColor: color, child: Text(info.phase.emoji)),
        title: Row(
          children: [
            Flexible(
                child: Text('${info.phase.label} phase',
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            if (isCurrent) ...[
              const SizedBox(width: 8),
              TuaPill('You are here', color: color),
            ],
          ],
        ),
        subtitle: Text('${info.tagline} · ${info.daysLabel}',
            style: const TextStyle(fontSize: 12)),
        children: [
          const SectionLabel("What's happening"),
          Text(info.whatsHappening),
          const SectionLabel('Hormones and their levels'),
          ...info.hormones.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(h.name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      TuaPill(h.level, color: color.withValues(alpha: 0.6)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(h.detail),
                  Text('Roughly: ${h.approx}',
                      style: const TextStyle(
                          fontSize: 11, color: TuaColors.muted)),
                ],
              ),
            ),
          ),
          const Text(
            'Numbers are approximate ranges from general references. Labs and people differ a lot.',
            style: TextStyle(fontSize: 11, color: TuaColors.muted),
          ),
          const SectionLabel('How you might feel'),
          Bullets(info.feel),
          const SectionLabel('Common symptoms'),
          Bullets(info.symptoms),
          const SectionLabel('Looking after yourself'),
          Bullets(info.selfCare),
          const SectionLabel('When to get help'),
          Text(info.whenToGetHelp),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Discharge

class DischargeTab extends StatelessWidget {
  const DischargeTab({super.key});

  Color _statusColor(DischargeStatus s) {
    switch (s) {
      case DischargeStatus.normal:
        return const Color(0xFF7FB98A);
      case DischargeStatus.watch:
        return const Color(0xFFF2B84B);
      case DischargeStatus.seeDoctor:
        return const Color(0xFFE5776F);
    }
  }

  String _statusLabel(DischargeStatus s) {
    switch (s) {
      case DischargeStatus.normal:
        return 'Usually normal';
      case DischargeStatus.watch:
        return 'Keep an eye on it';
      case DischargeStatus.seeDoctor:
        return 'See a doctor';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          color: TuaColors.sage.withValues(alpha: 0.6),
          shape: _cardShape(),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Understanding discharge',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: TuaColors.ink)),
                SizedBox(height: 8),
                Text(DischargeContent.intro,
                    style: TextStyle(color: TuaColors.ink)),
                SectionLabel('How to check'),
                Text(DischargeContent.howToCheck,
                    style: TextStyle(color: TuaColors.ink)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          shape: _cardShape(),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Through a typical cycle',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                SizedBox(height: 8),
                Bullets([
                  'Period (about days 1 to 5): bleeding, which may start red and end brown',
                  'After your period (about days 6 to 8): little or sticky discharge',
                  'Rising estrogen (about days 9 to 11): creamy, white or pale',
                  'Fertile days (about days 12 to 15): clear, watery, then stretchy egg-white',
                  'After ovulation (about days 16 to 28): thicker, sticky or creamy again, drier near your period',
                ]),
                SizedBox(height: 6),
                Text(
                    'Timing varies. Your own pattern matters more than these days.',
                    style: TextStyle(fontSize: 11, color: TuaColors.muted)),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 14, 4, 6),
          child: Text('WHAT YOU MIGHT SEE',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: TuaColors.muted)),
        ),
        ...DischargeContent.types.map(
          (d) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: _cardShape(),
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              leading: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                      color: _statusColor(d.status), shape: BoxShape.circle)),
              title: Text(d.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: Text(_statusLabel(d.status),
                  style: TextStyle(
                      fontSize: 12,
                      color: _statusColor(d.status),
                      fontWeight: FontWeight.w600)),
              children: [
                const SectionLabel('What it looks like'),
                Text(d.looks),
                const SectionLabel('When you might see it'),
                Text(d.when),
                const SectionLabel('What it can mean'),
                Text(d.meaning),
              ],
            ),
          ),
        ),
        Card(
          color: const Color(0xFFE5776F).withValues(alpha: 0.18),
          shape: _cardShape(),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('See a doctor or clinic if you notice',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                SizedBox(height: 8),
                Bullets(DischargeContent.seeDoctorWhen),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          shape: _cardShape(),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Looking after your vagina',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                SizedBox(height: 8),
                Bullets(DischargeContent.tips),
              ],
            ),
          ),
        ),
        const _Disclaimer(CycleContent.disclaimer),
      ],
    );
  }
}

// ---------------------------------------------------------------- Contraception

class ContraceptionTab extends StatefulWidget {
  const ContraceptionTab({super.key});

  @override
  State<ContraceptionTab> createState() => _ContraceptionTabState();
}

class _ContraceptionTabState extends State<ContraceptionTab> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final methods = ContraceptionContent.methods
        .where((m) => _filter == 'All' || m.category == _filter)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          color: TuaColors.lavender.withValues(alpha: 0.6),
          shape: _cardShape(),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Contraception basics',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: TuaColors.ink)),
                SizedBox(height: 8),
                Text(ContraceptionContent.disclaimer,
                    style: TextStyle(color: TuaColors.ink)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          shape: _cardShape(),
          child: const ExpansionTile(
            shape: Border(),
            collapsedShape: Border(),
            initiallyExpanded: true,
            tilePadding: EdgeInsets.symmetric(horizontal: 16),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 14),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text('Quick facts',
                style: TextStyle(fontWeight: FontWeight.w700)),
            children: [Bullets(ContraceptionContent.facts)],
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ContraceptionContent.categories
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _filter == c,
                      onSelected: (_) => setState(() => _filter = c),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        ...methods.map(_methodCard),
        const _Disclaimer(CycleContent.disclaimer),
      ],
    );
  }

  Widget _methodCard(ContraceptionMethod m) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: _cardShape(),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: Text(m.emoji, style: const TextStyle(fontSize: 24)),
        title: Text(m.name,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              TuaPill(m.category,
                  color: TuaColors.lavender.withValues(alpha: 0.7)),
              TuaPill(
                  m.protectsSti ? 'Protects against STIs' : 'No STI protection',
                  color: m.protectsSti
                      ? TuaColors.sage
                      : TuaColors.blush.withValues(alpha: 0.7)),
            ],
          ),
        ),
        children: [
          const SectionLabel('Typical failure rate (per 100 people per year)'),
          Text(m.typicalFailure,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SectionLabel('How it works'),
          Text(m.how),
          const SectionLabel('How you use it'),
          Text(m.use),
          const SectionLabel('Good things'),
          Bullets(m.pros),
          const SectionLabel('Things to think about'),
          Bullets(m.cons),
          if (m.note != null) ...[
            const SectionLabel('Good to know'),
            Text(m.note!),
          ],
        ],
      ),
    );
  }
}
