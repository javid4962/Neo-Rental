import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _photoUrlController;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthController>(context, listen: false);
    final user = auth.currentUser;

    _nameController = TextEditingController(text: user?.fullName);
    _phoneController = TextEditingController(text: user?.phoneNumber);
    _photoUrlController = TextEditingController(text: user?.profileImage);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _onSave(AuthController authController) async {
    if (_formKey.currentState!.validate()) {
      await authController.updateProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        profileImage: _photoUrlController.text.trim().isNotEmpty
            ? _photoUrlController.text.trim()
            : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile details updated successfully.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Details'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quick guidance text
                Text(
                  'Update account information details.',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
                const Gap(32),

                // Full Name
                CustomTextField(
                  controller: _nameController,
                  labelText: 'Full Name',
                  hintText: 'John Doe',
                  prefixIcon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Full Name is required';
                    }
                    return null;
                  },
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),
                const Gap(16),

                // Phone
                CustomTextField(
                  controller: _phoneController,
                  labelText: 'Phone Number',
                  hintText: '+1 234 567 8900',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Phone number is required';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 100.ms, duration: 300.ms).slideY(begin: 0.1),
                const Gap(16),

                // Photo URL
                CustomTextField(
                  controller: _photoUrlController,
                  labelText: 'Avatar Image URL (Optional)',
                  hintText: 'https://images.unsplash.com/...',
                  prefixIcon: Icons.image_outlined,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _onSave(authController),
                ).animate().fadeIn(delay: 200.ms, duration: 300.ms).slideY(begin: 0.1),
                const Gap(40),

                // Save Action
                CustomButton(
                  text: 'SAVE DETAILS',
                  onPressed: () => _onSave(authController),
                ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.98, 0.98)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
