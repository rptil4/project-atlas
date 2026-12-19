import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/auth_state.dart';
import 'profile_avatar.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _occupationController = TextEditingController();
  final _cityController = TextEditingController();

  String? _dateOfBirth;
  String _profileAvatar = 'woman';
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _nameController.text = prefs.getString('profile_name') ?? '';
      _emailController.text = prefs.getString('profile_email') ?? '';
      _phoneController.text = prefs.getString('profile_phone') ?? '';
      _occupationController.text = prefs.getString('profile_occupation') ?? '';
      _cityController.text = prefs.getString('profile_city') ?? '';
      _dateOfBirth = prefs.getString('profile_dob');
      _profileAvatar = prefs.getString('profile_avatar') ?? 'woman';
      _loading = false;
    });
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out of Shiru?'),
        content: const Text('Your account data will remain safely stored online.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (confirmed != true) return;
    await AuthService().logout();
    AtlasAuthState.authenticated.value = false;
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _selectDate() async {
    DateTime initialDate = DateTime(1995);

    if (_dateOfBirth != null) {
      final parts = _dateOfBirth!.split('-');

      if (parts.length == 3) {
        initialDate = DateTime(
          int.tryParse(parts[2]) ?? 1995,
          int.tryParse(parts[1]) ?? 1,
          int.tryParse(parts[0]) ?? 1,
        );
      }
    }

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      helpText: 'Select your date of birth',
    );

    if (selected == null) return;

    setState(() {
      _dateOfBirth =
          '${selected.day.toString().padLeft(2, '0')}-'
          '${selected.month.toString().padLeft(2, '0')}-'
          '${selected.year}';
    });
  }

  Future<void> _saveDetails() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('profile_name', _nameController.text.trim());
    await prefs.setString('profile_avatar', _profileAvatar);
    // Keep the legacy preference in sync for older screens/builds.
    await prefs.setString('profile_emoji', ProfileAvatar.emojiFor(_profileAvatar));

    await prefs.setString('profile_email', _emailController.text.trim());

    await prefs.setString('profile_phone', _phoneController.text.trim());

    await prefs.setString(
      'profile_occupation',
      _occupationController.text.trim(),
    );

    await prefs.setString('profile_city', _cityController.text.trim());

    if (_dateOfBirth != null) {
      await prefs.setString('profile_dob', _dateOfBirth!);
    }

    if (!mounted) return;

    setState(() {
      _saving = false;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Personal details saved')));

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _occupationController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF167D7F), width: 2),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Personal Details')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              Center(
                child: Column(
                  children: [
                    ProfileAvatar(
                      avatarId: _profileAvatar,
                      size: 92,
                      showBorder: true,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Choose your profile picture',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: ProfileAvatar.options.map((option) {
                        final selected = _profileAvatar == option.id;
                        return InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => setState(() => _profileAvatar = option.id),
                          child: Container(
                            width: 92,
                            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFFE3F3F0) : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected ? const Color(0xFF167D7F) : const Color(0xFFE2EAE8),
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                ProfileAvatar(avatarId: option.id, size: 48),
                                const SizedBox(height: 5),
                                Text(
                                  option.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              _sectionTitle('Basic information'),

              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(
                  'Full name',
                  Icons.person_outline_rounded,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration('Email', Icons.email_outlined),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your email';
                  }

                  if (!value.contains('@')) {
                    return 'Enter a valid email';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Phone number', Icons.phone_outlined),
              ),

              _sectionTitle('Additional information'),

              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: _decoration('Date of birth', Icons.cake_outlined),
                  child: Text(
                    _dateOfBirth ?? 'Select date',
                    style: TextStyle(
                      color: _dateOfBirth == null ? Colors.grey.shade600 : null,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _occupationController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(
                  'Occupation',
                  Icons.work_outline_rounded,
                ),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _cityController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration('City', Icons.location_city_outlined),
              ),

              const SizedBox(height: 30),

              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  minimumSize: const Size.fromHeight(50),
                ),
              ),

              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _saveDetails,
                  icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Saving...' : 'Save details'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF167D7F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
