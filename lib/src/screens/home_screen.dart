import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/contacts_controller.dart';
import '../models/contact.dart';
import '../services/contact_launcher.dart';
import '../widgets/contact_tile.dart';
import 'contact_detail_screen.dart';
import 'contact_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _currentTabIndex = 0;
  int? _selectedContactId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ContactsController>(
      builder: (context, controller, _) {
        final contacts = _currentTabIndex == 0
            ? controller.filteredContacts
            : controller.favoriteContacts;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isCompactLayout = constraints.maxWidth < 640;
            final isWideLayout = constraints.maxWidth >= 980;
            final horizontalPadding = constraints.maxWidth < 380
                ? 12.0
                : constraints.maxWidth < 720
                ? 16.0
                : 20.0;

            final selectedContact = _resolveSelectedContact(
              contacts,
              isWideLayout,
            );
            final effectiveSelectedId = selectedContact?.id;

            return Scaffold(
              appBar: AppBar(
                title: const Text('PeopleFlow'),
                actions: [
                  IconButton(
                    tooltip: 'Refresh contacts',
                    onPressed: controller.isLoading
                        ? null
                        : controller.loadContacts,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              floatingActionButton: isCompactLayout
                  ? FloatingActionButton(
                      onPressed: _openCreateForm,
                      child: const Icon(Icons.person_add_alt_1_rounded),
                    )
                  : FloatingActionButton.extended(
                      onPressed: _openCreateForm,
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Add contact'),
                    ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _currentTabIndex,
                onDestinationSelected: (index) {
                  setState(() => _currentTabIndex = index);
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.people_outline_rounded),
                    selectedIcon: Icon(Icons.people_rounded),
                    label: 'Contacts',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.star_border_rounded),
                    selectedIcon: Icon(Icons.star_rounded),
                    label: 'Favorites',
                  ),
                ],
              ),
              body: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    8,
                    horizontalPadding,
                    0,
                  ),
                  child: isWideLayout
                      ? _WideHomeBody(
                          currentTabIndex: _currentTabIndex,
                          controller: controller,
                          contacts: contacts,
                          effectiveSelectedId: effectiveSelectedId,
                          selectedContact: selectedContact,
                          searchController: _searchController,
                          onSearchChanged: controller.setSearchQuery,
                          onClearSearch: () {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          },
                          onCreate: _openCreateForm,
                          onOpen: (contact) => setState(() {
                            _selectedContactId = contact.id;
                          }),
                          onFavoriteToggle: _toggleFavorite,
                          onCall: _callContact,
                          onEmail: _emailContact,
                          onEdit: _openEditForm,
                          onDelete: _deleteContact,
                          onMenuSelected: _handleMenuSelection,
                          onGoToContacts: () =>
                              setState(() => _currentTabIndex = 0),
                        )
                      : _NarrowHomeBody(
                          currentTabIndex: _currentTabIndex,
                          controller: controller,
                          contacts: contacts,
                          searchController: _searchController,
                          onSearchChanged: controller.setSearchQuery,
                          onClearSearch: () {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          },
                          onCreate: _openCreateForm,
                          onOpenDetails: _openContactDetails,
                          onFavoriteToggle: _toggleFavorite,
                          onCall: _callContact,
                          onMenuSelected: _handleMenuSelection,
                          onGoToContacts: () =>
                              setState(() => _currentTabIndex = 0),
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Contact? _resolveSelectedContact(List<Contact> contacts, bool isWideLayout) {
    if (contacts.isEmpty) {
      return null;
    }

    Contact? selected;
    final selectedContactId = _selectedContactId;
    if (selectedContactId != null) {
      for (final contact in contacts) {
        if (contact.id == selectedContactId) {
          selected = contact;
          break;
        }
      }
    }

    return selected ?? (isWideLayout ? contacts.first : null);
  }

  Future<void> _openCreateForm() async {
    final savedContact = await Navigator.of(context).push<Contact>(
      MaterialPageRoute(builder: (_) => const ContactFormScreen()),
    );

    if (!mounted || savedContact == null) {
      return;
    }

    setState(() => _selectedContactId = savedContact.id);
    _showSnackBar('${savedContact.name} added to your contacts.');
  }

  Future<void> _openEditForm(Contact contact) async {
    final savedContact = await Navigator.of(context).push<Contact>(
      MaterialPageRoute(builder: (_) => ContactFormScreen(contact: contact)),
    );

    if (!mounted || savedContact == null) {
      return;
    }

    setState(() => _selectedContactId = savedContact.id);
    _showSnackBar('${savedContact.name} was updated.');
  }

  Future<void> _openContactDetails(Contact contact) async {
    final contactId = contact.id;
    if (contactId == null) {
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ContactDetailScreen(contactId: contactId),
      ),
    );
  }

  Future<void> _toggleFavorite(Contact contact) async {
    try {
      final updated = await context.read<ContactsController>().toggleFavorite(
        contact,
      );
      _showSnackBar(
        updated.isFavorite
            ? '${updated.name} added to favorites.'
            : '${updated.name} removed from favorites.',
      );
    } catch (error) {
      _showSnackBar(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _deleteContact(Contact contact) async {
    final confirmed = await showDeleteContactDialog(context, contact);
    if (!confirmed || !mounted) {
      return;
    }

    await context.read<ContactsController>().deleteContact(contact);
    if (!mounted) {
      return;
    }

    if (_selectedContactId == contact.id) {
      setState(() => _selectedContactId = null);
    }
    _showSnackBar('${contact.name} was deleted.');
  }

  Future<void> _callContact(Contact contact) async {
    try {
      await ContactLauncher.call(contact.phoneNumber);
    } catch (error) {
      _showSnackBar(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _emailContact(Contact contact) async {
    try {
      await ContactLauncher.email(contact.email);
    } catch (error) {
      _showSnackBar(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _handleMenuSelection(
    Contact contact,
    ContactMenuAction action,
  ) async {
    switch (action) {
      case ContactMenuAction.view:
        await _openContactDetails(contact);
        return;
      case ContactMenuAction.edit:
        await _openEditForm(contact);
        return;
      case ContactMenuAction.delete:
        await _deleteContact(contact);
        return;
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _WideHomeBody extends StatelessWidget {
  const _WideHomeBody({
    required this.currentTabIndex,
    required this.controller,
    required this.contacts,
    required this.effectiveSelectedId,
    required this.selectedContact,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCreate,
    required this.onOpen,
    required this.onFavoriteToggle,
    required this.onCall,
    required this.onEmail,
    required this.onEdit,
    required this.onDelete,
    required this.onMenuSelected,
    required this.onGoToContacts,
  });

  final int currentTabIndex;
  final ContactsController controller;
  final List<Contact> contacts;
  final int? effectiveSelectedId;
  final Contact? selectedContact;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onCreate;
  final ValueChanged<Contact> onOpen;
  final ValueChanged<Contact> onFavoriteToggle;
  final ValueChanged<Contact> onCall;
  final ValueChanged<Contact> onEmail;
  final ValueChanged<Contact> onEdit;
  final ValueChanged<Contact> onDelete;
  final Future<void> Function(Contact contact, ContactMenuAction action)
  onMenuSelected;
  final VoidCallback onGoToContacts;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _HomeTopSection(
          currentTabIndex: currentTabIndex,
          controller: controller,
          contacts: contacts,
          searchController: searchController,
          onSearchChanged: onSearchChanged,
          onClearSearch: onClearSearch,
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: controller.isLoading
                ? const Center(
                    key: ValueKey('loading'),
                    child: CircularProgressIndicator(),
                  )
                : contacts.isEmpty
                ? _EmptyState(
                    key: const ValueKey('empty'),
                    title: currentTabIndex == 0
                        ? 'No contacts yet'
                        : 'No favorite contacts yet',
                    description: currentTabIndex == 0
                        ? 'Create your first contact and build your offline directory locally.'
                        : 'Mark the people you care about most with the star button.',
                    actionLabel: currentTabIndex == 0
                        ? 'Add contact'
                        : 'Go to Contacts',
                    onAction: currentTabIndex == 0 ? onCreate : onGoToContacts,
                  )
                : Row(
                    key: const ValueKey('wide'),
                    children: [
                      Expanded(
                        flex: 5,
                        child: _ContactsList(
                          contacts: contacts,
                          selectedContactId: effectiveSelectedId,
                          onOpen: onOpen,
                          onFavoriteToggle: onFavoriteToggle,
                          onCall: onCall,
                          onMenuSelected: onMenuSelected,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 6,
                        child: selectedContact == null
                            ? const _DetailPlaceholder()
                            : SingleChildScrollView(
                                child: ContactDetailContent(
                                  embedded: true,
                                  contact: selectedContact!,
                                  onCallPressed: () => onCall(selectedContact!),
                                  onEmailPressed: () =>
                                      onEmail(selectedContact!),
                                  onFavoritePressed: () =>
                                      onFavoriteToggle(selectedContact!),
                                  onEditPressed: () => onEdit(selectedContact!),
                                  onDeletePressed: () =>
                                      onDelete(selectedContact!),
                                ),
                              ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _NarrowHomeBody extends StatelessWidget {
  const _NarrowHomeBody({
    required this.currentTabIndex,
    required this.controller,
    required this.contacts,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCreate,
    required this.onOpenDetails,
    required this.onFavoriteToggle,
    required this.onCall,
    required this.onMenuSelected,
    required this.onGoToContacts,
  });

  final int currentTabIndex;
  final ContactsController controller;
  final List<Contact> contacts;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onCreate;
  final ValueChanged<Contact> onOpenDetails;
  final ValueChanged<Contact> onFavoriteToggle;
  final ValueChanged<Contact> onCall;
  final Future<void> Function(Contact contact, ContactMenuAction action)
  onMenuSelected;
  final VoidCallback onGoToContacts;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.loadContacts,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: CustomScrollView(
          key: ValueKey(
            'narrow-${controller.isLoading}-${contacts.length}-$currentTabIndex',
          ),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _HomeTopSection(
                currentTabIndex: currentTabIndex,
                controller: controller,
                contacts: contacts,
                searchController: searchController,
                onSearchChanged: onSearchChanged,
                onClearSearch: onClearSearch,
              ),
            ),
            if (controller.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (contacts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  title: currentTabIndex == 0
                      ? 'No contacts yet'
                      : 'No favorite contacts yet',
                  description: currentTabIndex == 0
                      ? 'Create your first contact and build your offline directory locally.'
                      : 'Mark the people you care about most with the star button.',
                  actionLabel: currentTabIndex == 0
                      ? 'Add contact'
                      : 'Go to Contacts',
                  onAction: currentTabIndex == 0 ? onCreate : onGoToContacts,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 110),
                sliver: SliverList.separated(
                  itemCount: contacts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return ContactTile(
                      contact: contact,
                      isSelected: false,
                      onTap: () => onOpenDetails(contact),
                      onFavoriteToggle: () => onFavoriteToggle(contact),
                      onCall: () => onCall(contact),
                      onMenuSelected: (action) =>
                          onMenuSelected(contact, action),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeTopSection extends StatelessWidget {
  const _HomeTopSection({
    required this.currentTabIndex,
    required this.controller,
    required this.contacts,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final int currentTabIndex;
  final ContactsController controller;
  final List<Contact> contacts;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _HeaderCard(
          currentTabIndex: currentTabIndex,
          contactCount: controller.contactCount,
          favoriteCount: controller.favoriteCount,
        ),
        const SizedBox(height: 18),
        _SearchPanel(
          controller: searchController,
          currentTabIndex: currentTabIndex,
          resultCount: contacts.length,
          query: controller.searchQuery,
          onChanged: onSearchChanged,
          onClear: onClearSearch,
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.currentTabIndex,
    required this.contactCount,
    required this.favoriteCount,
  });

  final int currentTabIndex;
  final int contactCount;
  final int favoriteCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heading = currentTabIndex == 0 ? 'All contacts' : 'Favorites';
    final subheading = currentTabIndex == 0
        ? 'A modern directory powered entirely by offline SQLite storage.'
        : 'Your quick-access circle for the people you reach most often.';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 560;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x261D4ED8),
                blurRadius: 24,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: -42,
                right: -26,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                bottom: -54,
                left: -22,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(isCompact ? 20 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        currentTabIndex == 0
                            ? 'SQLite stored locally'
                            : 'Priority people at a glance',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      heading,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(
                        subheading,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _MetricChip(label: 'Total', value: '$contactCount'),
                        _MetricChip(
                          label: 'Favorites',
                          value: '$favoriteCount',
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.offline_bolt_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isCompact ? 'Offline' : 'Offline ready',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({
    required this.controller,
    required this.currentTabIndex,
    required this.resultCount,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final int currentTabIndex;
  final int resultCount;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Search directory',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$resultCount ${currentTabIndex == 0 ? 'results' : 'favorites'}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Find people by name, phone, email, company, or address.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: 'Search by name, phone, email, or company',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactsList extends StatelessWidget {
  const _ContactsList({
    required this.contacts,
    required this.selectedContactId,
    required this.onOpen,
    required this.onFavoriteToggle,
    required this.onCall,
    required this.onMenuSelected,
  });

  final List<Contact> contacts;
  final int? selectedContactId;
  final ValueChanged<Contact> onOpen;
  final ValueChanged<Contact> onFavoriteToggle;
  final ValueChanged<Contact> onCall;
  final Future<void> Function(Contact contact, ContactMenuAction action)
  onMenuSelected;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<ContactsController>().loadContacts,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 110),
        itemCount: contacts.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final contact = contacts[index];
          return ContactTile(
            contact: contact,
            isSelected: contact.id != null && contact.id == selectedContactId,
            onTap: () => onOpen(contact),
            onFavoriteToggle: () => onFavoriteToggle(contact),
            onCall: () => onCall(contact),
            onMenuSelected: (action) => onMenuSelected(contact, action),
          );
        },
      ),
    );
  }
}

class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.contact_page_outlined,
                size: 54,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Select a contact to view the full profile.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    super.key,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.people_alt_outlined,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF64748B),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(actionLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
