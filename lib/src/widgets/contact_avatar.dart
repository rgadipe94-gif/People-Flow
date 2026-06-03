import 'package:flutter/material.dart';

import '../models/contact.dart';

class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.contact,
    this.radius = 26,
    this.enableHero = false,
  });

  final Contact contact;
  final double radius;
  final bool enableHero;

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(contact.name);
    final avatar = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            palette.$1.withValues(alpha: 0.95),
            palette.$1.withValues(alpha: 0.35),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: palette.$1,
        child: ClipOval(
          child: contact.avatarUrl.isEmpty
              ? Text(
                  contact.initials,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: palette.$2,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : Image.network(
                  contact.avatarUrl,
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        contact.initials,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: palette.$2,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );

    if (!enableHero) {
      return avatar;
    }

    return Hero(tag: contact.heroTag, child: avatar);
  }

  (Color, Color) _paletteFor(String seed) {
    const palettes = <(Color, Color)>[
      (Color(0xFFD1FAE5), Color(0xFF065F46)),
      (Color(0xFFDBEAFE), Color(0xFF1D4ED8)),
      (Color(0xFFFFEDD5), Color(0xFF9A3412)),
      (Color(0xFFFEE2E2), Color(0xFFB91C1C)),
      (Color(0xFFEDE9FE), Color(0xFF6D28D9)),
      (Color(0xFFE0F2FE), Color(0xFF0C4A6E)),
    ];

    final index =
        seed.runes.fold<int>(0, (value, rune) => value + rune) %
        palettes.length;
    return palettes[index];
  }
}
