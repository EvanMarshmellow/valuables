import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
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
  final ImagePicker _imagePicker = ImagePicker();
  DateTime? _foundDate;
  TimeOfDay? _foundTime;
  File? _selectedImage;
  String? _selectedItemType;
  bool _dateError = false;
  bool _isSubmitting = false;

  static const List<String> _itemTypeSuggestions = [
    'Keys', 'Wallet', 'Phone', 'Laptop', 'Backpack',
    'Headphones', 'ID / Card', 'Glasses', 'Jewelry',
    'Clothing', 'Umbrella', 'Water Bottle', 'Airpods',
    'Watch', 'Book', 'Bike', 'Skateboard', 'Other',
  ];

  @override
  void dispose() {
    _itemTypeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (pickedDate == null || !mounted) return;

    final TimeOfDay? pickedTime = await _showScrollTimePicker();

    setState(() {
      _foundDate = pickedDate;
      _foundTime = pickedTime;
      _dateError = false;
    });
  }

  Future<TimeOfDay?> _showScrollTimePicker() async {
    final initial = _foundTime ?? TimeOfDay.now();
    int hour = initial.hourOfPeriod == 0 ? 12 : initial.hourOfPeriod;
    int minute = initial.minute;
    bool isAm = initial.period == DayPeriod.am;

    final hourController = FixedExtentScrollController(initialItem: hour - 1);
    final minuteController = FixedExtentScrollController(initialItem: minute);

    final result = await showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: 300,
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                        ),
                        const Text('Select Time', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                        TextButton(
                          onPressed: () {
                            final h = (isAm ? hour : (hour == 12 ? 12 : hour + 12)) % 24;
                            Navigator.pop(context, TimeOfDay(hour: h, minute: minute));
                          },
                          child: const Text('OK', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Wheels
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Selection highlight
                        Container(
                          height: 44,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Hour wheel
                            SizedBox(
                              width: 80,
                              child: ListWheelScrollView.useDelegate(
                                controller: hourController,
                                itemExtent: 44,
                                perspective: 0.003,
                                diameterRatio: 2.5,
                                physics: const FixedExtentScrollPhysics(),
                                onSelectedItemChanged: (i) => setModalState(() => hour = i + 1),
                                childDelegate: ListWheelChildLoopingListDelegate(
                                  children: List.generate(12, (i) => Center(
                                    child: Text('${i + 1}',
                                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                                  )),
                                ),
                              ),
                            ),
                            const Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            // Minute wheel
                            SizedBox(
                              width: 80,
                              child: ListWheelScrollView.useDelegate(
                                controller: minuteController,
                                itemExtent: 44,
                                perspective: 0.003,
                                diameterRatio: 2.5,
                                physics: const FixedExtentScrollPhysics(),
                                onSelectedItemChanged: (i) => setModalState(() => minute = i),
                                childDelegate: ListWheelChildLoopingListDelegate(
                                  children: List.generate(60, (i) => Center(
                                    child: Text(i.toString().padLeft(2, '0'),
                                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                                  )),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // AM/PM toggle
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: ['AM', 'PM'].map((period) {
                                final selected = (period == 'AM') == isAm;
                                return GestureDetector(
                                  onTap: () => setModalState(() => isAm = period == 'AM'),
                                  child: Container(
                                    width: 52,
                                    height: 36,
                                    margin: const EdgeInsets.symmetric(vertical: 2),
                                    decoration: BoxDecoration(
                                      color: selected ? Colors.black : Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(period,
                                      style: TextStyle(
                                        color: selected ? Colors.white : Colors.black,
                                        fontWeight: FontWeight.w600,
                                      )),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    hourController.dispose();
    minuteController.dispose();
    return result;
  }

  bool get _isMobileDevice =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            if (_isMobileDevice)
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Image', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() { _selectedImage = null; });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() { _selectedImage = File(pickedFile.path); });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_foundDate == null) {
      setState(() { _dateError = true; });
      return;
    }

    // TODO: remove hardcoded ID once auth is set up
    final userId = Supabase.instance.client.auth.currentUser?.id
        ?? 'c914e6df-3828-4039-ae1a-b6e75487e980';

    setState(() { _isSubmitting = true; });

    try {
      String? imageUrl;

      // Upload image to Supabase Storage if selected
      if (_selectedImage != null) {
        final fileExt = p.extension(_selectedImage!.path);
        final fileName = '${DateTime.now().millisecondsSinceEpoch}$fileExt';
        final filePath = '$userId/$fileName';

        await Supabase.instance.client.storage
            .from('item-images')
            .upload(filePath, _selectedImage!);

        imageUrl = Supabase.instance.client.storage
            .from('item-images')
            .getPublicUrl(filePath);
      }

      await Supabase.instance.client.from('found_item_pin').insert({
        'item_type': _itemTypeController.text.trim(),
        'item_description': _descriptionController.text.trim(),
        'date_found': _foundTime != null
            ? DateTime(_foundDate!.year, _foundDate!.month, _foundDate!.day,
                _foundTime!.hour, _foundTime!.minute).toIso8601String()
            : _foundDate!.toIso8601String(),
        'security_questions': {},
        'finder': userId,
        'flag': 'foundItem',
        if (imageUrl != null) 'image_url': imageUrl,
      });

      if (!mounted) return;

      // Clear form
      _formKey.currentState!.reset();
      _itemTypeController.clear();
      _descriptionController.clear();
      setState(() {
        _foundDate = null;
        _foundTime = null;
        _selectedImage = null;
        _selectedItemType = null;
      });

      await AddItemSuccessDialog.show(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add item: $e')),
      );
    } finally {
      if (mounted) {
        setState(() { _isSubmitting = false; });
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
          GestureDetector(
            onTap: _showImagePickerOptions,
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                image: _selectedImage != null
                    ? DecorationImage(
                        image: FileImage(_selectedImage!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _selectedImage == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, size: 40),
                        SizedBox(height: 8),
                        Text('Upload Image'),
                      ],
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),

          // Item Type with autocomplete
          Autocomplete<String>(
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text.isEmpty) {
                return _itemTypeSuggestions;
              }
              return _itemTypeSuggestions.where((type) => type
                  .toLowerCase()
                  .contains(textEditingValue.text.toLowerCase()));
            },
            onSelected: (String selection) {
              _itemTypeController.text = selection;
              setState(() { _selectedItemType = selection; });
            },
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
              // Sync external controller with autocomplete's internal controller
              controller.text = _itemTypeController.text;
              controller.addListener(() {
                _itemTypeController.text = controller.text;
              });
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: 'Item Type',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                onChanged: (value) {
                  setState(() { _selectedItemType = null; });
                },
                validator: (_) {
                  if (_itemTypeController.text.trim().isEmpty) {
                    return 'Please enter item type';
                  }
                  return null;
                },
              );
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        return ListTile(
                          title: Text(option),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              );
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
                            '${_foundTime != null ? ' at ${_foundTime!.format(context)}' : ''}'
                        : 'Found Date & Time',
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
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Submit', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}