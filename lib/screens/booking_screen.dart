import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final Field field;
  final Slot slot;
  final DateTime date;

  const BookingScreen({
    super.key,
    required this.field,
    required this.slot,
    required this.date,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  int _personCount = 1;
  bool _isLoading = false;

  // Warna UI
  final Color primaryBlue = const Color(0xFF1A8CFF);
  final Color bgGray = const Color(0xFFF8F9FA);
  // Warna border yang lebih tegas (bold)
  final Color boldBorderColor = Colors.black.withOpacity(0.2); 

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    if (user != null) {
      _nameCtrl.text = user.name;
      _phoneCtrl.text = user.phone;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  int get _totalPrice => widget.field.pricePerHour * 1;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final booking = await BookingService.create(
        fieldId: widget.field.id,
        slotId: widget.slot.id,
        date: widget.date,
        startTime: widget.slot.startTime,
        endTime: widget.slot.endTime,
        durationHours: 1,
        totalPrice: _totalPrice,
        personCount: _personCount,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(booking: booking, field: widget.field),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGray,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          'Konfirmasi Booking',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- DETAIL BOOKING CARD ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: boldBorderColor, width: 0.8), // Card juga diberi border tipis
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3F2FD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(_emoji(widget.field.category), style: const TextStyle(fontSize: 24)),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.field.name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Text('${widget.field.category} · ${widget.field.locationType}',
                                  style: const TextStyle(fontSize: 13, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 15),
                    _buildInfoRow(Icons.calendar_today_outlined, 'Tanggal', formatDate(widget.date)),
                    const SizedBox(height: 15),
                    _buildInfoRow(Icons.schedule_outlined, 'Waktu', '${widget.slot.startTime} – ${widget.slot.endTime}'),
                    const SizedBox(height: 15),
                    _buildInfoRow(
                      Icons.people_outline_rounded,
                      'Sisa Kapasitas',
                      '${widget.slot.remainingCapacity}/${widget.slot.capacity} orang',
                      valueColor: AppColors.success,
                    ),
                    const SizedBox(height: 15),
                    _buildInfoRow(Icons.payments_outlined, 'Harga', formatPrice(_totalPrice), valueColor: primaryBlue),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // --- DATA PEMESANAN ---
              _buildStepHeader('1', 'Data Pemesanan'),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _nameCtrl,
                label: 'Nama Lengkap',
                icon: Icons.person_outline_rounded,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _phoneCtrl,
                label: 'No. Whatsapp',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nomor WA wajib diisi' : null,
              ),

              const SizedBox(height: 30),

              // --- JUMLAH ORANG ---
              _buildStepHeader('2', 'Jumlah Orang'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  // Border dipertebal agar kotak terlihat jelas
                  border: Border.all(color: boldBorderColor, width: 1.2), 
                ),
                child: Row(
                  children: [
                    Icon(Icons.group_outlined, color: primaryBlue),
                    const SizedBox(width: 12),
                    const Text('Jumlah Orang', style: TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    _buildCounterBtn(Icons.remove, onPressed: () {
                      if (_personCount > 1) setState(() => _personCount--);
                    }),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('$_personCount',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    _buildCounterBtn(
                      Icons.add,
                      isPrimary: true,
                      onPressed: () {
                        if (_personCount < widget.slot.remainingCapacity) {
                          setState(() => _personCount++);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Maksimal ${widget.slot.remainingCapacity} orang tersisa untuk slot ini',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),

              const SizedBox(height: 40),

              // --- TOMBOL SUBMIT ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.arrow_forward, color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              'Lanjut ke Pembayaran',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI HELPERS ---

  Widget _buildStepHeader(String number, String title) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: primaryBlue, shape: BoxShape.circle),
          child: Center(
            child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const Spacer(),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: valueColor ?? Colors.black)),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54, fontSize: 14, fontWeight: FontWeight.w500),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: Icon(icon, color: Colors.black45),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        // Border Default (Bold)
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: boldBorderColor, width: 1.2),
        ),
        // Border saat diklik (Focus)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryBlue, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.8),
        ),
      ),
    );
  }

  Widget _buildCounterBtn(IconData icon, {bool isPrimary = false, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          // Border tombol dipertebal sedikit
          border: Border.all(color: isPrimary ? primaryBlue.withOpacity(0.4) : boldBorderColor, width: 1.0),
        ),
        child: Icon(icon, size: 20, color: isPrimary ? primaryBlue : Colors.black54),
      ),
    );
  }

  String _emoji(String cat) {
    const map = {'Futsal': '⚽', 'Badminton': '🏸', 'Basket': '🏀', 'Voli': '🏐', 'Tenis Meja': '🏓', 'Tenis': '🎾'};
    return map[cat] ?? '🏟️';
  }
}