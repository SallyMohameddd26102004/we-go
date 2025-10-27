import 'package:flutter/material.dart';
import 'payment_process_page.dart';

class TripDetailsPage extends StatefulWidget {
  const TripDetailsPage({
    super.key,
    required this.title,
    required this.imagePath,
  });

  final String title;
  final String imagePath;

  @override
  State<TripDetailsPage> createState() => _TripDetailsPageState();
}

class _TripDetailsPageState extends State<TripDetailsPage> {
  // Colors
  static const Color kPrimary = Color(0xFF3D64F4);
  static const Color kChipBg = Color(0xFFF1F5F9);

  DateTime? _selectedDate = DateTime.now();
  String? _pickupTime; // Pickup Time
  String? _returnTime; // Return Time

  // ---- Validation helpers ----
  bool get _isFormComplete =>
      _selectedDate != null && _pickupTime != null && _returnTime != null;

  void _showMissingFieldsMsg() {
    final missing = <String>[];
    if (_selectedDate == null) missing.add('Date');
    if (_pickupTime == null) missing.add('Pickup time');
    if (_returnTime == null) missing.add('Return time');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Please fill all required fields: ${missing.join(', ')}'),
        backgroundColor: Colors.red,
      ),
    );
  }

  // مولّد سلاسل أوقات كل 30 دقيقة من 09:00 حتى 20:00
  List<String> _buildHalfHourSlots() {
    final List<String> slots = [];
    DateTime t = DateTime(0, 1, 1, 9, 0); // 09:00
    final DateTime end = DateTime(0, 1, 1, 20, 0); // 20:00

    while (!t.isAfter(end)) {
      final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
      final m = t.minute.toString().padLeft(2, '0');
      final isPM = t.hour >= 12;
      slots.add('$h:$m ${isPM ? 'PM' : 'AM'}');
      t = t.add(const Duration(minutes: 30));
    }
    return slots;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime({required bool isPickup}) async {
    final slots = _buildHalfHourSlots();

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Text(
                isPickup ? 'Select Pickup Time' : 'Select Return Time',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: slots.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.6,
                  ),
                  itemBuilder: (context, i) {
                    final s = slots[i];
                    final selected =
                        (isPickup ? _pickupTime : _returnTime) == s;
                    return OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: selected ? kPrimary : const Color(0xFFE5E7EB),
                        ),
                        backgroundColor:
                        selected ? kPrimary.withOpacity(.08) : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          if (isPickup) {
                            _pickupTime = s;
                          } else {
                            _returnTime = s;
                          }
                        });
                        Navigator.pop(context);
                      },
                      child: Text(
                        s,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selected ? kPrimary : Colors.black87,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onSave() {
    if (!_isFormComplete) {
      _showMissingFieldsMsg();
      return;
    }

    // عرض الـ dialog “saved successfully”
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline,
                  color: kPrimary, size: 70),
              const SizedBox(height: 16),
              const Text(
                'Saved Successfully',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your reservation has been successfully saved.\nClick on complete and proceed to the payment process.',
                textAlign: TextAlign.center,
                style:
                TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PaymentProcessPage()),
                    );
                  },

                  child: const Text(
                    'Book Now',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ويدجت صغيرة لتاج المعلومات (الأيقونة + النصين)
  Widget _infoTag({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: kChipBg,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.black87, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 11, color: Colors.black54, height: 1)),
                const SizedBox(height: 2),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final txt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // صورة كبيرة مع زر الرجوع
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(16),
                      ),
                      child: Image.asset(
                        widget.imagePath,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon:
                        const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // المحتوى
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // العنوان + التقييم
                    Text(
                      widget.title,
                      style: txt.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: const [
                        Icon(Icons.star_rounded,
                            color: Color(0xFFFFB800), size: 20),
                        SizedBox(width: 4),
                        Text('4.8 (24 reviews)',
                            style: TextStyle(
                                color: Colors.black54,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // About
                    const Text(
                      'About This Tour',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Enjoy a comfortable transfer from Port Rashid to the iconic Dubai Mall. '
                          'Explore world-class shopping, dine at top restaurants, and experience the famous Dubai Fountain before returning to the port.',
                      style: TextStyle(color: Colors.black87, height: 1.4),
                    ),
                    const SizedBox(height: 16),

                    // صفوف الـ info tags بنفس ترتيب الصورة: 3 فوق و 2 تحت
                    Row(
                      children: [
                        Expanded(
                          child: _infoTag(
                            icon: Icons.timer_outlined,
                            title: 'Duration',
                            value: '4 Hours Approx.',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _infoTag(
                            icon: Icons.directions_bus_filled_outlined,
                            title: 'Tour Type',
                            value: 'Daily Tour',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _infoTag(
                            icon: Icons.location_city_outlined,
                            title: 'City',
                            value: 'Dubai',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _infoTag(
                            icon: Icons.groups_2_outlined,
                            title: 'Group Size',
                            value: 'Max 10',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _infoTag(
                            icon: Icons.language_outlined,
                            title: 'Languages',
                            value: 'English',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // التاريخ
                    const Text(
                      'Select Available Dates',
                      style:
                      TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: (_selectedDate == null)
                                ? Colors.redAccent
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedDate != null
                                  ? _dateLabel(_selectedDate!)
                                  : 'Select',
                              style:
                              const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const Icon(Icons.calendar_month_outlined,
                                color: Colors.black54),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // أوقات الاستلام والتسليم
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Pickup Time',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _pickTime(isPickup: true),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: (_pickupTime == null)
                                          ? Colors.redAccent
                                          : const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _pickupTime ?? 'Select',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const Icon(Icons.access_time_outlined,
                                          color: Colors.black54),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Return Time',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _pickTime(isPickup: false),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: (_returnTime == null)
                                          ? Colors.redAccent
                                          : const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _returnTime ?? 'Select',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const Icon(Icons.access_time_outlined,
                                          color: Colors.black54),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // زر الحفظ (آخر حاجة)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isFormComplete ? _onSave : _showMissingFieldsMsg,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isFormComplete
                              ? kPrimary
                              : kPrimary.withOpacity(.45),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
