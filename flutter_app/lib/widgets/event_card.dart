import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/event_model.dart';
import '../state/app_state.dart';

class EventCard extends StatefulWidget {
  final EventModel event;
  final bool isRegistered;

  const EventCard({
    super.key,
    required this.event,
    required this.isRegistered,
  });

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool _isLoading = false;

  Future<void> _toggleRegistration() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.isRegistered) {
        await context.read<AppState>().unregisterFromEvent(widget.event.id);
      } else {
        await context.read<AppState>().registerForEvent(widget.event.id);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF374151)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Event Header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Title and Mode Badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.event.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.event.mode == 'online'
                            ? Colors.blue.withValues(alpha: 0.3)
                            : Colors.orange.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.event.mode.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: widget.event.mode == 'online'
                              ? Colors.blue
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                /// Creator Info
                Row(
                  children: [
                    if (widget.event.createdByImage != null)
                      CircleAvatar(
                        radius: 14,
                        backgroundImage: NetworkImage(widget.event.createdByImage!),
                      )
                    else
                      const CircleAvatar(
                        radius: 14,
                        child: Icon(Icons.person, size: 12),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'by ${widget.event.createdByName}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// Divider
          const Divider(
            color: Color(0xFF374151),
            height: 1,
            thickness: 1,
          ),

          /// Date, Location, Registrations
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Date
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Color(0xFF9CA3AF)),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.event.date.day}/${widget.event.date.month}/${widget.event.date.year}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                /// Location (if offline)
                if (widget.event.mode == 'offline' && widget.event.location != null)
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Color(0xFF9CA3AF)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.event.location!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                if (widget.event.mode == 'offline' && widget.event.location != null)
                  const SizedBox(height: 8),

                /// Registrations Count
                Text(
                  '${widget.event.registrations.length} registered',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF60A5FA),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          /// Reward (if available)
          if (widget.event.reward != null) ...[
            const Divider(
              color: Color(0xFF374151),
              height: 1,
              thickness: 1,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard, size: 14, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.event.reward!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],

          /// Tags
          if (widget.event.tags.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: widget.event.tags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF60A5FA),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          /// Register Button
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _toggleRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.isRegistered
                      ? Colors.grey.withValues(alpha: 0.3)
                      : const Color(0xFF4F46E5),
                  disabledBackgroundColor: Colors.grey.withValues(alpha: 0.2),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _isLoading
                      ? 'Loading...'
                      : widget.isRegistered
                          ? 'Registered ✓'
                          : 'Register Interest',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: widget.isRegistered ? Colors.white54 : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
