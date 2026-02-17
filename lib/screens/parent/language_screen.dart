// screens/settings/language_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/localization_service.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizationService = Provider.of<LocalizationService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('language'.tr()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildLanguageCard(
            context,
            code: 'fr',
            name: 'Français',
            flag: '🇫🇷',
            isSelected: localizationService.currentLanguageCode == 'fr',
          ),
          _buildLanguageCard(
            context,
            code: 'en',
            name: 'English',
            flag: '🇬🇧',
            isSelected: localizationService.currentLanguageCode == 'en',
          ),
          _buildLanguageCard(
            context,
            code: 'es',
            name: 'Español',
            flag: '🇪🇸',
            isSelected: localizationService.currentLanguageCode == 'es',
          ),
          _buildLanguageCard(
            context,
            code: 'ar',
            name: 'العربية',
            flag: '🇸🇦',
            isSelected: localizationService.currentLanguageCode == 'ar',
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageCard(
    BuildContext context, {
    required String code,
    required String name,
    required String flag,
    required bool isSelected,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.transparent,
          width: 2,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              flag,
              style: const TextStyle(fontSize: 30),
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: Colors.green, size: 30)
            : null,
        onTap: () async {
          final service = Provider.of<LocalizationService>(
            context, 
            listen: false,
          );
          await service.setLocale(code);
          if (context.mounted) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}