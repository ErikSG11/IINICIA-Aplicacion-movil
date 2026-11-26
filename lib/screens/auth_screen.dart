import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/inicia_logo.dart';
import 'home_screen.dart';

enum AccountType { aspirante, maestro, coordinador }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // 0 = Iniciar Sesión, 1 = Crear Cuenta
  int _selectedTab = 0;

  // Selected account type for registration
  AccountType _selectedAccountType = AccountType.aspirante;

  // Selected file state
  PlatformFile? _selectedFile;
  String? _selectedFileName;

  // Password visibility state
  bool _obscurePassword = true;

  // Loading state
  bool _isLoading = false;

  // Controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  String _getRoleString(AccountType type) {
    switch (type) {
      case AccountType.aspirante:
        return 'aspirante';
      case AccountType.maestro:
        return 'maestro';
      case AccountType.coordinador:
        return 'coordinador';
    }
  }

  // ---------------------------------------------------------------------------
  // LÓGICA DE INICIO DE SESIÓN (/api/auth.php?action=login)
  // ---------------------------------------------------------------------------
  Future<void> _onLoginPressed() async {
    final email = _loginEmailController.text.trim();
    final password = _loginPasswordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Por favor completa todos los campos.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userData = await ApiService.login(
        username: email,
        password: password,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('¡Bienvenido, ${userData['nombre']}!');

        // Navegación de inmediato al Dashboard principal
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => HomeScreen(userData: userData),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        final errorMsg = e.toString().replaceAll('Exception: ', '');
        _showSnackBar(errorMsg, isError: true);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // LÓGICA DE REGISTRO DE CUENTA (/api/auth.php?action=register)
  // ---------------------------------------------------------------------------
  Future<void> _onRegisterPressed() async {
    final name = _registerNameController.text.trim();
    final email = _registerEmailController.text.trim();
    final password = _registerPasswordController.text;
    final role = _getRoleString(_selectedAccountType);

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackBar('Por favor llena todos los campos.', isError: true);
      return;
    }

    if (name.length < 3) {
      _showSnackBar('El nombre completo debe tener al menos 3 caracteres.', isError: true);
      return;
    }

    if (password.length < 6) {
      _showSnackBar('La contraseña debe tener al menos 6 caracteres.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ApiService.register(
        fullname: name,
        email: email,
        password: password,
        role: role,
        filePath: _selectedFile?.path,
        fileBytes: _selectedFile?.bytes,
        fileName: _selectedFile?.name,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
          _loginEmailController.text = email;
          _registerNameController.clear();
          _registerEmailController.clear();
          _registerPasswordController.clear();
          _selectedFile = null;
          _selectedFileName = null;
          _selectedTab = 0; // Redirigir a la pestaña de Iniciar Sesión
        });

        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        final errorMsg = e.toString().replaceAll('Exception: ', '');
        _showSnackBar('Error al registrar la cuenta: $errorMsg', isError: true);
      }
    }
  }

  Future<void> _pickDocumentFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFile = result.files.first;
          _selectedFileName = _selectedFile!.name;
        });
        _showSnackBar('Archivo seleccionado: ${_selectedFile!.name}');
      }
    } catch (e) {
      _showSnackBar('No se pudo seleccionar el archivo: $e', isError: true);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 28),
            SizedBox(width: 8),
            Expanded(child: Text('¡Solicitud Enviada!')),
          ],
        ),
        content: const Text(
          '¡Solicitud enviada con éxito! Tu registro ha sido enviado y quedará pendiente de aprobación por la administración escolar antes de poder iniciar sesión.',
          style: TextStyle(fontSize: 14, color: Color(0xFF334155), height: 1.4),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false, bool isSuccess = false}) {
    Color bgColor = const Color(0xFF1E3A8A);
    if (isError) bgColor = Colors.red.shade700;
    if (isSuccess) bgColor = const Color(0xFF059669);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF008CE3),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const IniciaLogo(size: 110),
                const SizedBox(height: 28),

                Container(
                  constraints: const BoxConstraints(maxWidth: 440),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F5F9),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTabSwitcher(),
                      const SizedBox(height: 24),

                      AnimatedCrossFade(
                        firstChild: _buildLoginForm(),
                        secondChild: _buildRegisterForm(),
                        crossFadeState: _selectedTab == 0
                            ? CrossFadeState.showFirst
                            : CrossFadeState.showSecond,
                        duration: const Duration(milliseconds: 250),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              title: 'Iniciar Sesión',
              isSelected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
          ),
          Expanded(
            child: _buildTabButton(
              title: 'Crear Cuenta',
              isSelected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ]
              : [],
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('CORREO ELECTRÓNICO'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: _loginEmailController,
          hintText: 'usuario@iinicia.org',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),

        _buildFieldLabel('CONTRASEÑA'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: _loginPasswordController,
          hintText: '••••••••',
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: const Color(0xFF64748B),
              size: 20,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _onLoginPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    'Iniciar Sesión',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('NOMBRE COMPLETO'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: _registerNameController,
          hintText: 'Ej. Juan Pérez González',
        ),
        const SizedBox(height: 16),

        _buildFieldLabel('CORREO ELECTRÓNICO'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: _registerEmailController,
          hintText: 'usuario@iinicia.org',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),

        _buildFieldLabel('CONTRASEÑA'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: _registerPasswordController,
          hintText: 'Mínimo 6 caracteres',
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: const Color(0xFF64748B),
              size: 20,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),
        const SizedBox(height: 16),

        _buildFieldLabel('SELECCIONA TIPO DE REGISTRO'),
        const SizedBox(height: 8),
        _buildAccountTypeSelector(),
        const SizedBox(height: 8),

        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ℹ️ ', style: TextStyle(fontSize: 11)),
            Expanded(
              child: Text(
                'Los alumnos inician como Aspirantes para validar su INE/documentación antes de ser activados en el ciclo escolar.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF475569),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        _buildFieldLabel('DOCUMENTO DE IDENTIDAD (INE / CREDENCIAL / PDF)'),
        const SizedBox(height: 6),
        _buildFilePickerField(),
        const SizedBox(height: 6),

        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📷 ', style: TextStyle(fontSize: 11)),
            Expanded(
              child: Text(
                'Sube una foto o PDF de tu INE o credencial para validar tu identidad.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _onRegisterPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    'Enviar Solicitud de Registro',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // Chips de selección de rol (Aspirante, Maestro, Coordinador)
  Widget _buildAccountTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildAccountChip(
            type: AccountType.aspirante,
            icon: '📋',
            label: 'Aspirante',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildAccountChip(
            type: AccountType.maestro,
            icon: '🏫',
            label: 'Maestro',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildAccountChip(
            type: AccountType.coordinador,
            icon: '👔',
            label: 'Coordinador',
          ),
        ),
      ],
    );
  }

  Widget _buildAccountChip({
    required AccountType type,
    required String icon,
    required String label,
  }) {
    final isSelected = _selectedAccountType == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAccountType = type;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 13.5)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Campo personalizado para seleccionar archivo (INE / CREDENCIAL / PDF)
  Widget _buildFilePickerField() {
    return InkWell(
      onTap: _pickDocumentFile,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(11),
                  bottomLeft: Radius.circular(11),
                ),
                border: Border(
                  right: BorderSide(color: Color(0xFFCBD5E1), width: 1),
                ),
              ),
              child: const Text(
                'Seleccionar archivo',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  _selectedFileName ?? 'Sin archivos seleccionados',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: _selectedFileName != null
                        ? const Color(0xFF1E293B)
                        : const Color(0xFF64748B),
                    fontWeight: _selectedFileName != null
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Form label común
  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1E293B),
        letterSpacing: 0.7,
      ),
    );
  }

  // TextField estilizado común
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 13.5,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
        ),
      ),
    );
  }
}
