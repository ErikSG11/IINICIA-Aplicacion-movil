import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/school_service.dart';
import 'auth_screen.dart';
import 'course_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const HomeScreen({
    super.key,
    required this.userData,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool get _isAdmin {
    final rol = (widget.userData['rol'] ?? widget.userData['role'] ?? '').toString().toLowerCase();
    return rol == 'admin' || rol == 'administrador';
  }

  bool get _isTeacher {
    final rol = (widget.userData['rol'] ?? widget.userData['role'] ?? '').toString().toLowerCase();
    return rol == 'maestro' || rol == 'docente' || rol == 'profesor';
  }

  String _getRoleLabel(String rol) {
    switch (rol.toLowerCase()) {
      case 'admin':
      case 'administrador':
        return '🛡️ ADMINISTRACIÓN GENERAL';
      case 'maestro':
      case 'docente':
      case 'profesor':
        return '🏫 DOCENTE / PROFESOR';
      case 'alumno':
      case 'estudiante':
      default:
        return '🎓 ESTUDIANTE / ALUMNO';
    }
  }

  @override
  Widget build(BuildContext context) {
    final nombre = widget.userData['nombre'] ?? widget.userData['fullname'] ?? 'Usuario';
    final rol = widget.userData['rol'] ?? widget.userData['role'] ?? 'alumno';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Icon(
              _isAdmin ? Icons.admin_panel_settings_rounded : (_isTeacher ? Icons.school_rounded : Icons.person_rounded),
              color: const Color(0xFF008CE3),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              _isAdmin ? 'Administración • ÍNICIA' : (_isTeacher ? 'Centro Docente • ÍNICIA' : 'Área Personal • ÍNICIA'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              await ApiService.clearSession();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner de bienvenida dinámico
              _buildHeaderBanner(nombre, rol),
              const SizedBox(height: 16),

              // Tarjetas de métricas y KPIs
              if (_isAdmin)
                _buildAdminKpisRow()
              else if (_isTeacher)
                _buildTeacherMetricsRow()
              else
                _buildStudentMetricsRow(),

              const SizedBox(height: 24),

              // Tarjetas de acción del Administrador (Captura 2)
              if (_isAdmin) ...[
                _buildAdminActionDirectives(context),
                const SizedBox(height: 24),
              ],

              // Encabezado de materias (Ajustado para evitar Pixel Overflow en móviles)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          _isAdmin
                              ? 'Aulas Virtuales y Materias del Campus'
                              : (_isTeacher ? 'Mis Clases Asignadas' : 'Mis Clases y Aulas Virtuales'),
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '4 activas',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isAdmin) ...[
                    const SizedBox(width: 6),
                    ElevatedButton.icon(
                      onPressed: () => _openCreateCourseModal(context),
                      icon: const Icon(Icons.add_rounded, size: 15),
                      label: const Text('Nueva Clase', style: TextStyle(fontSize: 11.5)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _isAdmin
                    ? 'Supervisión directa de contenidos, docentes asignados y estudiantes matriculados.'
                    : (_isTeacher
                        ? 'Selecciona un aula para gestionar publicaciones, tareas, exámenes y alumnos.'
                        : 'Accede a tus aulas para consultar materiales, entregar tareas y responder exámenes.'),
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),

              // StreamBuilder en tiempo real de los cursos desde la API REST
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: SchoolService.streamCursos(),
                builder: (context, snapshot) {
                  final cursos = snapshot.data ?? [];

                  if (snapshot.connectionState == ConnectionState.waiting && cursos.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (cursos.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.school_outlined, size: 44, color: Color(0xFF2563EB)),
                          SizedBox(height: 12),
                          Text(
                            'No hay materias registradas en la plataforma',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Las materias asignadas a tu cuenta por la administración escolar aparecerán aquí automáticamente.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cursos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final course = cursos[index];
                      return _buildCourseCard(context, course);
                    },
                  );
                },
              ),

              const SizedBox(height: 24),

              if (_isAdmin) ...[
                _buildAdminSolicitudesAlertCard(context),
              ] else if (_isTeacher) ...[
                _buildTeacherShortcutsCard(context),
              ] else ...[
                _buildAgendaCard(),
                const SizedBox(height: 16),
                _buildAvanceGlobalCard(context),
                const SizedBox(height: 16),
                _buildAvancePorMateriaCard(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER BANNER (Capturas 1, 2 & 5)
  // ---------------------------------------------------------------------------
  Widget _buildHeaderBanner(String nombre, String rol) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _isAdmin
                    ? const Color(0xFF2563EB)
                    : (_isTeacher ? const Color(0xFF7C3AED) : const Color(0xFF059669)),
                child: Text(
                  nombre.isNotEmpty ? nombre[0].toUpperCase() : 'A',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${_getRoleLabel(rol)} • Período 2026-1',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF60A5FA),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isAdmin
                          ? '¡Bienvenido de nuevo, $nombre! 🛡️'
                          : (_isTeacher ? '¡Bienvenido de nuevo, $nombre! 🖐️' : '¡Hola de nuevo, $nombre! 🚀'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _isAdmin
                ? '• Centro de Control, Supervisión y Gestión Global del Campus Virtual ÍNICIA'
                : (_isTeacher
                    ? '• Centro de Control Docente y Gestión de Aulas Virtuales ÍNICIA'
                    : '• Portal Académico del Alumno • Plataforma Educativa ÍNICIA'),
            style: const TextStyle(fontSize: 11.5, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // KPIS Y MÉTRICAS DEL ADMINISTRADOR, ALUMNO Y DOCENTE (Capturas 1, 2 & 5)
  // ---------------------------------------------------------------------------
  Widget _buildStudentMetricsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.bookmark_border_rounded,
                iconColor: const Color(0xFF2563EB),
                count: '3',
                label: 'MATERIAS INSCRITAS',
                subtitle: 'Ciclo escolar en curso',
              ),
            ),
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.article_outlined,
                iconColor: const Color(0xFF7C3AED),
                count: '1',
                label: 'EXÁMENES ACTIVOS',
                subtitle: 'Evaluaciones en tus clases',
              ),
            ),
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.assignment_turned_in_outlined,
                iconColor: const Color(0xFFD97706),
                count: '2',
                label: 'TAREAS PUBLICADAS',
                subtitle: 'Actividades de clase',
              ),
            ),
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.star_border_rounded,
                iconColor: const Color(0xFF059669),
                count: '3',
                label: 'EVALUACIONES CALIFICADAS',
                subtitle: 'Resultados disponibles',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTeacherMetricsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.book_outlined,
                iconColor: const Color(0xFF2563EB),
                count: '3',
                label: 'MATERIAS ASIGNADAS',
                subtitle: 'Carga académica activa',
              ),
            ),
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.people_outline_rounded,
                iconColor: const Color(0xFF059669),
                count: '2',
                label: 'ALUMNOS INSCRITOS',
                subtitle: 'En todos tus grupos',
              ),
            ),
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.quiz_outlined,
                iconColor: const Color(0xFF7C3AED),
                count: '1',
                label: 'EXÁMENES CREADOS',
                subtitle: 'Evaluaciones del curso',
              ),
            ),
            SizedBox(
              width: width,
              child: _buildMetricCard(
                icon: Icons.assignment_outlined,
                iconColor: const Color(0xFFD97706),
                count: '2',
                label: 'TAREAS PUBLICADAS',
                subtitle: 'Entregas programadas',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAdminKpisRow() {
    return FutureBuilder<Map<String, dynamic>>(
      future: ApiService.getAdminStats(),
      builder: (context, snapshot) {
        final data = snapshot.data ?? {};
        final kpis = data['kpis'] is Map ? data['kpis'] : {};
        final materias = kpis['materias_activas'] ?? 4;
        final alumnos = kpis['alumnos_registrados'] ?? 8;
        final docentes = kpis['plantilla_docente'] ?? 3;
        final solicitudes = kpis['solicitudes_pendientes'] ?? 5;

        return LayoutBuilder(
          builder: (context, constraints) {
            final double width = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: _buildMetricCard(
                    icon: Icons.school_rounded,
                    iconColor: const Color(0xFF2563EB),
                    count: '$materias',
                    label: 'MATERIAS ACTIVAS',
                    subtitle: 'Catálogo institucional',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _buildMetricCard(
                    icon: Icons.people_alt_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    count: '$alumnos',
                    label: 'ALUMNOS REGISTRADOS',
                    subtitle: 'Población estudiantil',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _buildMetricCard(
                    icon: Icons.assignment_ind_rounded,
                    iconColor: const Color(0xFF059669),
                    count: '$docentes',
                    label: 'PLANTILLA DOCENTE',
                    subtitle: 'Claustro académico',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _buildMetricCard(
                    icon: Icons.person_add_alt_1_rounded,
                    iconColor: const Color(0xFFD97706),
                    count: '$solicitudes',
                    label: 'SOLICITUDES NUEVAS',
                    subtitle: 'Pendientes de autorizar',
                    highlight: solicitudes > 0,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // DIRECTIVAS DE ACCIÓN DEL ADMINISTRADOR (Captura 2)
  // ---------------------------------------------------------------------------
  Widget _buildAdminActionDirectives(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: _buildActionCard(
                title: 'Alumnos',
                subtitle: 'Directorio de estudiantes matriculados.',
                btnLabel: 'Ver Alumnos (8)',
                icon: Icons.people_outline_rounded,
                onTap: () => _openUsersDirectoryModal(context, role: 'alumno', title: 'Directorio de Alumnos y Aspirantes'),
              ),
            ),
            SizedBox(
              width: width,
              child: _buildActionCard(
                title: 'Maestros',
                subtitle: 'Supervisa la plantilla docente.',
                btnLabel: 'Ver Maestros (3)',
                icon: Icons.school_outlined,
                onTap: () => _openUsersDirectoryModal(context, role: 'maestro', title: 'Plantilla de Maestros y Docentes'),
              ),
            ),
            SizedBox(
              width: width,
              child: _buildActionCard(
                title: 'Coordinación',
                subtitle: 'Supervisa coordinadores académicos.',
                btnLabel: 'Ver Coordinadores (1)',
                icon: Icons.badge_outlined,
                onTap: () => _openUsersDirectoryModal(context, role: 'coordinador', title: 'Directorio de Coordinadores Académicos'),
              ),
            ),
            SizedBox(
              width: width,
              child: _buildActionCard(
                title: 'Solicitudes',
                subtitle: 'Revisa y autoriza nuevas cuentas.',
                btnLabel: 'Revisar (5)',
                icon: Icons.person_add_alt_1_outlined,
                badgeCount: 5,
                highlight: true,
                onTap: () => _openSolicitudesModal(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required String btnLabel,
    required IconData icon,
    int? badgeCount,
    bool highlight = false,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
          width: highlight ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: highlight ? const Color(0xFFD97706) : const Color(0xFF2563EB), size: 22),
              if (badgeCount != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: highlight ? const Color(0xFFD97706) : const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: Text(btnLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminSolicitudesAlertCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.person_add_alt_1_rounded, color: Color(0xFFD97706)),
                  SizedBox(width: 8),
                  Text('Solicitudes Nuevas', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF78350F))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('5 pendientes', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '¡Tienes 5 cuentas por autorizar!\nNuevos usuarios han solicitado acceso desde la app móvil o web adjuntando su documento de identidad.',
            style: TextStyle(fontSize: 12.5, color: Color(0xFF92400E), height: 1.35),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openSolicitudesModal(context),
              icon: const Icon(Icons.verified_user_rounded, size: 16),
              label: const Text('Revisar y Validar Solicitudes'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openUsersDirectoryModal(BuildContext context, {required String role, required String title}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
              const Divider(),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: ApiService.getUsuariosAdmin(role: role),
                  builder: (context, snapshot) {
                    final users = snapshot.data ?? [];
                    if (users.isEmpty) return const Center(child: Text('No hay usuarios en esta categoría.'));

                    return ListView.separated(
                      controller: scrollController,
                      itemCount: users.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final u = users[index];
                        final name = u['fullname'] ?? u['nombre'] ?? 'Usuario';
                        final email = u['email'] ?? '';
                        final uRole = u['role'] ?? u['rol'] ?? 'alumno';

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF2563EB).withValues(alpha: 0.12),
                            child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'U', style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold)),
                          ),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                          subtitle: Text('$email • ${uRole.toUpperCase()}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          trailing: OutlinedButton.icon(
                            onPressed: () => _openEditUserModal(context, user: u),
                            icon: const Icon(Icons.edit_outlined, size: 14),
                            label: const Text('Editar', style: TextStyle(fontSize: 11.5)),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditUserModal(BuildContext context, {required Map<String, dynamic> user}) {
    final fullname = (user['fullname'] ?? user['nombre'] ?? '').toString();
    final nameParts = fullname.split(' ');
    final firstnameCtrl = TextEditingController(text: nameParts.first);
    final lastnameCtrl = TextEditingController(text: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '');
    final emailCtrl = TextEditingController(text: user['email'] ?? '');
    String selectedRole = (user['role'] ?? user['rol'] ?? 'alumno').toString().toLowerCase();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('✏️ Editar Información y Rol', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: firstnameCtrl, decoration: const InputDecoration(labelText: 'NOMBRE(S)', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: lastnameCtrl, decoration: const InputDecoration(labelText: 'APELLIDOS', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'CORREO ELECTRÓNICO', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(labelText: 'ROL EN LA PLATAFORMA', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'admin', child: Text('🛡️ Administrador del Sistema')),
                  DropdownMenuItem(value: 'alumno', child: Text('🎓 Alumno Oficial')),
                  DropdownMenuItem(value: 'aspirante', child: Text('📋 Aspirante')),
                  DropdownMenuItem(value: 'maestro', child: Text('🏫 Maestro (Docente Titular)')),
                  DropdownMenuItem(value: 'coordinador', child: Text('👔 Coordinador Académico')),
                ],
                onChanged: (val) {
                  if (val != null) setModalState(() => selectedRole = val);
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await ApiService.updateUsuarioAdmin(
                      userId: user['id'],
                      firstname: firstnameCtrl.text,
                      lastname: lastnameCtrl.text,
                      email: emailCtrl.text,
                      role: selectedRole,
                    );
                    if (mounted) {
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Usuario actualizado con éxito!')));
                      setState(() {});
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                  child: const Text('Guardar Cambios'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSolicitudesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('📋 Solicitudes de Registro Pendientes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
              const Divider(),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: ApiService.getSolicitudesAdmin(),
                  builder: (context, snapshot) {
                    final requests = snapshot.data ?? [];
                    if (requests.isEmpty) return const Center(child: Text('No hay solicitudes pendientes por revisar.'));

                    return ListView.separated(
                      controller: scrollController,
                      itemCount: requests.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        final fullname = req['fullname'] ?? 'Aspirante';
                        final email = req['email'] ?? '';
                        final role = req['requested_role'] ?? 'aspirante';

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(fullname, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(6)),
                                    child: Text(role.toUpperCase(), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFFD97706))),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(email, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () async {
                                        await ApiService.aprobarSolicitudAdmin(req['id']);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Cuenta aprobada y activada con éxito!'), backgroundColor: Color(0xFF059669)));
                                          setState(() {});
                                        }
                                      },
                                      icon: const Icon(Icons.check_rounded, size: 16),
                                      label: const Text('Aprobar'),
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () async {
                                        await ApiService.rechazarSolicitudAdmin(req['id']);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Solicitud rechazada.')));
                                          setState(() {});
                                        }
                                      },
                                      icon: const Icon(Icons.close_rounded, size: 16),
                                      label: const Text('Rechazar'),
                                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Modal: Crear Nueva Clase (Captura 9)
  void _openCreateCourseModal(BuildContext context) {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? selectedTeacherId;
    String? attachedFileName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.88,
          maxChildSize: 0.95,
          builder: (context, scrollController) => Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              controller: scrollController,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Crear Nueva Clase', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(ctx).pop()),
                  ],
                ),
                const Text('Configura los datos básicos, portada, profesor titular y asigna alumnos inscritos.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 16),

                // Section 1: Datos Generales
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📋 Datos Generales', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'NOMBRE DEL CURSO / MATERIA', hintText: 'ej. Arquitectura de Software', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'CÓDIGO O CLAVE DEL CURSO', hintText: 'ej. 2026-1 INF-ARQ', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'DESCRIPCIÓN DEL CURSO', border: OutlineInputBorder())),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Section 2: Imagen de Portada
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🖼️ Imagen de Portada', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final result = await FilePicker.platform.pickFiles(type: FileType.image);
                          if (result != null && result.files.isNotEmpty) {
                            setModalState(() {
                              attachedFileName = result.files.first.name;
                            });
                          }
                        },
                        icon: const Icon(Icons.upload_file_rounded, size: 16),
                        label: Text(attachedFileName ?? 'Seleccionar archivo portada', style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Section 3: Profesor de la Materia
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🎓 Profesor de la Materia', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      FutureBuilder<List<Map<String, dynamic>>>(
                        future: ApiService.getUsuariosAdmin(role: 'maestro'),
                        builder: (context, snapshot) {
                          final teachers = snapshot.data ?? [];
                          return DropdownButtonFormField<String>(
                            value: selectedTeacherId,
                            hint: const Text('-- Ninguno / Asignar después --', style: TextStyle(fontSize: 12)),
                            items: teachers.map((t) {
                              return DropdownMenuItem<String>(
                                value: t['id'].toString(),
                                child: Text('${t['fullname']} (${t['email']})', style: const TextStyle(fontSize: 12)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setModalState(() => selectedTeacherId = val);
                            },
                            decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (nameCtrl.text.trim().isEmpty) return;
                          await ApiService.crearNuevaClaseAdmin(
                            fullname: nameCtrl.text,
                            shortname: codeCtrl.text,
                            summary: descCtrl.text,
                            teacherId: selectedTeacherId,
                          );
                          if (mounted) {
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Clase creada y guardada con éxito!'), backgroundColor: Color(0xFF059669)));
                            setState(() {});
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Crear y Guardar Clase', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // COMPONENTES COMUNES
  // ---------------------------------------------------------------------------
  Widget _buildMetricCard({
    required IconData icon,
    required Color iconColor,
    required String count,
    required String label,
    required String subtitle,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
          width: highlight ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, Map<String, dynamic> course) {
    final title = course['fullname'] ?? course['nombre'] ?? 'Materia';
    final code = course['shortname'] ?? course['code'] ?? 'INF-401';
    final teacher = course['teacher_name'] ?? course['maestro'] ?? 'Docente';
    final courseId = course['id'] ?? 1;

    final rawImageUrl = course['image_url'] ?? course['imageUrl'] ?? course['imagen'];
    final imageUrl = (rawImageUrl != null && rawImageUrl.toString().isNotEmpty)
        ? ApiService.resolveUrl(rawImageUrl.toString())
        : 'http://192.168.82.230:8080/api/image.php?course_id=$courseId';

    final colorHexStr = (course['color'] ?? '#008CE3').toString().replaceAll('#', '');
    final colorVal = int.tryParse('FF$colorHexStr', radix: 16) ?? 0xFF008CE3;
    final fallbackColor = Color(colorVal);

    final alumnosCount = course['alumnos_count'] ?? course['students_count'] ?? 2;
    final tareasCount = course['tareas_count'] ?? 1;
    final examenesCount = course['examenes_count'] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 95,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: fallbackColor,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.black.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF059669),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _isAdmin ? '● Aula Activa' : (_isTeacher ? '● Aula Activa' : '● Inscrito'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Profesor: $teacher',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('👥 $alumnosCount Alumnos', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: Color(0xFFCBD5E1))),
                    const SizedBox(width: 8),
                    Text('📄 $examenesCount Exámenes', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: Color(0xFFCBD5E1))),
                    const SizedBox(width: 8),
                    Text('📝 $tareasCount Tareas', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CourseDetailScreen(
                          course: course,
                          userData: widget.userData,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: const Text('Entrar al Aula'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherShortcutsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Accesos Directos Docente', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Abre el Aula para Crear un Examen.')));
            },
            icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF2563EB)),
            label: const Text('Crear Examen o Evaluación'),
            style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF1E293B), minimumSize: const Size(double.infinity, 46), alignment: Alignment.centerLeft),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Abre el Aula para Asignar una Tarea.')));
            },
            icon: const Icon(Icons.assignment_outlined, color: Color(0xFFD97706)),
            label: const Text('Asignar Nueva Tarea'),
            style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF1E293B), minimumSize: const Size(double.infinity, 46), alignment: Alignment.centerLeft),
          ),
        ],
      ),
    );
  }

  Widget _buildAgendaCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded, color: Color(0xFF2563EB), size: 18),
                  SizedBox(width: 8),
                  Text('Agenda y Pendientes', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          SizedBox(height: 14),
          Icon(Icons.check_circle_outline_rounded, color: Color(0xFF059669), size: 36),
          SizedBox(height: 8),
          Text('¡Estás completamente al día!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAvanceGlobalCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        children: [
          Row(
            children: [
              Icon(Icons.pie_chart_outline_rounded, color: Color(0xFF2563EB), size: 18),
              SizedBox(width: 8),
              Text('Avance Global', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: 16),
          Text('100% PROGRESO', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAvancePorMateriaCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Avance por Materia', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Text('Seguridad Informática: 100%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
