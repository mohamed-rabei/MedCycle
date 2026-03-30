import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/unified_background.dart';
import '../../core/widgets/custom_button.dart';
import 'dart:io';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final TextEditingController _medicineNameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _wasteCategory = 'أدوات حادة';
  String _medicineType = 'أقراص';
  String _medicineCondition = 'unused';

  final List<String> _categories = [
    'أدوات حادة',
    'أدوية منتهية',
    'مخلفات بيولوجية',
    'أخرى'
  ];

  final List<String> _medicineTypes = [
    'أقراص',
    'شراب',
    'حقن',
    'كريم / مرهم',
    'كبسولات',
    'أخرى'
  ];

  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String? _locationUrl;
  double? _lat;
  double? _lng;
  String? _city;
  String? _governorate;

  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() => _imageFile = pickedFile);
    }
  }

  Future<void> _getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("يرجى تفعيل خدمة الموقع (GPS)")));
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("تم رفض صلاحية الوصول للموقع")));
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text("صلاحية الموقع مرفوضة دائماً، يرجى تفعيلها من الإعدادات")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      Position? position;
      try {
        debugPrint("Attempting GPS location fetch...");
        position = await Geolocator.getCurrentPosition(
          locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 15),
            forceLocationManager: true, // More reliable on some Android devices
          ),
        );
      } catch (e) {
        debugPrint("GPS fetch failed, trying last known: $e");
        position = await Geolocator.getLastKnownPosition();
        if (position == null) {
          debugPrint("Searching for any position (low accuracy)...");
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 10),
            ),
          );
        }
      }

      final pos = position;
      if (pos == null) {
        throw Exception(
            "تعذر العثور على إحداثيات الموقع. تأكد من تشغيل الـ GPS ووجود إشارة.");
      }

      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _locationUrl = "https://www.google.com/maps?q=$_lat,$_lng";
      });

      // Reverse Geocoding in background
      try {
        List<Placemark> placemarks =
            await placemarkFromCoordinates(pos.latitude, pos.longitude)
                .timeout(const Duration(seconds: 8));

        if (placemarks.isNotEmpty) {
          setState(() {
            _city = placemarks[0].locality;
            _governorate = placemarks[0].administrativeArea;
          });
        }
      } catch (pe) {
        debugPrint("Geocoding failed: $pe");
        // We have coordinates, so we don't treat this as a fatal error
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("تم تحديد موقعك بنجاح"),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint("Final location error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            "خطأ في تحديد الموقع: ${e.toString().replaceAll('Exception:', '')}"),
        duration: const Duration(seconds: 5),
      ));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _submitRequest() async {
    if (_medicineNameController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _locationUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("يرجى إدخال اسم الدواء، الكمية، ومشاركة الموقع"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Ensure quantity is numeric
    if (double.tryParse(_quantityController.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("يرجى إدخال كمية صحيحة (أرقام فقط)"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final response = await ApiService.multipartPost(
      "orders",
      {
        "category": "أدوية", // Primary category for the system
        "medicine_type":
            _medicineType, // The specific type (Tablets, Syrup, etc.)
        "medicine_name": _medicineNameController.text,
        "quantity": _quantityController.text,
        "governorate": _governorate ?? "",
        "city": _city ?? "",
        "location_url": _locationUrl!,
        "notes": _notesController.text,
        "lat": _lat.toString(),
        "lng": _lng.toString(),
        "medicine_condition": _medicineCondition,
      },
      _imageFile,
    );

    setState(() => _isLoading = false);

    if (response['success']) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("تم إرسال الطلب بنجاح"),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      debugPrint("❌ Request Failed: ${response['message']}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              response['message'] ?? "خطأ في إرسال الطلب - تحقق من البيانات"),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  InputDecoration _buildNativeInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: Theme.of(context).inputDecorationTheme.labelStyle,
      floatingLabelStyle: const TextStyle(
          color: AppColors.primary, fontWeight: FontWeight.bold),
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
              height: size.height * 0.2, // Smaller header for sub-pages
              width: double.infinity,
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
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
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)
                              ?.translate('create_request') ??
                          "إنشاء طلب استلام",
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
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
                      _buildSectionHeader(
                          context,
                          Icons.delete_outline_rounded,
                          AppLocalizations.of(context)
                                  ?.translate('basic_services') ??
                              "بيانات المخلفات الطبية"),
                      const SizedBox(height: 20),

                      // Medicine Name
                      TextField(
                        controller: _medicineNameController,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)
                                    ?.translate('medicine_name') ??
                                "اسم الدواء",
                            Icons.medication_outlined),
                      ),
                      const SizedBox(height: 16),

                      // Medicine Type
                      DropdownButtonFormField<String>(
                        value: _medicineType,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)
                                    ?.translate('select_category') ??
                                "تصنيف الدواء",
                            Icons.category_outlined),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primary),
                        dropdownColor: Colors.white,
                        items: _medicineTypes.map((type) {
                          String label = type;
                          if (type == 'أقراص')
                            label = AppLocalizations.of(context)
                                    ?.translate('tablets') ??
                                'أقراص';
                          else if (type == 'شراب')
                            label = AppLocalizations.of(context)
                                    ?.translate('syrup') ??
                                'شراب';
                          else if (type == 'حقن')
                            label = AppLocalizations.of(context)
                                    ?.translate('injections') ??
                                'حقن';
                          else if (type == 'كريم / مرهم')
                            label = AppLocalizations.of(context)
                                    ?.translate('creams') ??
                                'كريم / مرهم';
                          else if (type == 'كبسولات')
                            label = AppLocalizations.of(context)
                                    ?.translate('capsules') ??
                                'كبسولات';
                          else if (type == 'أخرى')
                            label = AppLocalizations.of(context)
                                    ?.translate('other') ??
                                'أخرى';

                          return DropdownMenuItem(
                              value: type, child: Text(label));
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => _medicineType = val!),
                      ),
                      const SizedBox(height: 16),

                      // Quantity
                      TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)
                                    ?.translate('quantity') ??
                                "الكمية / عدد الوحدات",
                            Icons.format_list_numbered),
                      ),
                      const SizedBox(height: 16),

                      // Medicine Condition
                      DropdownButtonFormField<String>(
                        value: _medicineCondition,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        decoration: _buildNativeInputDecoration(
                            AppLocalizations.of(context)
                                    ?.translate('medicine_condition') ??
                                "حالة الدواء",
                            Icons.health_and_safety_outlined),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primary),
                        dropdownColor: Colors.white,
                        items: [
                          DropdownMenuItem(
                            value: 'unused',
                            child: Text(AppLocalizations.of(context)
                                    ?.translate('unused') ??
                                'غير مستخدم'),
                          ),
                          DropdownMenuItem(
                            value: 'expired',
                            child: Text(AppLocalizations.of(context)
                                    ?.translate('expired') ??
                                'منتهي الصلاحية'),
                          ),
                        ],
                        onChanged: (val) =>
                            setState(() => _medicineCondition = val!),
                      ),
                      const SizedBox(height: 16),

                      const SizedBox(height: 24),

                      // Image Section
                      _buildSectionHeader(
                          context, Icons.camera_alt_outlined, "صورة المخلفات"),
                      const SizedBox(height: 16),

                      InkWell(
                        onTap: _pickImage,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 150,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.inputBorder),
                            image: _imageFile != null
                                ? DecorationImage(
                                    image: kIsWeb
                                        ? NetworkImage(_imageFile!.path)
                                            as ImageProvider
                                        : FileImage(File(_imageFile!.path)),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _imageFile == null
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo_outlined,
                                        size: 40, color: AppColors.primary),
                                    SizedBox(height: 8),
                                    Text("اضغط لإلتقاط صورة",
                                        style: TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 32),

                      _buildSectionHeader(
                          context,
                          Icons.location_on_outlined,
                          AppLocalizations.of(context)?.translate('address') ??
                              "العنوان والموقع"),
                      const SizedBox(height: 16),

                      // Native Location Button
                      InkWell(
                        onTap: _getLocation,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 20),
                          decoration: BoxDecoration(
                            color: _locationUrl == null
                                ? AppColors.background // Light grey
                                : AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _locationUrl == null
                                  ? AppColors.inputBorder
                                  : AppColors.success,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _locationUrl == null
                                    ? Icons.my_location_rounded
                                    : Icons.check_circle_rounded,
                                color: _locationUrl == null
                                    ? AppColors.primary
                                    : AppColors.success,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _locationUrl == null
                                      ? (AppLocalizations.of(context)
                                              ?.translate('donate_now') ??
                                          "مشاركة موقعي الحالي")
                                      : (AppLocalizations.of(context)
                                              ?.translate('success') ??
                                          "تم تحديد الموقع بنجاح"),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: _locationUrl == null
                                            ? AppColors.textDark
                                            : AppColors.success,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (_city != null || _governorate != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline,
                                    color: AppColors.primary, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    "الموقع: ${_governorate ?? ''} - ${_city ?? ''}",
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 24),
                      TextField(
                        controller: _notesController,
                        maxLines: 3,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration: _buildNativeInputDecoration(
                                "ملاحظات إضافية (اختياري)",
                                Icons.note_alt_outlined)
                            .copyWith(alignLabelWithHint: true),
                      ),
                      const SizedBox(height: 48),

                      // Native Submit Button
                      CustomButton(
                        text: AppLocalizations.of(context)
                                ?.translate('submit_request') ??
                            "إرسال طلب الاستلام",
                        onPressed: _isLoading ? () {} : _submitRequest,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 24),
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

  Widget _buildSectionHeader(
      BuildContext context, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.secondary, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
        ),
      ],
    );
  }
}
