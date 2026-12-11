import 'package:material_ui/material_ui.dart';

import '../core/auth_service.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../widgets/common.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _unit = AuthService.units.first;
  String _role = 'Pasien';
  bool _accepted = false;
  bool _termsError = false;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() {
      _error = null;
      _termsError = false;
    });

    final valid = _formKey.currentState!.validate();
    if (!_accepted) {
      setState(() => _termsError = true);
    }
    if (!valid || !_accepted) return;

    setState(() => _loading = true);
    final result = await AuthService.instance.register(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      unit: _unit,
      password: _passwordController.text,
      role: _role,
    );
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _loading = false;
        _error = result.error;
      });
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Akun berhasil dibuat. Selamat datang, ${result.user?.name}!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F8),
      body: Stack(
        children: [
          const Positioned(
            top: -180,
            right: -140,
            child: _Circle(
              size: 440,
              color: Color(0x0FC1121F),
            ),
          ),
          const Positioned(
            bottom: -220,
            left: -160,
            child: _Circle(
              size: 480,
              color: Color(0x0D175CD3),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14101828),
                          blurRadius: 48,
                          offset: Offset(0, 18),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Column(
                        children: [
                          _Header(onBack: () => Navigator.of(context).pop()),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(34, 30, 34, 28),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Buat akun SIBD',
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.6,
                                      height: 1.2,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  const Text(
                                    'Daftarkan akun petugas untuk mengakses '
                                    'sistem informasi Bank Darah RSUD Polman.',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.6,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  if (_error != null) ...[
                                    const SizedBox(height: 18),
                                    _RegisterError(
                                      message: _error!,
                                      onDismiss: () =>
                                          setState(() => _error = null),
                                    ),
                                  ],
                                  const SizedBox(height: 22),
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final twoColumns =
                                          constraints.maxWidth >= 560;
                                      final gap = 14.0;
                                      final fieldWidth = twoColumns
                                          ? (constraints.maxWidth - gap) / 2
                                          : constraints.maxWidth;

                                      return Wrap(
                                        spacing: gap,
                                        runSpacing: 16,
                                        children: [
                                          _field(
                                            width: constraints.maxWidth,
                                            label: 'Nama lengkap',
                                            child: TextFormField(
                                              controller: _nameController,
                                              textInputAction:
                                                  TextInputAction.next,
                                              validator: (value) =>
                                                  validateRequired(
                                                    value,
                                                    'Nama lengkap',
                                                  ),
                                              decoration: const InputDecoration(
                                                hintText: 'Contoh: Siti Rahmawati',
                                                prefixIcon: Icon(
                                                  Icons.person_outline_rounded,
                                                  size: 19,
                                                ),
                                              ),
                                            ),
                                          ),
                                          _field(
                                            width: fieldWidth,
                                            label: 'Email',
                                            child: TextFormField(
                                              controller: _emailController,
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                              textInputAction:
                                                  TextInputAction.next,
                                              validator: validateEmail,
                                              decoration: const InputDecoration(
                                                hintText:
                                                    'nama@rsudpolman.go.id',
                                                prefixIcon: Icon(
                                                  Icons.mail_outline_rounded,
                                                  size: 19,
                                                ),
                                              ),
                                            ),
                                          ),
                                          _field(
                                            width: fieldWidth,
                                            label: 'Nomor HP',
                                            child: TextFormField(
                                              controller: _phoneController,
                                              keyboardType: TextInputType.phone,
                                              textInputAction:
                                                  TextInputAction.next,
                                              validator: validatePhone,
                                              decoration: const InputDecoration(
                                                hintText: '08xx xxxx xxxx',
                                                prefixIcon: Icon(
                                                  Icons.phone_outlined,
                                                  size: 19,
                                                ),
                                              ),
                                            ),
                                          ),
                                          _field(
                                            width: fieldWidth,
                                            label: 'Daftar sebagai',
                                            child: AppSelect<String>(
                                              value: _role,
                                              onChanged: (value) {
                                                if (value != null) {
                                                  setState(() => _role = value);
                                                }
                                              },
                                              items: const [
                                                DropdownMenuItem(
                                                  value: 'Pasien',
                                                  child: Text('Pasien'),
                                                ),
                                                DropdownMenuItem(
                                                  value: 'Petugas',
                                                  child: Text('Petugas'),
                                                ),
                                              ],
                                            ),
                                          ),
                                          _field(
                                            width: fieldWidth,
                                            label: 'Unit kerja',
                                            child: AppSelect<String>(
                                              value: _unit,
                                              onChanged: (value) {
                                                if (value != null) {
                                                  setState(() => _unit = value);
                                                }
                                              },
                                              items: [
                                                for (final unit
                                                    in AuthService.units)
                                                  DropdownMenuItem(
                                                    value: unit,
                                                    child: Text(unit),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          _field(
                                            width: fieldWidth,
                                            label: 'Kata sandi',
                                            child: TextFormField(
                                              controller: _passwordController,
                                              obscureText: _obscure,
                                              enableSuggestions: false,
                                              autocorrect: false,
                                              textInputAction:
                                                  TextInputAction.next,
                                              validator: validatePassword,
                                              decoration: InputDecoration(
                                                hintText: 'Minimal 6 karakter',
                                                prefixIcon: const Icon(
                                                  Icons.lock_outline_rounded,
                                                  size: 19,
                                                ),
                                                suffixIcon: IconButton(
                                                  tooltip: _obscure
                                                      ? 'Tampilkan'
                                                      : 'Sembunyikan',
                                                  onPressed: () => setState(
                                                    () => _obscure = !_obscure,
                                                  ),
                                                  icon: Icon(
                                                    _obscure
                                                        ? Icons
                                                            .visibility_outlined
                                                        : Icons
                                                            .visibility_off_outlined,
                                                    size: 19,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          _field(
                                            width: fieldWidth,
                                            label: 'Konfirmasi kata sandi',
                                            child: TextFormField(
                                              controller: _confirmController,
                                              obscureText: _obscureConfirm,
                                              enableSuggestions: false,
                                              autocorrect: false,
                                              textInputAction:
                                                  TextInputAction.done,
                                              onFieldSubmitted: (_) => _submit(),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Konfirmasi kata '
                                                      'sandi wajib diisi.';
                                                }
                                                if (value !=
                                                    _passwordController.text) {
                                                  return 'Kata sandi tidak '
                                                      'sama.';
                                                }
                                                return null;
                                              },
                                              decoration: InputDecoration(
                                                hintText: 'Ulangi kata sandi',
                                                prefixIcon: const Icon(
                                                  Icons.lock_reset_rounded,
                                                  size: 19,
                                                ),
                                                suffixIcon: IconButton(
                                                  tooltip: _obscureConfirm
                                                      ? 'Tampilkan'
                                                      : 'Sembunyikan',
                                                  onPressed: () => setState(
                                                    () => _obscureConfirm =
                                                        !_obscureConfirm,
                                                  ),
                                                  icon: Icon(
                                                    _obscureConfirm
                                                        ? Icons
                                                            .visibility_outlined
                                                        : Icons
                                                            .visibility_off_outlined,
                                                    size: 19,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: Checkbox(
                                          value: _accepted,
                                          onChanged: (value) => setState(() {
                                            _accepted = value ?? false;
                                            if (_accepted) {
                                              _termsError = false;
                                            }
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      const Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(top: 1),
                                          child: Text.rich(
                                            TextSpan(
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                height: 1.5,
                                                color: AppColors.inkSoft,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text:
                                                      'Saya menyetujui ketentuan '
                                                      'penggunaan dan kebijakan '
                                                      'privasi ',
                                                ),
                                                TextSpan(
                                                  text: 'SIBD RSUD-POLMAN',
                                                  style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.w700,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                                TextSpan(text: '.'),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_termsError) ...[
                                    const SizedBox(height: 6),
                                    const Padding(
                                      padding: EdgeInsets.only(left: 31),
                                      child: Text(
                                        'Centang persetujuan sebelum '
                                        'mendaftar.',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      onPressed: _loading ? null : _submit,
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size(0, 52),
                                        textStyle: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      child: _loading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text('Daftar sekarang'),
                                                SizedBox(width: 8),
                                                Icon(
                                                  Icons
                                                      .arrow_forward_rounded,
                                                  size: 18,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'Sudah punya akun?',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        style: TextButton.styleFrom(
                                          minimumSize: const Size(0, 32),
                                        ),
                                        child: const Text('Masuk di sini'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required double width,
    required String label,
    required Widget child,
  }) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppFieldLabel(label, required: true),
          child,
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5E0710), Color(0xFFB0121E)],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Kembali',
            onPressed: onBack,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              foregroundColor: Colors.white,
              minimumSize: const Size(36, 36),
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
          ),
          const SizedBox(width: 12),
          const AppLogo(size: 34, onDark: true),
          const Spacer(),
          Text(
            'Pendaftaran akun',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegisterError extends StatelessWidget {
  const _RegisterError({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
      decoration: BoxDecoration(
        color: AppColors.redSoft,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.red,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.red,
              ),
            ),
          ),
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(6),
            child: const Padding(
              padding: EdgeInsets.all(3),
              child: Icon(Icons.close_rounded, size: 15, color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
