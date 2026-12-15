// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../models/opportunity.dart';
import '../screens/detail_screen.dart';

class OpportunityCard extends StatelessWidget {
  final Opportunity item;
  const OpportunityCard({super.key, required this.item});
  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(item.deadline);
    return Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => DetailScreen(item: item))),
            child: Row(children: [
              SizedBox(
                  height: 132,
                  width: 116,
                  child: item.poster != null && item.poster!.isNotEmpty
                      ? Image.network(item.poster!,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.low,
                          errorBuilder: (_, __, ___) => _fallback())
                      : _fallback()),
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFEAF1FF),
                                    borderRadius: BorderRadius.circular(7)),
                                child: Text(
                                    item.scholarship
                                        ? 'BEASISWA'
                                        : ({
                                              'province': 'PROVINSI',
                                              'national': 'NASIONAL',
                                              'international': 'INTERNASIONAL'
                                            }[item.level] ??
                                            item.level.toUpperCase()),
                                    style: const TextStyle(
                                        color: blue,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900))),
                            const SizedBox(height: 9),
                            Text(item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: ink,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    height: 1.22)),
                            const SizedBox(height: 7),
                            Text(item.subtitle,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: const TextStyle(
                                    color: muted, fontSize: 11)),
                            const SizedBox(height: 11),
                            Row(children: [
                              const Icon(Icons.calendar_month_outlined,
                                  color: blue, size: 15),
                              const SizedBox(width: 5),
                              Flexible(
                                  child: Text(
                                      date != null
                                          ? DateFormat('dd MMM yyyy', 'id')
                                              .format(date)
                                          : item.deadline,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: blue,
                                          fontWeight: FontWeight.w800)))
                            ]),
                          ]))),
              const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(Icons.chevron_right_rounded, color: muted)),
            ])));
  }

  Widget _fallback() => Container(
      color: const Color(0xFF22469C),
      child: Icon(
          item.scholarship ? Icons.school_rounded : Icons.emoji_events_rounded,
          color: Colors.white,
          size: 44));
}
