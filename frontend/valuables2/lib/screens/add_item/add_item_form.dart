import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../models/found_item.dart';
import './add_item_success_dialog.dart';

class AddItemForm extends StatefulWidget {
  const AddItemForm({super.key});

  @override
  State<AddItemForm> createState() => _AddItemFormState();
}

class _AddItemFormState extends State<AddItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _itemTypeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _supabaseService = SupabaseService();
  DateTime? _foundDate;
  bool _dateError = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _itemTypeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _foundDate = picked;
        _dateError = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_foundDate == null) {
      setState(() {
        _dateError = true;
      });
      return;
    }

    if (!_supabaseService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to add an item.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Create FoundItem object
      final newItem = FoundItem(
        id: '', // Will be auto-generated
        userId: '', // Service will inject this
        xCoord: 0.0, // TODO: Add actual coordinates from map selection
        yCoord: 0.0, // TODO: Add actual coordinates from map selection
        itemDescription: _descriptionController.text.trim(),
        itemType: _itemTypeController.text.trim(),
        securityQuestions: [], // TODO: Add security questions if needed
        dateFound: _foundDate!,
        imageUrl: '', // TODO: Add image upload functionality
        createdAt: DateTime.now(),
        flag: 'foundItem',
      );

      // Use the service method - it will automatically inject user_id
      await _supabaseService.addFoundItem(newItem);

      if (!mounted) return;

      // Clear form
      _formKey.currentState!.reset();
      _itemTypeController.clear();
      _descriptionController.clear();
      setState(() {
        _foundDate = null;
      });

      await AddItemSuccessDialog.show(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add item: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Upload Image
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt, size: 40),
                SizedBox(height: 8),
                Text('Upload Image'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Item Type
          TextFormField(
            controller: _itemTypeController,
            decoration: InputDecoration(
              hintText: 'Item Type',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter item type';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Description
          TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(
              hintText: 'Description',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a description';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Found Date
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _dateError ? Colors.red : Colors.grey.shade400,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _foundDate != null
                        ? '${_foundDate!.month}/${_foundDate!.day}/${_foundDate!.year}'
                        : 'Found Date',
                    style: TextStyle(
                      color: _foundDate != null ? Colors.black : Colors.grey,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
          if (_dateError)
            const Padding(
              padding: EdgeInsets.only(top: 4, left: 12),
              child: Text(
                'Please select a date',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          const SizedBox(height: 24),

          // Submit
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Submit', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
