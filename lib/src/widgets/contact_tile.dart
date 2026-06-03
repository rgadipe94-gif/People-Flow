import 'package:flutter/material.dart';

import '../models/contact.dart';
import 'contact_avatar.dart';

enum ContactMenuAction { view, edit, delete }

class ContactTile extends StatelessWidget {
  const ContactTile({
    super.key,
    required this.contact,
    required this.onTap,
    required this.onFavoriteToggle,
    required this.onCall,
    required this.onMenuSelected,
    this.isSelected = false,
  });

  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onCall;
  final ValueChanged<ContactMenuAction> onMenuSelected;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 430;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE6FFFB) : Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: isSelected ? colorScheme.primary : const Color(0xFFE2E8F0),
            ),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x140F172A),
                      blurRadius: 20,
                      offset: Offset(0, 14),
                    ),
                  ]
                : const [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 14 : 18,
                  vertical: isCompact ? 14 : 16,
                ),
                child: isCompact
                    ? _CompactContactTileContent(
                        contact: contact,
                        onCall: onCall,
                        onFavoriteToggle: onFavoriteToggle,
                        onMenuSelected: onMenuSelected,
                      )
                    : _RegularContactTileContent(
                        contact: contact,
                        onCall: onCall,
                        onFavoriteToggle: onFavoriteToggle,
                        onMenuSelected: onMenuSelected,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RegularContactTileContent extends StatelessWidget {
  const _RegularContactTileContent({
    required this.contact,
    required this.onCall,
    required this.onFavoriteToggle,
    required this.onMenuSelected,
  });

  final Contact contact;
  final VoidCallback onCall;
  final VoidCallback onFavoriteToggle;
  final ValueChanged<ContactMenuAction> onMenuSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        ContactAvatar(contact: contact, enableHero: true),
        const SizedBox(width: 14),
        Expanded(child: _ContactSummary(contact: contact)),
        const SizedBox(width: 12),
        IconButton.filledTonal(
          tooltip: 'Call contact',
          onPressed: onCall,
          icon: const Icon(Icons.call_rounded),
        ),
        const SizedBox(width: 6),
        IconButton(
          tooltip: contact.isFavorite
              ? 'Remove from favorites'
              : 'Add to favorites',
          onPressed: onFavoriteToggle,
          icon: Icon(
            contact.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
            color: contact.isFavorite ? colorScheme.tertiary : null,
          ),
        ),
        _ContactMenuButton(onMenuSelected: onMenuSelected),
      ],
    );
  }
}

class _CompactContactTileContent extends StatelessWidget {
  const _CompactContactTileContent({
    required this.contact,
    required this.onCall,
    required this.onFavoriteToggle,
    required this.onMenuSelected,
  });

  final Contact contact;
  final VoidCallback onCall;
  final VoidCallback onFavoriteToggle;
  final ValueChanged<ContactMenuAction> onMenuSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ContactAvatar(contact: contact, enableHero: true, radius: 24),
            const SizedBox(width: 12),
            Expanded(child: _ContactSummary(contact: contact)),
            const SizedBox(width: 8),
            _ContactMenuButton(onMenuSelected: onMenuSelected),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.tonalIcon(
              onPressed: onCall,
              icon: const Icon(Icons.call_rounded),
              label: const Text('Call'),
            ),
            OutlinedButton.icon(
              onPressed: onFavoriteToggle,
              icon: Icon(
                contact.isFavorite
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: contact.isFavorite ? colorScheme.tertiary : null,
              ),
              label: Text(contact.isFavorite ? 'Favorited' : 'Favorite'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ContactSummary extends StatelessWidget {
  const _ContactSummary({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                contact.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (contact.isFavorite)
              Icon(
                Icons.star_rounded,
                color: theme.colorScheme.tertiary,
                size: 18,
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          contact.phoneNumber,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF475569),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          contact.email.isEmpty
              ? (contact.company.isEmpty
                    ? 'No extra details yet'
                    : contact.company)
              : contact.email,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}

class _ContactMenuButton extends StatelessWidget {
  const _ContactMenuButton({required this.onMenuSelected});

  final ValueChanged<ContactMenuAction> onMenuSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ContactMenuAction>(
      onSelected: onMenuSelected,
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: ContactMenuAction.view,
          child: Text('View profile'),
        ),
        PopupMenuItem(
          value: ContactMenuAction.edit,
          child: Text('Edit contact'),
        ),
        PopupMenuItem(
          value: ContactMenuAction.delete,
          child: Text('Delete contact'),
        ),
      ],
    );
  }
}
