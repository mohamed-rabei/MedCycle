import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/egypt_data.dart';
import '../../core/widgets/unified_background.dart';
import '../../core/widgets/custom_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _selectedGovernorate;
  String? _selectedCity;
  bool _isLoading = false;
  bool _obscureText = true;

  final Map<String, List<String>> _egyptData = EgyptData.governoratesAndCities;

  void _register() async {
    // ... validation remains same ...
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.translate('required_field'))),
      );
      return;
    }

    if (_selectedGovernorate == null || _selectedCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.translate('required_field'))),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Call API
    final response = await ApiService.post("register", {
      "name": _nameController.text,
      "email": _emailController.text,
      "password": _passwordController.text,
      "password_confirmation": _passwordController.text,
      "role": "client", // Default role
      "phone": _phoneController.text,
      "governorate": _selectedGovernorate!,
      "city": _selectedCity!,
      "lat": "0.0", // Optional: Capture actual location if needed
      "lng": "0.0",
    });

    setState(() => _isLoading = false);

    if (response['success']) {
      final data = response['data'];
      final user = data['user'];
      final token = data['access_token'];

      // Set token in ApiService
      ApiService.setToken(token);

      // Save User Data & Token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setInt('userId', user['id']);
      await prefs.setString('userName', user['name'] ?? "");
      await prefs.setString('userEmail', user['email'] ?? "");
      await prefs.setString('userRole', user['role'] ?? "client");
      await prefs.setString('userPhone', user['phone'] ?? "");
      await prefs.setString('userGov', user['governorate'] ?? "");
      await prefs.setString('userCity', user['city'] ?? "");

      if (!mounted) return;
      // Navigate to Home
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message']),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  InputDecoration _buildNativeInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: Theme.of(context).inputDecorationTheme.labelStyle,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: AppColors.inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.background,
      body: UnifiedBackground(
        child: Column(
          children: [
            // 1. Top Brand Area (Header)
            SizedBox(
              height:
                  size.height * 0.25, // Slightly smaller header for Register
              width: double.infinity,
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new,
                              color: Colors.white),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppLocalizations.of(context)!
                              .translate('create_account'),
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 24, // Explicit size to fit better
                              ),
                        ),
                      ],
                    ),
                    Text(
                      AppLocalizations.of(context)!.translate('register'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.textDim,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Bottom Sheet Form
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Name
                      TextField(
                        controller: _nameController,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)!.translate('name'),
                            Icons.person_outline),
                      ),
                      const SizedBox(height: 16),

                      // Phone
                      TextField(
                        controller: _phoneController,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        keyboardType: TextInputType.phone,
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)!.translate('phone'),
                            Icons.phone_android_outlined),
                      ),
                      const SizedBox(height: 16),

                      // Email
                      TextField(
                        controller: _emailController,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        keyboardType: TextInputType.emailAddress,
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)!.translate('email'),
                            Icons.email_outlined),
                      ),
                      const SizedBox(height: 16),

                      // Password
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscureText,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        decoration: _buildNativeInputDecoration(
                                AppLocalizations.of(context)!
                                    .translate('password'),
                                Icons.lock_outline)
                            .copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureText
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textGrey,
                            ),
                            onPressed: () =>
                                setState(() => _obscureText = !_obscureText),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Governorate
                      DropdownButtonFormField<String>(
                        initialValue: _selectedGovernorate,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)!
                                .translate('governorate'),
                            Icons.location_on_outlined),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primary),
                        items: _egyptData.keys
                            .map((gov) => DropdownMenuItem(
                                  value: gov,
                                  child: Text(gov),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedGovernorate = val;
                            _selectedCity = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // City
                      DropdownButtonFormField<String>(
                        key: ValueKey(_selectedGovernorate),
                        initialValue: _selectedCity,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)!.translate('city'),
                            Icons.business_outlined),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primary),
                        items: (_selectedGovernorate == null
                                ? <String>[]
                                : _egyptData[_selectedGovernorate]!)
                            .map((city) => DropdownMenuItem(
                                  value: city,
                                  child: Text(city),
                                ))
                            .toList(),
                        onChanged: (val) => setState(() => _selectedCity = val),
                      ),
                      const SizedBox(height: 32),

                      // Action Button
                      CustomButton(
                        text: AppLocalizations.of(context)!
                            .translate('create_account'),
                        onPressed: _isLoading ? () {} : _register,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 24),

                      // Login Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppLocalizations.of(context)!
                                .translate('already_have_account')
                                .split('?')[0],
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 14),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              AppLocalizations.of(context)!.translate('login'),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: AppColors.primary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
