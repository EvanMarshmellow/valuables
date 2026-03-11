import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:image/image.dart' as img;
import './add_item_success_dialog.dart';
import './location_picker_screen.dart';

class AddItemForm extends StatefulWidget {
  const AddItemForm({super.key});

  @override
  State<AddItemForm> createState() => _AddItemFormState();
}

class _AddItemFormState extends State<AddItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _itemTypeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _securityQuestionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  DateTime? _foundDate;
  TimeOfDay? _foundTime;
  XFile? _selectedImage;
  LatLng? _selectedLocation;
  bool _dateError = false;
  bool _isSubmitting = false;
  bool _isLostItem = false;

  static const Map<String, List<String>> _questionSuggestions = {
    'Keys':        ['What color is the keychain?', 'How many keys are on the ring?', 'What type of keys (car/house/bike)?'],
    'Wallet':      ['What color is the wallet?', 'What brand is the wallet?', 'What cards are inside?'],
    'Phone':       ['What is the phone model?', 'What color is the phone case?', 'What is on the lock screen wallpaper?'],
    'Laptop':      ['What brand is the laptop?', 'Any stickers on the laptop?', 'What color is the laptop?'],
    'Backpack':    ['What color is the backpack?', 'What brand is it?', 'Any unique markings or patches?'],
    'Headphones':  ['What brand are the headphones?', 'What color are they?', 'Over-ear or in-ear?'],
    'ID / Card':   ['What name is on the card?', 'What type of ID/card is it?'],
    'Glasses':     ['What color is the frame?', 'What brand are the glasses?', 'Prescription or sunglasses?'],
    'Jewelry':     ['What type of jewelry is it?', 'What material (gold/silver/other)?', 'Any engravings or markings?'],
    'Clothing':    ['What size is the item?', 'What brand is it?', 'Any unique features or markings?'],
    'Watch':       ['What brand is the watch?', 'What color is the band?', 'Digital or analog?'],
    'Airpods':     ['What AirPods generation are they?', 'Do you have the charging case?'],
    'Book':        ['What is the title of the book?', 'Are there notes or highlights inside?'],
    'Skateboard':  ['What color is the deck?', 'What brand is it?', 'Any stickers on the board?'],
    'Umbrella':    ['What color is the umbrella?', 'What brand is it?', 'Any unique pattern?'],
    'Water Bottle':['What color is the bottle?', 'What brand is it?', 'Any stickers on it?'],
    'Bike':        ['What color is the bike?', 'What brand is it?', 'Any unique accessories or stickers?'],
  };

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
    _securityQuestionController.dispose();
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
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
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

  /// Laplacian variance blur detection.
  /// Returns true if the image is too blurry (variance below threshold).
  Future<bool> _isBlurry(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return false;

      // Resize for speed (max 200px wide)
      final resized = decoded.width > 200
          ? img.copyResize(decoded, width: 200)
          : decoded;
      final gray = img.grayscale(resized);

      final w = gray.width;
      final h = gray.height;
      final List<double> lap = [];

      for (int y = 1; y < h - 1; y++) {
        for (int x = 1; x < w - 1; x++) {
          final center = img.getLuminance(gray.getPixel(x, y));
          final top    = img.getLuminance(gray.getPixel(x, y - 1));
          final bottom = img.getLuminance(gray.getPixel(x, y + 1));
          final left   = img.getLuminance(gray.getPixel(x - 1, y));
          final right  = img.getLuminance(gray.getPixel(x + 1, y));
          lap.add((top + bottom + left + right - 4 * center).toDouble());
        }
      }

      final mean = lap.reduce((a, b) => a + b) / lap.length;
      final variance = lap.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b) / lap.length;

      return variance < 100; // threshold: below 100 = blurry
    } catch (_) {
      return false; // fail open — don't block upload on error
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (pickedFile == null) return;

      final blurry = await _isBlurry(pickedFile);
      if (!mounted) return;

      if (blurry) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Column(
              children: [
                Icon(Icons.blur_on, color: Colors.orange, size: 36),
                SizedBox(height: 8),
                Text('Blurry Photo', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
            content: const Text(
              'Photo is blurry, please try again!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Retake Photo'),
              ),
            ],
          ),
        );
        return; // always retake
      }

      setState(() { _selectedImage = pickedFile; });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  Future<LatLng> _getInitialLocation() async {
    const seattleDefault = LatLng(47.6062, -122.3321);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return seattleDefault;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return seattleDefault;
      }

      final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high)
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (e) {
      debugPrint('Could not get location: $e');
      return seattleDefault;
    }
  }

  Future<void> _openLocationPicker() async {
    final initial = _selectedLocation ?? await _getInitialLocation();
    if (!mounted) return;

    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(initialLocation: initial),
      ),
    );

    if (result != null && mounted) {
      setState(() => _selectedLocation = result);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_foundDate == null) {
      setState(() { _dateError = true; });
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to submit an item.')),
      );
      return;
    }

    setState(() { _isSubmitting = true; });

    try {
      String? imageUrl;

      if (_selectedImage != null) {
        final fileExt = p.extension(_selectedImage!.path);
        final fileName = '${DateTime.now().millisecondsSinceEpoch}$fileExt';
        final filePath = '$userId/$fileName';
        final bytes = await _selectedImage!.readAsBytes();

        await Supabase.instance.client.storage
            .from('item-images')
            .uploadBinary(filePath, bytes);

        imageUrl = Supabase.instance.client.storage
            .from('item-images')
            .getPublicUrl(filePath);
      }

      final dateTime = _foundTime != null
          ? DateTime(_foundDate!.year, _foundDate!.month, _foundDate!.day,
          _foundTime!.hour, _foundTime!.minute).toIso8601String()
          : _foundDate!.toIso8601String();

      if (_isLostItem) {
        await Supabase.instance.client.from('lost_item_pin').insert({
          'item_type': _itemTypeController.text.trim(),
          'item_description': _descriptionController.text.trim(),
          'date_lost': dateTime,
          'date_posted': DateTime.now().toIso8601String(),
          'security_questions': _securityQuestionController.text.trim().isNotEmpty
              ? {'question': _securityQuestionController.text.trim()}
              : {},
          'user_id': userId,
          'flag': 'lostItem',
          if (_selectedLocation != null) 'x_coord': _selectedLocation!.latitude,
          if (_selectedLocation != null) 'y_coord': _selectedLocation!.longitude,
          // ignore: use_null_aware_elements
          if (imageUrl != null) 'image_url': imageUrl,
        });
      } else {
        await Supabase.instance.client.from('found_item_pin').insert({
          'item_type': _itemTypeController.text.trim(),
          'item_description': _descriptionController.text.trim(),
          'date_found': dateTime,
          'security_questions': _securityQuestionController.text.trim().isNotEmpty
              ? {'question': _securityQuestionController.text.trim()}
              : {},
          'user_id': userId,
          'flag': 'foundItem',
          if (_selectedLocation != null) 'x_coord': _selectedLocation!.latitude,
          if (_selectedLocation != null) 'y_coord': _selectedLocation!.longitude,
          // ignore: use_null_aware_elements
          if (imageUrl != null) 'image_url': imageUrl,
        });
      }

      if (!mounted) return;

      _formKey.currentState!.reset();
      _itemTypeController.clear();
      _descriptionController.clear();
      _securityQuestionController.clear();
      setState(() {
        _foundDate = null;
        _foundTime = null;
        _selectedImage = null;
        _selectedLocation = null;
        _isLostItem = false;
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
          // Lost / Found toggle
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isLostItem = false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !_isLostItem ? Colors.black : Colors.transparent,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search,
                              size: 16,
                              color: !_isLostItem ? Colors.white : Colors.grey),
                          const SizedBox(width: 6),
                          Text('Found',
                              style: TextStyle(
                                color: !_isLostItem ? Colors.white : Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isLostItem = true),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _isLostItem ? Colors.black : Colors.transparent,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.help_outline,
                              size: 16,
                              color: _isLostItem ? Colors.white : Colors.grey),
                          const SizedBox(width: 6),
                          Text('Lost',
                              style: TextStyle(
                                color: _isLostItem ? Colors.white : Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Upload Image
          const Text('Photo',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _showImagePickerOptions,
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
                image: _selectedImage != null
                    ? DecorationImage(
                  image: kIsWeb
                      ? NetworkImage(_selectedImage!.path)
                      : FileImage(File(_selectedImage!.path)) as ImageProvider,
                  fit: BoxFit.cover,
                )
                    : null,
              ),
              child: _selectedImage == null
                  ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      size: 44, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text('Tap to add photo',
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 13)),
                ],
              )
                  : null,
            ),
          ),
          const SizedBox(height: 20),

          // Item Type
          const Text('Item Type',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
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
              _securityQuestionController.clear();
              setState(() => _itemTypeController.text = selection);
            },
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: 'e.g. Keys, Wallet, Phone...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                onChanged: (value) {
                  _securityQuestionController.clear();
                  setState(() => _itemTypeController.text = value);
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
          const SizedBox(height: 16),

          // Description
          const Text('Description',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Where did you find/lose it? Any details...',
              hintStyle: TextStyle(color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a description';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Verification Question
          if (_itemTypeController.text.trim().isNotEmpty) ...[
            Row(
              children: [
                const Text('Verification Question',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(width: 6),
                Text('optional',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Ask something only the owner would know to verify the claim.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 10),

            // Suggestion chips
            Builder(builder: (context) {
              final suggestions = _questionSuggestions[_itemTypeController.text.trim()] ?? [];
              if (suggestions.isEmpty) return const SizedBox.shrink();
              return Wrap(
                spacing: 8,
                runSpacing: 6,
                children: suggestions.map((q) {
                  final selected = _securityQuestionController.text == q;
                  return GestureDetector(
                    onTap: () {
                      _securityQuestionController.text = q;
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? Colors.black : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? Colors.black : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        q,
                        style: TextStyle(
                          fontSize: 12,
                          color: selected ? Colors.white : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
            const SizedBox(height: 10),

            // Free-text question field (plain TextField — not part of Form validation)
            TextField(
              controller: _securityQuestionController,
              decoration: InputDecoration(
                hintText: 'Or type your own question...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: _securityQuestionController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _securityQuestionController.clear();
                    setState(() {});
                  },
                )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
          ],

          // Date & Time
          Text(_isLostItem ? 'Date Lost' : 'Date Found',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _dateError ? Colors.red.shade50 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _dateError ? Colors.red : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 18,
                      color: _foundDate != null ? Colors.black : Colors.grey.shade400),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _foundDate != null
                          ? '${_foundDate!.month}/${_foundDate!.day}/${_foundDate!.year}'
                          '${_foundTime != null ? '  ·  ${_foundTime!.format(context)}' : ''}'
                          : 'Select date & time',
                      style: TextStyle(
                        color: _foundDate != null ? Colors.black : Colors.grey.shade400,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),
            ),
          ),
          if (_dateError)
            const Padding(
              padding: EdgeInsets.only(top: 4, left: 4),
              child: Text('Please select a date',
                  style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
          const SizedBox(height: 16),

          // Location
          const Text('Location',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _openLocationPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: _selectedLocation != null
                        ? Colors.black
                        : Colors.grey.shade400,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedLocation != null
                          ? '${_selectedLocation!.latitude.toStringAsFixed(5)}, '
                          '${_selectedLocation!.longitude.toStringAsFixed(5)}'
                          : 'Tap to set location on map',
                      style: TextStyle(
                        color: _selectedLocation != null
                            ? Colors.black
                            : Colors.grey.shade400,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Submit
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
                  : const Text('Submit',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}