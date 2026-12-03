import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../warga/home/home_page.dart';
import '../widgets/auth_road_background.dart';
import '../../../services/auth_service.dart';
import '../../../services/report_service.dart';
import '../../../widgets/custom_dropdown.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _reportService = ReportService();

  final _nikController = TextEditingController();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  // bool _isLoadingDesa = false;

  // Master data
  // List<Map<String, dynamic>> _kecamatanList = [];
  // List<Map<String, dynamic>> _desaList = [];

  // int? _selectedIdKecamatan;
  // int? _selectedIdDesa;
  // String? _selectedKecamatan;

  @override
  // void initState() {
  //   super.initState();
  //   _loadKecamatan();
  // }
  @override
  void dispose() {
    _nikController.dispose();
    _namaController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Future<void> _loadKecamatan() async {
  //   final data = await _reportService.getKecamatan();
  //   if (mounted) {
  //     setState(() => _kecamatanList = data);
  //   }
  // }

  // Future<void> _onKecamatanChanged(int? idKecamatan) async {
  //   if (idKecamatan == null) return;
  //   setState(() {
  //     _selectedIdKecamatan = idKecamatan;
  //     _selectedIdDesa = null;
  //     _desaList = [];
  //     _isLoadingDesa = true;
  //   });

  //   final data = await _reportService.getDesa(idKecamatan);
  //   if (mounted) {
  //     setState(() {
  //       _desaList = data;
  //       _isLoadingDesa = false;
  //     });
  //   }
  // }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // if (_selectedIdDesa == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text('Silakan pilih Desa domisili Anda'),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    //   return;
    // }

    setState(() => _isLoading = true);

    // Format nomor WhatsApp: jika user mengisi tanpa 0 (misal: 812...), tambahkan 0 di depan
    String rawPhone = _whatsappController.text.trim();
    String phoneFormatted = rawPhone.startsWith('0') ? rawPhone : '0$rawPhone';

    final result = await _authService.register(
      nik: _nikController.text.trim(),
      namaLengkap: _namaController.text.trim(),
      email: _emailController.text.trim().toLowerCase(),
      telepon: phoneFormatted,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
      // idDesa: _selectedIdDesa!,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Registrasi berhasil!'),
          backgroundColor: const Color(0xFF059669),
        ),
      );

      // Langsung arahkan ke halaman utama Warga
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Registrasi gagal'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFEFF),
      body: AuthRoadBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 24),
                          _buildFormCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Image.asset(
          'assets/images/logo_sigap_app.png',
          width: 84,
          height: 84,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 18),
        const Text(
          'Registrasi Akun Warga',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Daftarkan akun pelapor Anda untuk berpartisipasi dalam perbaikan infrastruktur jalan.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 26, 28, 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildResponsiveRow(
              left: _buildTextFieldItem(
                label: 'NIK (Nomor Induk Kependudukan)',
                controller: _nikController,
                hint: '16 digit angka NIK',
                keyboard: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                ],
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'NIK wajib diisi';
                  if (value.length != 16) return 'NIK harus 16 digit';
                  return null;
                },
              ),
              right: _buildTextFieldItem(
                label: 'Alamat Email',
                controller: _emailController,
                hint: 'nama@gmail.com',
                keyboard: TextInputType.emailAddress,
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'Email wajib diisi';
                  if (!value.contains('@') || !value.contains('.')) {
                    return 'Email tidak valid';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 14),
            _buildResponsiveRow(
              left: _buildTextFieldItem(
                label: 'Nama Lengkap (sesuai KTP)',
                controller: _namaController,
                hint: 'Nama Lengkap Anda',
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              right: _buildTextFieldItem(
                label: 'Nomor WhatsApp / Telepon',
                controller: _whatsappController,
                hint: '81234567890',
                keyboard: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(15),
                ],
                prefixText: '+62  ',
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'Nomor wajib diisi';
                  if (value.length < 9) return 'Nomor terlalu pendek';
                  return null;
                },
              ),
            ),
            // const SizedBox(height: 14),
            // _buildResponsiveRow(
            //   left: _buildDropdownItem(
            //     label: 'Kecamatan Domisili',
            //     hint: 'Pilih Kecamatan',
            //     value: _selectedKecamatan,
            //     items: _kecamatanList
            //         .map((k) => k['nama_kecamatan'].toString())
            //         .toList(),
            //     onChanged: (value) {
            //       if (value == null) return;
            //       final kecamatan = _kecamatanList.firstWhere(
            //         (k) => k['nama_kecamatan'].toString() == value,
            //         orElse: () => {},
            //       );
            //       if (kecamatan.isEmpty) return;

            //       setState(() => _selectedKecamatan = value);
            //       final id = int.tryParse(kecamatan['id_kecamatan'].toString());
            //       _onKecamatanChanged(id);
            //     },
            //   ),
            //   right: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Row(
            //         children: [
            //           _buildLabel('Kelurahan / Desa'),
            //           if (_isLoadingDesa) ...[
            //             const SizedBox(width: 6),
            //             const SizedBox(
            //               width: 10,
            //               height: 10,
            //               child: CircularProgressIndicator(strokeWidth: 2),
            //             ),
            //           ],
            //         ],
            //       ),
            //       const SizedBox(height: 7),
            //       StyledDropdownFormField<int>(
            //         value: _selectedIdDesa,
            //         hintText: _selectedIdKecamatan == null
            //             ? 'Pilih Kec dulu'
            //             : 'Pilih Desa',
            //         options: _desaList
            //             .map(
            //               (d) => StyledDropdownOption<int>(
            //                 value: d['id_desa'] as int,
            //                 label: d['nama_desa'].toString(),
            //               ),
            //             )
            //             .toList(),
            //         onChanged: _selectedIdKecamatan == null
            //             ? null
            //             : (v) => setState(() => _selectedIdDesa = v),
            //         validator: (v) => v == null ? 'Wajib dipilih' : null,
            //       ),
            //     ],
            //   ),
            // ),
            const SizedBox(height: 14),
            _buildResponsiveRow(
              left: _buildPasswordItem(
                label: 'Kata Sandi',
                controller: _passwordController,
                hint: '8 - 12 karakter',
                obscure: _obscurePassword,
                onToggle: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                validator: (v) {
                  final value = v ?? '';
                  if (value.isEmpty) return 'Kata sandi wajib diisi';
                  if (value.length < 8) return 'Minimal 8 karakter';
                  if (value.length > 12) return 'Maksimal 12 karakter';
                  return null;
                },
              ),
              right: _buildPasswordItem(
                label: 'Ulangi Kata Sandi',
                controller: _confirmPasswordController,
                hint: 'Ketik ulang kata sandi',
                obscure: _obscureConfirmPassword,
                onToggle: () => setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword,
                ),
                validator: (v) {
                  if ((v ?? '').isEmpty) {
                    return 'Konfirmasi kata sandi wajib diisi';
                  }
                  if (v != _passwordController.text) {
                    return 'Kata sandi tidak sama';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 22),
            _buildSubmitButton(),
            const SizedBox(height: 16),
            _buildLoginRedirect(),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F5DCB),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF93C5FD),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_add_alt_1, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Daftarkan Akun Pelapor Warga',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildLoginRedirect() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Sudah memiliki akun? ',
          style: TextStyle(color: Color(0xFF64748B)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Masuk ke sini',
            style: TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResponsiveRow({required Widget left, required Widget right}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 430) {
          return Column(children: [left, const SizedBox(height: 14), right]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 14),
            Expanded(child: right),
          ],
        );
      },
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF0F172A),
      ),
    );
  }

  Widget _fieldShadowContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x142563EB),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTextFieldItem({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? prefixText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 7),
        _fieldShadowContainer(
          child: TextFormField(
            controller: controller,
            keyboardType: keyboard,
            inputFormatters: inputFormatters,
            validator: validator,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w500,
            ),
            decoration: _inputDecoration(hint).copyWith(
              prefixText: prefixText,
              prefixStyle: const TextStyle(
                color: Color(0xFF334155),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordItem({
    required String label,
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 7),
        _fieldShadowContainer(
          child: TextFormField(
            controller: controller,
            obscureText: obscure,
            validator: validator,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w500,
            ),
            decoration: _inputDecoration(hint).copyWith(
              suffixIcon: IconButton(
                onPressed: onToggle,
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    obscure
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: const Color(0xFF2563EB),
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownItem({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 7),
        StyledDropdownFormField<String>(
          value: value,
          hintText: hint,
          validator: (v) => v == null ? 'Wajib dipilih' : null,
          options: items
              .map((item) => StyledDropdownOption(value: item, label: item))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return _baseFieldDecoration(hintText: hint);
  }

  InputDecoration _baseFieldDecoration({String? hintText}) {
    const borderSide = BorderSide(color: Color(0xFFE2E8F0));
    final radius = BorderRadius.circular(14);
    return InputDecoration(
      hintText: hintText,
      hintStyle: hintText != null
          ? const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))
          : null,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: radius, borderSide: borderSide),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: borderSide,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: borderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0xFFE11D48)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0xFFE11D48), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}
