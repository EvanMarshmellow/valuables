import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import './add_item_success_dialog.dart';
import './location_picker_screen.dart';
import '../../services/matching_service.dart';
import '../../services/image_embedding_service.dart';
import '../../models/item_match.dart';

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
  File? _selectedImage;
  LatLng? _selectedLocation;
  bool _dateError = false;
  bool _locationError = false;
  bool _isSubmitting = false;
  bool _isLostItem = false;

  static const Map<String, List<String>> _questionSuggestions = {
    'Keys':        ['What does the largest key unlock?', 'Is there anything besides keys on the ring (e.g. fob, tag, charm)? Describe it.', 'What vehicle or lock does the key belong to?'],
    'Wallet':      ['What is stored in the innermost card slot?', 'Is there any cash inside? If so, what total amount or denominations?', 'What is the last 4 digits of any card inside?'],
    'Phone':       ['What is the contact name saved for your mom or dad?', 'Describe the wallpaper or lock screen image in detail.', 'Name one app visible on your home screen.'],
    'Laptop':      ['What is the username shown on the login screen?', 'What is the desktop wallpaper image?', 'Is there a sticker on it? What does it say or show?'],
    'Backpack':    ['What is inside the smallest front pocket?', 'Is there a name tag or label inside? What does it say?', 'Name one specific item that was inside when you lost it.'],
    'Headphones':  ['What device name do these headphones last paired with?', 'Is there a serial number on the inside of the ear cup or case? What are the last few digits?', 'Is there any personalized engraving or marking?'],
    'ID / Card':   ['What is the full name printed on the card?', 'What is the expiration date on the card?', 'What are the last 4 digits of the card number?'],
    'Glasses':     ['What is the prescription strength (e.g. -2.50)?', 'Is there a case? Describe it.', 'Are there any scratches? Where on the lens?'],
    'Jewelry':     ['Is there an inscription or engraving inside? What does it say?', 'Which finger or wrist do you wear it on?', 'Where was it purchased or given to you?'],
    'Clothing':    ['Is there a name written on the tag or label?', 'Describe any damage, stain, or unique wear on the item.', 'What size is shown on the inner label?'],
    'Watch':       ['Is there an engraving on the back of the watch? What does it say?', 'What time was roughly displayed when you last wore it?', 'Does the watch have a specific feature (e.g. date window, stopwatch)?'],
    'Airpods':     ['What is the device name your AirPods connect to?', 'Is there a name or emoji on the AirPods in your Bluetooth settings?', 'What are the last few characters of the serial number on the case?'],
    'Book':        ['Is your name written inside the front cover?', 'What page or chapter were you on when you lost it?', 'Are there any handwritten notes or highlights? Describe one.'],
    'Skateboard':  ['What brand are the trucks?', 'What wheel size or hardness?', 'Describe one specific sticker and where it is placed on the board.'],
    'Umbrella':    ['Is there a name or initials written on it? Where?', 'Describe the handle shape or color.', 'Is there any damage or repair to the umbrella?'],
    'Water Bottle':['Is there a name or text written on it? What does it say?', 'Describe the stickers on it (if any) in detail.', 'What liquid or residue was inside when you lost it?'],
    'Bike':        ['What is the serial number on the bike frame (under the bottom bracket)?', 'What gear was the bike left in?', 'Is there a lock, basket, or other accessory attached? Describe it.'],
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
      setState(() {
        _selectedLocation = result;
        _locationError = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_foundDate == null) {
      setState(() { _dateError = true; });
      return;
    }
    if (_selectedLocation == null) {
      setState(() { _locationError = true; });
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
      List<double>? imageEmbedding;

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

        // Generate CLIP embedding for image-based matching (fails silently).
        imageEmbedding = await ImageEmbeddingService.getEmbedding(_selectedImage!);
      }

      final dateTime = _foundTime != null
          ? DateTime(_foundDate!.year, _foundDate!.month, _foundDate!.day,
              _foundTime!.hour, _foundTime!.minute).toIso8601String()
          : _foundDate!.toIso8601String();

      final lostItemData = _isLostItem
          ? {
              'item_type': _itemTypeController.text.trim(),
              'item_description': _descriptionController.text.trim(),
              if (_selectedLocation != null) 'x_coord': _selectedLocation!.latitude,
              if (_selectedLocation != null) 'y_coord': _selectedLocation!.longitude,
              'date_lost': dateTime,
            }
          : null;

      if (_isLostItem) {
        await Supabase.instance.client.from('lost_item_pin').insert({
          'item_type': _itemTypeController.text.trim(),
          'item_description': _descriptionController.text.trim(),
          'date_lost': dateTime,
          'date_posted': DateTime.now().toIso8601String(),
          'security_questions': {},
          'security_questions': _securityQuestionController.text.trim().isNotEmpty
              ? [{'question': _securityQuestionController.text.trim()}]
              : [],
          'user_id': userId,
          'flag': 'lostItem',
          if (_selectedLocation != null) 'x_coord': _selectedLocation!.latitude,
          if (_selectedLocation != null) 'y_coord': _selectedLocation!.longitude,
          // ignore: use_null_aware_elements
          if (imageUrl != null) 'image_url': imageUrl,
          // ignore: use_null_aware_elements
          if (imageEmbedding != null) 'image_embedding': imageEmbedding,
        });
      } else {
        await Supabase.instance.client.from('found_item_pin').insert({
          'item_type': _itemTypeController.text.trim(),
          'item_description': _descriptionController.text.trim(),
          'date_found': dateTime,
          'security_questions': _securityQuestionController.text.trim().isNotEmpty
              ? [{'question': _securityQuestionController.text.trim()}]
              : [],
          'user_id': userId,
          'flag': 'foundItem',
          if (_selectedLocation != null) 'x_coord': _selectedLocation!.latitude,
          if (_selectedLocation != null) 'y_coord': _selectedLocation!.longitude,
          // ignore: use_null_aware_elements
          if (imageUrl != null) 'image_url': imageUrl,
          // ignore: use_null_aware_elements
          if (imageEmbedding != null) 'image_embedding': imageEmbedding,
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
        _dateError = false;
        _locationError = false;
      });

      // After lost item submit: run matching and notify
      if (lostItemData != null) {
        final matches = await MatchingService().findMatchesForItem(lostItemData, userId);
        if (!mounted) return;
        if (matches.isNotEmpty) {
          await _showMatchesSheet(matches);
          _notifyFoundPosters(matches, lostItemData['item_type'] as String? ?? 'item');
        } else {
          await AddItemSuccessDialog.show(context);
        }
      } else {
        await AddItemSuccessDialog.show(context);
      }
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

  // Send in-app notification to found item poster (best effort)
  void _notifyFoundPosters(List<ItemMatch> matches, String lostType) {
    for (final match in matches) {
      final posterId = match.foundItem['user_id'] as String?;
      if (posterId == null) continue;
      Supabase.instance.client.from('notifications').insert({
        'user_id': posterId,
        'type': 'match',
        'message': 'A lost $lostType might match your found item! (${match.score}% match)',
        'read': false,
        'created_at': DateTime.now().toIso8601String(),
      }).catchError((_) {}); // silently ignore if table doesn't exist
    }
  }

  Future<void> _showMatchesSheet(List<ItemMatch> matches) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (ctx, scrollController) => Column(
          children: [
            // Handle
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.search_rounded, color: Colors.green.shade700, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${matches.length} Possible Match${matches.length > 1 ? 'es' : ''} Found!',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          'We notified the finder${matches.length > 1 ? 's' : ''}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Match list
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: matches.length,
                separatorBuilder: (context, i) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final match = matches[i];
                  final found = match.foundItem;
                  final imageUrl = found['image_url'] as String?;
                  final scoreColor = match.score >= 70
                      ? Colors.green.shade600
                      : match.score >= 40
                          ? Colors.orange.shade600
                          : Colors.grey.shade600;

                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        // Image
                        ClipRRect(
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(13)),
                          child: SizedBox(
                            width: 90,
                            height: 90,
                            child: imageUrl != null && imageUrl.isNotEmpty
                                ? Image.network(imageUrl, fit: BoxFit.cover,
                                    errorBuilder: (context, e, st) => _matchPlaceholder())
                                : _matchPlaceholder(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Info
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        found['item_type'] ?? 'Unknown',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      margin: const EdgeInsets.only(right: 10),
                                      decoration: BoxDecoration(
                                        color: scoreColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${match.score}%',
                                        style: TextStyle(
                                          color: scoreColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  found['item_description'] ?? '',
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                // Reason chips
                                Wrap(
                                  spacing: 4,
                                  children: match.reason.split(' · ').map((r) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(r, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                                  )).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _matchPlaceholder() => Container(
    color: Colors.grey.shade100,
    child: Icon(Icons.image, color: Colors.grey.shade400, size: 32),
  );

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
                        image: FileImage(_selectedImage!),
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

          // Verification Question (found items only)
          if (!_isLostItem && _itemTypeController.text.trim().isNotEmpty) ...[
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
                color: _locationError ? Colors.red.shade50 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _locationError ? Colors.red : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: _selectedLocation != null
                        ? Colors.black
                        : _locationError
                            ? Colors.red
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
                            : _locationError
                                ? Colors.red.shade400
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
          if (_locationError)
            const Padding(
              padding: EdgeInsets.only(top: 4, left: 4),
              child: Text('Please set a location',
                  style: TextStyle(color: Colors.red, fontSize: 12)),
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
