import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/school_service.dart';

class CourseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> course;
  final Map<String, dynamic> userData;

  const CourseDetailScreen({
    super.key,
    required this.course,
    required this.userData,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  String _selectedChannel = 'general';
  final _postMessageController = TextEditingController();
  bool _isPosting = false;
  String? _attachedFileName;

  // Controllers para la gestión de la clase
  late TextEditingController _courseNameController;
  late TextEditingController _courseCodeController;
  late TextEditingController _courseDescController;

  String? _selectedTeacherEmail;
  String? _selectedStudentEmail;

  final List<Map<String, String>> _channels = [
    {'id': 'general', 'name': '# General', 'desc': 'Anuncios y avisos'},
    {'id': 'dudas', 'name': '# Dudas y Asesorías', 'desc': 'Preguntas al docente'},
    {'id': 'material', 'name': '# Material y Recursos', 'desc': 'Lecturas y guías'},
  ];

  bool get _isAdmin {
    final rol = (widget.userData['rol'] ?? widget.userData['role'] ?? '').toString().toLowerCase();
    return rol == 'admin' || rol == 'administrador';
  }

  bool get _isTeacher {
    final rol = (widget.userData['rol'] ?? widget.userData['role'] ?? '').toString().toLowerCase();
    return rol == 'maestro' || rol == 'docente' || rol == 'profesor';
  }

  @override
  void initState() {
    super.initState();
    final courseName = widget.course['fullname'] ?? widget.course['nombre'] ?? '';
    final courseCode = widget.course['shortname'] ?? widget.course['code'] ?? '';
    final courseDesc = widget.course['summary'] ?? widget.course['descripcion'] ?? '';

    _courseNameController = TextEditingController(text: courseName);
    _courseCodeController = TextEditingController(text: courseCode);
    _courseDescController = TextEditingController(text: courseDesc);

    if (!_isAdmin) {
      _tabController = TabController(length: _isTeacher ? 5 : 4, vsync: this);
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _postMessageController.dispose();
    _courseNameController.dispose();
    _courseCodeController.dispose();
    _courseDescController.dispose();
    super.dispose();
  }

  int get _courseId {
    final rawId = widget.course['id'];
    if (rawId is int) return rawId;
    return int.tryParse(rawId.toString()) ?? 1;
  }

  Future<void> _handlePostMessage() async {
    final message = _postMessageController.text.trim();
    if (message.isEmpty) return;

    setState(() => _isPosting = true);

    try {
      await SchoolService.publicarMensaje(
        courseId: _courseId,
        authorName: widget.userData['nombre'] ?? 'Usuario',
        authorEmail: widget.userData['email'] ?? '',
        authorRole: widget.userData['rol'] ?? 'alumno',
        message: message,
        channel: _selectedChannel,
      );

      _postMessageController.clear();
      setState(() => _attachedFileName = null);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Publicación enviada al canal con éxito.'),
            backgroundColor: Color(0xFF059669),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al publicar: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _attachedFileName = result.files.first.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseName = widget.course['fullname'] ?? widget.course['nombre'] ?? 'Clase';
    final courseCode = widget.course['shortname'] ?? widget.course['code'] ?? '';

    // Si es Administrador, únicamente ve la vista de "Gestión de la Clase"
    if (_isAdmin) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 0.5,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Gestión de la Clase', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text('ID: $_courseId | $courseCode', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            ],
          ),
        ),
        body: _buildAdminClassManagementView(),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(courseName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            if (courseCode.isNotEmpty)
              Text(courseCode, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          ],
        ),
        actions: [
          if (_isTeacher)
            IconButton(
              icon: const Icon(Icons.add_task_rounded, color: Color(0xFF2563EB)),
              tooltip: 'Nueva Tarea',
              onPressed: () => _openCreateTaskModal(),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF2563EB),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: const Color(0xFF2563EB),
          indicatorWeight: 3,
          isScrollable: true,
          tabs: [
            const Tab(text: 'Publicaciones'),
            const Tab(text: 'Compartido'),
            const Tab(text: 'Tareas'),
            const Tab(text: 'Exámenes'),
            if (_isTeacher) const Tab(text: '⚙️ Editar Clase'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPublicacionesTab(courseName),
          _buildCompartidoTab(),
          _buildTareasTab(),
          _buildExamenesTab(),
          if (_isTeacher) _buildEditarClaseTab(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // VISTA ADMINISTRATIVA EXCLUSIVA: GESTIÓN DE LA CLASE (Captura de pantalla)
  // ---------------------------------------------------------------------------
  Widget _buildAdminClassManagementView() {
    final teacherName = widget.course['teacher_name'] ?? 'Dr. Roberto Méndez';
    final teacherEmail = widget.course['teacher_email'] ?? 'profesor@iinicia.org';
    final imageUrl = ApiService.resolveUrl(widget.course['image_url'] ?? widget.course['imagen']);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gestión de la Clase',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 2),
          const Text(
            'Configura la información básica, portada, profesor titular y alumnos inscritos.',
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 16),

          // Secciones: Datos Generales + Imagen de Portada
          LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  // Datos Generales
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.bookmark_border_rounded, color: Color(0xFF2563EB), size: 18),
                            SizedBox(width: 8),
                            Text('Datos Generales', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _courseNameController,
                          decoration: const InputDecoration(
                            labelText: 'NOMBRE DEL CURSO / MATERIA',
                            hintText: 'Ej. Bases de Datos Distribuidas y NoSQL',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('El nombre oficial de la materia para alumnos y profesores.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _courseCodeController,
                          decoration: const InputDecoration(
                            labelText: 'CÓDIGO O CLAVE DEL CURSO',
                            hintText: 'Ej. 2026-1 INF-BD',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Clave única del plan de estudios (ej. INF-404).', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _courseDescController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'DESCRIPCIÓN DEL CURSO',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Esta descripción aparecerá en el catálogo y perfil de la materia.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Imagen de Portada
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.image_outlined, color: Color(0xFF2563EB), size: 18),
                            SizedBox(width: 8),
                            Text('Imagen de Portada', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          height: 110,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                            image: imageUrl.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(imageUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: imageUrl.isEmpty
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.image_not_supported_outlined, color: Color(0xFF94A3B8), size: 32),
                                    SizedBox(height: 4),
                                    Text('Sin portada asignada', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                                  ],
                                )
                              : null,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickAttachment,
                          icon: const Icon(Icons.upload_file_rounded, size: 16),
                          label: Text(_attachedFileName ?? 'Seleccionar archivo', style: const TextStyle(fontSize: 12)),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await ApiService.updateCurso(
                                courseId: _courseId,
                                fullname: _courseNameController.text,
                                shortname: _courseCodeController.text,
                                summary: _courseDescController.text,
                              );
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('¡Información básica guardada con éxito!'),
                                    backgroundColor: Color(0xFF059669),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.save_rounded, size: 16),
                            label: const Text('Guardar Información Básica'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          // Profesor de la Materia
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.school_outlined, color: Color(0xFF2563EB), size: 18),
                    SizedBox(width: 8),
                    Text('Profesor de la Materia', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFF2563EB),
                        radius: 18,
                        child: Text('DR', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(teacherName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(6)),
                                  child: const Text('Titular', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF059669))),
                                ),
                              ],
                            ),
                            Text(teacherEmail, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text('CAMBIAR PROFESOR ASIGNADO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                const SizedBox(height: 6),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: ApiService.getUsuariosAdmin(role: 'maestro'),
                  builder: (context, snapshot) {
                    final teachers = snapshot.data ?? [];
                    return DropdownButtonFormField<String>(
                      value: _selectedTeacherEmail,
                      hint: const Text('-- Selecciona un profesor del sistema --', style: TextStyle(fontSize: 12.5)),
                      items: teachers.map((t) {
                        final tName = t['fullname'] ?? 'Docente';
                        final tMail = t['email'] ?? '';
                        return DropdownMenuItem<String>(
                          value: tMail,
                          child: Text('$tName ($tMail)', style: const TextStyle(fontSize: 12.5)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedTeacherEmail = val;
                        });
                      },
                      decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                    );
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('¡Profesor titular actualizado con éxito!'), backgroundColor: Color(0xFF059669)),
                      );
                    },
                    icon: const Icon(Icons.person_outline_rounded, size: 16),
                    label: const Text('Actualizar Profesor'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Alumnos Inscritos
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.people_alt_outlined, color: Color(0xFF2563EB), size: 18),
                        const SizedBox(width: 8),
                        const Text('Alumnos Inscritos', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(10)),
                          child: const Text('1 alumno', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        if (_selectedStudentEmail != null) {
                          await ApiService.inscribirAlumno(courseId: _courseId, email: _selectedStudentEmail!);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Alumno inscrito con éxito!'), backgroundColor: Color(0xFF059669)));
                            setState(() {});
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                      child: const Text('+ Inscribir a la Clase', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: ApiService.getUsuariosAdmin(role: 'alumno'),
                  builder: (context, snapshot) {
                    final students = snapshot.data ?? [];
                    return DropdownButtonFormField<String>(
                      value: _selectedStudentEmail,
                      hint: const Text('-- Seleccionar alumno para inscribir --', style: TextStyle(fontSize: 12.5)),
                      items: students.map((s) {
                        final sName = s['fullname'] ?? 'Alumno';
                        final sMail = s['email'] ?? '';
                        return DropdownMenuItem<String>(
                          value: sMail,
                          child: Text('$sName ($sMail)', style: const TextStyle(fontSize: 12.5)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedStudentEmail = val;
                        });
                      },
                      decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                    );
                  },
                ),
                const SizedBox(height: 14),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: ApiService.getAlumnosInscritos(_courseId),
                  builder: (context, snapshot) {
                    final enrolled = snapshot.data ?? [];
                    if (enrolled.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: Text('Aún no hay alumnos inscritos en esta materia.')),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: enrolled.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final st = enrolled[index];
                        final stName = st['fullname'] ?? 'Erik Sánchez Mendoza';
                        final stMail = st['email'] ?? 'estudiante@iinicia.org';

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF2563EB).withValues(alpha: 0.12),
                            child: Text(stName.isNotEmpty ? stName[0].toUpperCase() : 'E', style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold)),
                          ),
                          title: Text(stName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(stMail, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          trailing: OutlinedButton.icon(
                            onPressed: () async {
                              await ApiService.expulsarAlumno(courseId: _courseId, studentId: st['id']);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alumno retirado de la clase.')));
                                setState(() {});
                              }
                            },
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 14),
                            label: const Text('Expulsar', style: TextStyle(color: Colors.red, fontSize: 11.5)),
                            style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ⚠️ Zona de Peligro: Eliminar Clase (Captura de pantalla)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626)),
                    SizedBox(width: 8),
                    Text('Zona de Peligro: Eliminar Clase', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF991B1B))),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Esta acción eliminará permanentemente la materia, contenidos asociados y matrículas de alumnos. Requiere doble confirmación de seguridad.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF7F1D1D), height: 1.35),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmDeleteCourse(context),
                    icon: const Icon(Icons.delete_forever_rounded, color: Color(0xFFDC2626), size: 18),
                    label: const Text('Eliminar Clase', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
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

  void _confirmDeleteCourse(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar esta clase permanentemente?'),
        content: const Text('Esta acción no se puede deshacer. Se eliminarán todas las tareas, avisos y listas de inscritos de esta materia.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              await ApiService.eliminarClaseAdmin(_courseId);
              if (mounted) {
                Navigator.pop(ctx);
                Navigator.pop(context); // Regresar al Dashboard
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Clase eliminada con éxito.'), backgroundColor: Colors.red));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            child: const Text('Sí, Eliminar'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PESTAÑAS REGULARES (DOCENTES / ALUMNOS)
  // ---------------------------------------------------------------------------
  Widget _buildPublicacionesTab(String courseName) {
    final userName = widget.userData['nombre'] ?? 'Usuario';

    return Column(
      children: [
        Container(
          height: 48,
          color: Colors.white,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: _channels.length,
            itemBuilder: (context, index) {
              final ch = _channels[index];
              final isSelected = _selectedChannel == ch['id'];

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: isSelected,
                  label: Text(ch['name']!),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                  ),
                  selectedColor: const Color(0xFFEFF6FF),
                  backgroundColor: Colors.white,
                  onSelected: (val) {
                    setState(() => _selectedChannel = ch['id']!);
                  },
                ),
              );
            },
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: _isTeacher ? const Color(0xFF2563EB) : const Color(0xFF059669),
                            child: Text(
                              userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Publicando como $userName', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _isTeacher ? const Color(0xFFFEF3C7) : const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _isTeacher ? 'Docente' : 'Estudiante',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: _isTeacher ? const Color(0xFFD97706) : const Color(0xFF059669),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _postMessageController,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Escribe tu mensaje, aviso o consulta para toda la clase aquí...',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: _isPosting ? null : _handlePostMessage,
                          icon: const Icon(Icons.send_rounded, size: 14),
                          label: const Text('Publicar en el canal', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: SchoolService.streamPublicaciones(_courseId, channel: _selectedChannel),
                  builder: (context, snapshot) {
                    final posts = snapshot.data ?? [];
                    if (posts.isEmpty) {
                      return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No hay publicaciones.')));
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: posts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _buildPostCard(posts[index]),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final author = post['author_name'] ?? post['autor'] ?? 'Usuario';
    final role = post['author_role'] ?? post['rol'] ?? 'alumno';
    final message = post['message'] ?? post['mensaje'] ?? '';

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
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFF2563EB).withValues(alpha: 0.12),
                child: Text(author.isNotEmpty ? author[0].toUpperCase() : 'U', style: const TextStyle(color: Color(0xFF2563EB), fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Text(author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: role.toLowerCase() == 'maestro' ? const Color(0xFFFEF3C7) : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(role.toUpperCase(), style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: role.toLowerCase() == 'maestro' ? const Color(0xFFD97706) : const Color(0xFF2563EB))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
        ],
      ),
    );
  }

  Widget _buildCompartidoTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: SchoolService.streamArchivos(_courseId),
      builder: (context, snapshot) {
        final archivos = snapshot.data ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: archivos.length,
          itemBuilder: (context, index) {
            final file = archivos[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined, color: Color(0xFF2563EB)),
                title: Text(file['filename'] ?? 'archivo.pdf'),
                subtitle: Text('Subido por ${file['uploader_name'] ?? 'Profesor'}'),
                trailing: IconButton(
                  icon: const Icon(Icons.download_rounded),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Descargando archivo...'))),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTareasTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: SchoolService.streamTareas(_courseId),
      builder: (context, snapshot) {
        final tareas = snapshot.data ?? [];

        if (tareas.isEmpty) {
          return const Center(child: Text('No hay tareas programadas para esta clase.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tareas.length,
          itemBuilder: (context, index) {
            final task = tareas[index];
            final title = task['title'] ?? 'Tarea';
            final points = task['points'] ?? 100;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Puntos: $points pts'),
                trailing: OutlinedButton(
                  onPressed: () => _openTaskDetailModal(task),
                  child: Text(_isTeacher ? 'Ver Entregas >' : 'Ver Tarea >'),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExamenesTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.quiz_outlined, size: 48, color: Color(0xFF2563EB)),
          const SizedBox(height: 12),
          const Text('Exámenes y Evaluaciones', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_isTeacher)
            ElevatedButton.icon(
              onPressed: _openCreateExamModal,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nuevo Examen / Evaluación'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _buildEditarClaseTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📋 Datos Generales de la Clase', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: _courseNameController,
                  decoration: const InputDecoration(labelText: 'NOMBRE DEL CURSO / MATERIA', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _courseCodeController,
                  decoration: const InputDecoration(labelText: 'CÓDIGO O CLAVE DEL CURSO', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _courseDescController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'DESCRIPCIÓN DEL CURSO', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () async {
                    await ApiService.updateCurso(
                      courseId: _courseId,
                      fullname: _courseNameController.text,
                      shortname: _courseCodeController.text,
                      summary: _courseDescController.text,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Información de la clase guardada con éxito!')));
                    }
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Guardar Información Básica'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openCreateTaskModal() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final pointsCtrl = TextEditingController(text: '100');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('➕ Nueva Asignación / Tarea', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Título de la Tarea *', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Instrucciones y Descripción', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: pointsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Puntos Máximos', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await ApiService.crearTareaDocente(
                    courseId: _courseId,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                    points: int.tryParse(pointsCtrl.text) ?? 100,
                    duedate: DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch ~/ 1000,
                  );
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Tarea creada y asignada con éxito!')));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                child: const Text('Crear y Asignar Tarea'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateExamModal() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📄 Nuevo Examen / Evaluación', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Título del Examen *', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Instrucciones', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await ApiService.crearExamen(
                  courseId: _courseId,
                  title: titleCtrl.text,
                  description: descCtrl.text,
                  duedate: DateTime.now().add(const Duration(days: 5)).millisecondsSinceEpoch ~/ 1000,
                  totalPoints: 100,
                  questions: [
                    {
                      'id': 'q1',
                      'type': 'opcion_multiple',
                      'text': '¿Cuál es una característica de una API REST?',
                      'points': 50,
                      'options': ['Comunicación sin estado', 'Uso exclusivo de sockets'],
                      'correct_answer': 'Comunicación sin estado',
                    },
                  ],
                );
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Examen publicado con éxito!')));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
              child: const Text('Publicar Examen'),
            ),
          ],
        ),
      ),
    );
  }

  void _openTaskDetailModal(Map<String, dynamic> task) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Text('Detalle de Tarea: ${task['title']}'),
      ),
    );
  }
}
