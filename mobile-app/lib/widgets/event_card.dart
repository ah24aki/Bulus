import 'package:flutter/material.dart';
import '../models/event.dart';
import '../theme.dart';
import '../utils.dart';

// Listelerde kullanılan etkinlik kartı
class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;
  final Widget? bottom;

  const EventCard({super.key, required this.event, this.onTap, this.bottom});

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(event.category);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDF1F4)),
          boxShadow: const [
            BoxShadow(color: Color(0x140B2540), blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 58,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${event.startTime.day}',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        monthShort(event.startTime),
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.navy),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 14, color: AppColors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              event.address.isEmpty ? 'Konum haritada' : event.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: AppColors.grey),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (event.distanceKm != null)
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.mint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${event.distanceKm!.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0B6B6B)),
                              ),
                            ),
                          const Icon(Icons.access_time, size: 13, color: AppColors.grey),
                          const SizedBox(width: 3),
                          Text(formatTime(event.startTime),
                              style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                          const SizedBox(width: 10),
                          const Icon(Icons.people_outline, size: 14, color: AppColors.grey),
                          const SizedBox(width: 3),
                          Text('${event.attendeeCount}',
                              style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (bottom != null) ...[
              const SizedBox(height: 10),
              bottom!,
            ],
          ],
        ),
      ),
    );
  }
}
