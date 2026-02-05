import 'package:flutter/material.dart';

class AddItemForm extends StatefulWidget {
  const AddItemForm({super.key});

  @override
  State<AddItemForm> createState() => _AddItemFormState();
}

class _AddItemFormState extends State<AddItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _itemTypeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _finderNameController = TextEditingController();
  DateTime? _foundDate;
  bool _dateError = false;

  @override
  void dispose() {
    _itemTypeController.dispose();
    _descriptionController.dispose();
    _finderNameController.dispose();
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

  void _submit() {
    if (!_formKey.currentState!.validate()) 
        return;
    if (_foundDate == null) {
      setState(() { _dateError = true; });
      return;
    }

    // TODO: call SupabaseService to add item
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item added successfully!')),
    );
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
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a description';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Finder Name
          TextFormField(
            controller: _finderNameController,
            decoration: InputDecoration(
              hintText: 'Finder Name',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter finder name';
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
                border: Border.all(color: _dateError ? Colors.red : Colors.grey.shade400),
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
              child: Text('Please select a date', style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
          const SizedBox(height: 24),

          // Submit
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Submit', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
