import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/contacts_controller.dart';
import '../models/contact.dart';
import '../widgets/contact_avatar.dart';

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({super.key, this.contact});

  final Contact? contact;

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _companyController;
  late final TextEditingController _addressController;
  late final TextEditingController _noteController;
  late final TextEditingController _avatarUrlController;

  bool _isFavorite = false;
  bool _isSaving = false;

  bool get _isEditing => widget.contact != null;

  @override
  void initState() {
    super.initState();
    final contact = widget.contact;
    _nameController = TextEditingController(text: contact?.name ?? '');
    _phoneController = TextEditingController(text: contact?.phoneNumber ?? '');
    _emailController = TextEditingController(text: contact?.email ?? '');
    _companyController = TextEditingController(text: contact?.company ?? '');
    _addressController = TextEditingController(text: contact?.address ?? '');
    _noteController = TextEditingController(text: contact?.note ?? '');
    _avatarUrlController = TextEditingController(
      text: contact?.avatarUrl ?? '',
    );
    _isFavorite = contact?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _isEditing;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWideForm = screenWidth >= 760;
    final heroIsCompact = screenWidth < 520;
    final previewContact = Contact(
      id: widget.contact?.id,
      name: _nameController.text.trim().isEmpty
          ? 'New Contact'
          : _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim().isEmpty
          ? '+1 555 0100'
          : _phoneController.text.trim(),
      email: _emailController.text.trim(),
      company: _companyController.text.trim(),
      address: _addressController.text.trim(),
      note: _noteController.text.trim(),
      avatarUrl: _avatarUrlController.text.trim(),
      isFavorite: _isFavorite,
      createdAt: widget.contact?.createdAt,
      updatedAt: widget.contact?.updatedAt,
    );

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Contact' : 'Add Contact')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Form(
                key: _formKey,
                child: Column(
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
                        padding: const EdgeInsets.all(24),
                        child: heroIsCompact
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ContactAvatar(
                                    contact: previewContact,
                                    radius: 34,
                                    enableHero: false,
                                  ),
                                  const SizedBox(height: 16),
                                  _FormHeroText(
                                    previewContact: previewContact,
                                    isEditing: isEditing,
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  ContactAvatar(
                                    contact: previewContact,
                                    radius: 34,
                                    enableHero: false,
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: _FormHeroText(
                                      previewContact: previewContact,
                                      isEditing: isEditing,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _FormSectionCard(
                      title: 'Basic information',
                      subtitle:
                          'Collect the essentials first for a clean profile.',
                      child: _ResponsiveFieldGroup(
                        isWide: isWideForm,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Please enter a contact name.';
                              }
                              return null;
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                          TextFormField(
                            controller: _phoneController,
                            decoration: const InputDecoration(
                              labelText: 'Phone number',
                              prefixIcon: Icon(Icons.call_outlined),
                            ),
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Please enter a phone number.';
                              }
                              return null;
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'Email address',
                              prefixIcon: Icon(Icons.mail_outline_rounded),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              final email = (value ?? '').trim();
                              if (email.isEmpty) {
                                return null;
                              }
                              final emailPattern = RegExp(
                                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                              );
                              if (!emailPattern.hasMatch(email)) {
                                return 'Enter a valid email address.';
                              }
                              return null;
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _FormSectionCard(
                      title: 'Work and context',
                      subtitle:
                          'Add richer details so the record feels complete.',
                      child: Column(
                        children: [
                          _ResponsiveFieldGroup(
                            isWide: isWideForm,
                            children: [
                              TextFormField(
                                controller: _companyController,
                                decoration: const InputDecoration(
                                  labelText: 'Company or tag',
                                  prefixIcon: Icon(
                                    Icons.business_center_outlined,
                                  ),
                                ),
                                textInputAction: TextInputAction.next,
                                onChanged: (_) => setState(() {}),
                              ),
                              TextFormField(
                                controller: _avatarUrlController,
                                decoration: const InputDecoration(
                                  labelText: 'Avatar image URL',
                                  prefixIcon: Icon(Icons.image_outlined),
                                ),
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  final avatarUrl = (value ?? '').trim();
                                  if (avatarUrl.isEmpty) {
                                    return null;
                                  }
                                  final uri = Uri.tryParse(avatarUrl);
                                  if (uri == null ||
                                      !uri.hasScheme ||
                                      uri.host.isEmpty) {
                                    return 'Enter a valid image URL.';
                                  }
                                  return null;
                                },
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                              labelText: 'Address',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            textInputAction: TextInputAction.next,
                            maxLines: 2,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _noteController,
                            decoration: const InputDecoration(
                              labelText: 'Notes',
                              prefixIcon: Icon(Icons.sticky_note_2_outlined),
                            ),
                            minLines: 3,
                            maxLines: 5,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: SwitchListTile.adaptive(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              value: _isFavorite,
                              onChanged: (value) =>
                                  setState(() => _isFavorite = value),
                              title: const Text('Mark as favorite'),
                              subtitle: const Text(
                                'Surface this person in the Favorites tab.',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _saveContact,
                        icon: _isSaving
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                isEditing
                                    ? Icons.save_outlined
                                    : Icons.person_add_alt_1_rounded,
                              ),
                        label: Text(
                          isEditing ? 'Save Changes' : 'Create Contact',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveContact() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final controller = context.read<ContactsController>();
    final draft = Contact(
      id: widget.contact?.id,
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      company: _companyController.text.trim(),
      address: _addressController.text.trim(),
      note: _noteController.text.trim(),
      avatarUrl: _avatarUrlController.text.trim(),
      isFavorite: _isFavorite,
      createdAt: widget.contact?.createdAt,
      updatedAt: DateTime.now(),
    );

    try {
      final saved = _isEditing
          ? await controller.updateContact(draft)
          : await controller.addContact(draft);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(saved);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}

class _FormHeroText extends StatelessWidget {
  const _FormHeroText({required this.previewContact, required this.isEditing});

  final Contact previewContact;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          previewContact.name,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          isEditing
              ? 'Update details and keep your directory polished and current.'
              : 'Create a polished contact profile with rich, real-world details.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF64748B)),
        ),
      ],
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _ResponsiveFieldGroup extends StatelessWidget {
  const _ResponsiveFieldGroup({required this.isWide, required this.children});

  final bool isWide;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            children[index],
            if (index != children.length - 1) const SizedBox(height: 14),
          ],
        ],
      );
    }

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: children
          .map((child) => SizedBox(width: 343, child: child))
          .toList(),
    );
  }
}
