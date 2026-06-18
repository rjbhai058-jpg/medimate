import 'package:flutter/material.dart';

class UserHeader extends StatelessWidget {
  final String title;
  final String name;
  final VoidCallback? onNotificationTap;

  const UserHeader({
    super.key,
    required this.title,
    required this.name,
    this.onNotificationTap,
  });

  String get initials {
    final parts = name.trim().split(' ');

    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }

    return parts.first[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: onNotificationTap,
            icon: const Icon(Icons.notifications_none_rounded, size: 26),
          ),

          const SizedBox(width: 6),

          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xffDDF1EA),
            child: Text(
              initials,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xff4B6A62),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
