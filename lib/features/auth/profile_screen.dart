import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/egypt_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/curved_header.dart';
import '../../core/widgets/staggered_list_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  String? _selectedGovernorate;
  String? _selectedCity;

  final Map<String, List<String>> _egyptData = EgyptData.governoratesAndCities;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedGov = prefs.getString('userGov');
    String? savedCity = prefs.getString('userCity');

    if (savedGov != null && !_egyptData.containsKey(savedGov)) {
      savedGov = null;
      savedCity = null;
    }

    if (savedGov != null && savedCity != null) {
      if (!(_egyptData[savedGov]?.contains(savedCity) ?? false)) {
        savedCity = null;
      }
    }

    setState(() {
      _nameController.text = prefs.getString('userName') ?? "";
      _emailController.text = prefs.getString('userEmail') ?? "";
      _phoneController.text = prefs.getString('userPhone') ?? "";
      _selectedGovernorate = savedGov;
      _selectedCity = savedCity;
    });
  }

  void _updateProfile() async {
    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');

    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("يجب تسجيل الدخول أولاً"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isLoading = false);
      return;
    }

    final response = await ApiService.post("users.php", {
      "action": "update_profile",
      "id": userId.toString(),
      "name": _nameController.text,
      "phone": _phoneController.text,
      "governorate": _selectedGovernorate ?? "",
      "city": _selectedCity ?? "",
    });

    if (response['success']) {
      await prefs.setString('userName', _nameController.text);
      await prefs.setString('userPhone', _phoneController.text);
      if (_selectedGovernorate != null) {
        await prefs.setString('userGov', _selectedGovernorate!);
      }
      if (_selectedCity != null) {
        await prefs.setString('userCity', _selectedCity!);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.translate('update_success')),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message']),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new,
                color: Colors.white, size: 20),
          ),
        ),
        title: Text(
          AppLocalizations.of(context)!.translate('profile'),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // 1. Header Background (Curved)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CurvedHeader(
              height: 320,
              child: SafeArea(
                child: Center(
                  child: _buildProfileHeader(),
                ),
              ),
            ),
          ),

          // 2. Content Form
          Padding(
            padding: const EdgeInsets.only(top: 280),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StaggeredListItem(
                          index: 0,
                          child: _buildTextField(
                            controller: _nameController,
                            label:
                                AppLocalizations.of(context)!.translate('name'),
                            icon: Icons.person_outline_rounded,
                          ),
                        ),
                        const SizedBox(height: 20),
                        StaggeredListItem(
                          index: 1,
                          child: _buildTextField(
                            controller: _phoneController,
                            label: AppLocalizations.of(context)!
                                .translate('phone'),
                            icon: Icons.phone_android_rounded,
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(height: 20),
                        StaggeredListItem(
                          index: 2,
                          child: _buildDropdown(
                            value: _selectedGovernorate,
                            label: AppLocalizations.of(context)!
                                .translate('governorate'),
                            icon: Icons.location_city_rounded,
                            items: _egyptData.keys.toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedGovernorate = val;
                                _selectedCity = null;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        StaggeredListItem(
                          index: 3,
                          child: _buildDropdown(
                            value: _selectedCity,
                            label:
                                AppLocalizations.of(context)!.translate('city'),
                            icon: Icons.map_outlined,
                            items: _selectedGovernorate == null
                                ? []
                                : _egyptData[_selectedGovernorate]!,
                            onChanged: (val) =>
                                setState(() => _selectedCity = val),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Language Switcher
                  StaggeredListItem(
                    index: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.language, color: AppColors.primary),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)!
                                  .translate('language'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                            ),
                          ),
                          Consumer<LocaleProvider>(
                            builder: (context, provider, child) {
                              return Switch(
                                value: provider.locale.languageCode == 'en',
                                activeThumbColor: AppColors.primary,
                                onChanged: (value) {
                                  final locale = value
                                      ? const Locale('en')
                                      : const Locale('ar');
                                  provider.setLocale(locale);
                                },
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppLocalizations.of(context)!.locale.languageCode ==
                                    'en'
                                ? "EN"
                                : "AR",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  StaggeredListItem(
                    index: 5,
                    child: CustomButton(
                      text: AppLocalizations.of(context)!
                          .translate('save_changes'),
                      onPressed: _isLoading ? () {} : _updateProfile,
                      isLoading: _isLoading,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3), width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child:
                  const Icon(Icons.person, size: 60, color: AppColors.primary),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.edit, size: 14, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _nameController.text.isNotEmpty ? _nameController.text : "المستخدم",
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          ),
          child: Text(
            _emailController.text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).inputDecorationTheme.labelStyle,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            hintText: label,
            hintStyle: TextStyle(color: Colors.grey[400]),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String label,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).inputDecorationTheme.labelStyle,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey(value),
          initialValue: value,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
          dropdownColor: Colors.white,
          icon: const Icon(Icons.expand_more_rounded, color: AppColors.primary),
          items: items
              .map((gov) => DropdownMenuItem(value: gov, child: Text(gov)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
