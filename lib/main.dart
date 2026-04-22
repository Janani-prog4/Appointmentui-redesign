import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      home: Scaffold(
        backgroundColor: Color(0xFFF7FAFC),
        body: Center(child: AttendeeCard()),
      ),
    ),
  );
}

class AttendeeCard extends StatefulWidget {
  const AttendeeCard({super.key});

  @override
  State<AttendeeCard> createState() => _AttendeeCardState();
}

class _AttendeeCardState extends State<AttendeeCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(
                      'https://th.bing.com/th/id/OIP.j29GgyeP429FXQxcIUQZdAHaHa?w=177&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Priya Sharma',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Manrope',
                            color: Color(0xFF1A202C),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2095F2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'SCHEDULED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF2F7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Color(0xFF4A5568),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Sun, Dec 14, 2025 12:00 PM',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4A5568),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFEDF2F7)),
          const SizedBox(height: 12),

          // Icons + Expand button
          Row(
            children: [
              const Tooltip(
                message: "Completed",
                child: Icon(
                  Icons.check_circle,
                  color: Color(0xFF77C583),
                  size: 24,
                ),
              ),
              const SizedBox(width: 20),
              const Tooltip(
                message: "Re-scheduled",
                child: Icon(
                  Icons.calendar_month,
                  color: Color(0xFF9B26AF),
                  size: 24,
                ),
              ),
              const SizedBox(width: 20),
              const Tooltip(
                message: "Canceled",
                child: Icon(Icons.cancel, color: Color(0xFF5E7B89), size: 24),
              ),
              const SizedBox(width: 20),
              const Tooltip(
                message: "No-Show",
                child: Icon(
                  Icons.notifications_off,
                  color: Color(0xFFFE3580),
                  size: 24,
                ),
              ),
              const Spacer(),

              // 🔽 Expand / Collapse Icon
              GestureDetector(
                onTap: () {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0, // rotate arrow
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(
                    Icons.expand_more,
                    color: Color(0xFF718096),
                    size: 24,
                  ),
                ),
              ),
            ],
          ),

          AnimatedCrossFade(
            firstChild: const SizedBox(),
            secondChild: Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Text(
                      "You've successfully registered for this event.",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }
}
