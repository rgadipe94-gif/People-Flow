import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/contacts_controller.dart';
import '../models/contact.dart';
import '../services/contact_launcher.dart';
import '../widgets/contact_avatar.dart';
import 'contact_form_screen.dart';

class ContactDetailScreen extends StatelessWidget {
  const ContactDetailScreen({super.key, required this.contactId});

  final int contactId;

  @override
  Widget build(BuildContext context) {
    return Consumer<ContactsController>(
      builder: (context, controller, _) {
        final contact = controller.contactById(contactId);
        if (contact == null) {
          return const Scaffold(
            body: Center(child: Text('This contact is no longer available.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Contact Profile'),
            actions: [
              IconButton(
                tooltip: 'Edit contact',
                onPressed: () => _openEditForm(context, contact),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete contact',
                onPressed: () => _deleteContact(context, contact),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ContactDetailContent(
                    contact: contact,
                    onCallPressed: () => _call(context, contact),
                    onEmailPressed: () => _email(context, contact),
                    onFavoritePressed: () => _toggleFavorite(context, contact),
                    onEditPressed: () => _openEditForm(context, contact),
                    onDeletePressed: () => _deleteContact(context, contact),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openEditForm(BuildContext context, Contact contact) async {
    await Navigator.of(context).push<Contact>(
      MaterialPageRoute(builder: (_) => ContactFormScreen(contact: contact)),
    );
  }

  Future<void> _toggleFavorite(BuildContext context, Contact contact) async {
    try {
      await context.read<ContactsController>().toggleFavorite(contact);
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _call(BuildContext context, Contact contact) async {
    try {
      await ContactLauncher.call(contact.phoneNumber);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _email(BuildContext context, Contact contact) async {
    try {
      await ContactLauncher.email(contact.email);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _deleteContact(BuildContext context, Contact contact) async {
    final confirmed = await showDeleteContactDialog(context, contact);
    if (!confirmed || !context.mounted) {
      return;
    }

    await context.read<ContactsController>().deleteContact(contact);
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${contact.name} was deleted.')));
    Navigator.of(context).pop();
  }
}

class ContactDetailContent extends StatelessWidget {
  const ContactDetailContent({
    super.key,
    required this.contact,
    required this.onCallPressed,
    required this.onEmailPressed,
    required this.onFavoritePressed,
    required this.onEditPressed,
    required this.onDeletePressed,
    this.embedded = false,
  });

  final Contact contact;
  final VoidCallback onCallPressed;
  final VoidCallback onEmailPressed;
  final VoidCallback onFavoritePressed;
  final VoidCallback onEditPressed;
  final VoidCallback onDeletePressed;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lastUpdated = DateFormat.yMMMd().add_jm().format(contact.updatedAt);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 520;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: [Color(0xFFF8FFFE), Color(0xFFF3F7FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Padding(
                padding: EdgeInsets.all(isCompact ? 20 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isCompact) ...[
                      Row(
                        children: [
                          ContactAvatar(
                            contact: contact,
                            radius: 36,
                            enableHero: !embedded,
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: contact.isFavorite
                                ? 'Remove from favorites'
                                : 'Add to favorites',
                            onPressed: onFavoritePressed,
                            icon: Icon(
                              contact.isFavorite
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: contact.isFavorite
                                  ? theme.colorScheme.tertiary
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        contact.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ContactAvatar(
                            contact: contact,
                            radius: 38,
                            enableHero: !embedded,
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Text(
                              contact.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            tooltip: contact.isFavorite
                                ? 'Remove from favorites'
                                : 'Add to favorites',
                            onPressed: onFavoritePressed,
                            icon: Icon(
                              contact.isFavorite
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: contact.isFavorite
                                  ? theme.colorScheme.tertiary
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    Text(
                      contact.company.isEmpty
                          ? 'Personal contact'
                          : contact.company,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF475569),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _MetaPill(
                          icon: Icons.schedule_rounded,
                          label: 'Updated $lastUpdated',
                          maxWidth: isCompact ? constraints.maxWidth - 40 : 260,
                        ),
                        _MetaPill(
                          icon: contact.isFavorite
                              ? Icons.star_rounded
                              : Icons.person_outline_rounded,
                          label: contact.isFavorite
                              ? 'Favorite contact'
                              : 'Saved contact',
                          maxWidth: isCompact ? constraints.maxWidth - 40 : 220,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: onCallPressed,
                          icon: const Icon(Icons.call_rounded),
                          label: const Text('Call'),
                        ),
                        OutlinedButton.icon(
                          onPressed: onEmailPressed,
                          icon: const Icon(Icons.mail_outline_rounded),
                          label: const Text('Email'),
                        ),
                        OutlinedButton.icon(
                          onPressed: onEditPressed,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                        TextButton.icon(
                          onPressed: onDeletePressed,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            _InfoCard(
              title: 'Contact details',
              children: [
                _InfoRow(
                  icon: Icons.call_outlined,
                  label: 'Phone',
                  value: contact.phoneNumber,
                ),
                _InfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: contact.email.isEmpty ? 'Not provided' : contact.email,
                ),
                _InfoRow(
                  icon: Icons.business_center_outlined,
                  label: 'Company',
                  value: contact.company.isEmpty
                      ? 'Not provided'
                      : contact.company,
                ),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: contact.address.isEmpty
                      ? 'Not provided'
                      : contact.address,
                ),
              ],
            ),
            const SizedBox(height: 18),
            _InfoCard(
              title: 'Notes',
              children: [
                Text(
                  contact.note.isEmpty
                      ? 'No notes yet. Add context like project details, family info, or reminders.'
                      : contact.note,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF334155),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.maxWidth,
  });

  final IconData icon;
  final String label;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF64748B)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> showDeleteContactDialog(
  BuildContext context,
  Contact contact,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Delete contact?'),
        content: Text(
          'Remove ${contact.name} from your directory? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
