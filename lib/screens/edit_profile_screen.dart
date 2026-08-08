import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.initialName,
    required this.initialVehicleName,
    required this.initialVehicleNumber,
  });

  final String initialName;
  final String initialVehicleName;
  final String initialVehicleNumber;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _vehicleNameController;
  late final TextEditingController _vehicleNumberController;
  late final TextEditingController _emailController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _nameController = TextEditingController(text: widget.initialName);
    _vehicleNameController = TextEditingController(text: widget.initialVehicleName);
    _vehicleNumberController = TextEditingController(text: widget.initialVehicleNumber);
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _vehicleNameController.dispose();
    _vehicleNumberController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User session is no longer available.')),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    try {
      final ref = FirebaseDatabase.instance.ref('aerofleet/users/${user.uid}');
      await ref.update({
        'name': _nameController.text.trim(),
        'vehicleName': _vehicleNameController.text.trim(),
        'vehicleNumber': _vehicleNumberController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile Updated Successfully')),
        );
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to update profile.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        ),
        title: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            children: [
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2E7D32), C.primary],
                    ),
                    border: Border.all(color: C.primary.withOpacity(0.4), width: 3),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _nameController.text.trim().isNotEmpty
                        ? _nameController.text.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).take(2).map((s) => s[0].toUpperCase()).join()
                        : 'D',
                    style: GoogleFonts.poppins(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Name',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: C.textSec,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Full name',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Name cannot be empty.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Text(
                'Email',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: C.textSec,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                enabled: false,
                style: GoogleFonts.poppins(fontSize: 14, color: C.textSec),
                decoration: const InputDecoration(
                  hintText: 'Email',
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Vehicle Name',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: C.textSec,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _vehicleNameController,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Enter vehicle name',
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Vehicle Number',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: C.textSec,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _vehicleNumberController,
                maxLength: 15,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Enter vehicle number',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.length > 15) {
                    return 'Vehicle number cannot exceed 15 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: C.primary,
                    foregroundColor: Colors.white,
                    textStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
