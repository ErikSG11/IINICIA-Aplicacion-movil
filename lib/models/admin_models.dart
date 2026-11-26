class AdminKpisModel {
  final int materiasActivas;
  final int alumnosRegistrados;
  final int plantillaDocente;
  final int coordinadores;
  final int solicitudesPendientes;
  final int totalUsuarios;

  AdminKpisModel({
    required this.materiasActivas,
    required this.alumnosRegistrados,
    required this.plantillaDocente,
    required this.coordinadores,
    required this.solicitudesPendientes,
    required this.totalUsuarios,
  });

  factory AdminKpisModel.fromJson(Map<String, dynamic> json) {
    final kpis = json['kpis'] is Map ? json['kpis'] : json;
    final comunidad = json['comunidad'] is Map ? json['comunidad'] : {};

    return AdminKpisModel(
      materiasActivas: kpis['materias_activas'] is int ? kpis['materias_activas'] : (int.tryParse(kpis['materias_activas']?.toString() ?? '4') ?? 4),
      alumnosRegistrados: kpis['alumnos_registrados'] is int ? kpis['alumnos_registrados'] : (int.tryParse(kpis['alumnos_registrados']?.toString() ?? '8') ?? 8),
      plantillaDocente: kpis['plantilla_docente'] is int ? kpis['plantilla_docente'] : (int.tryParse(kpis['plantilla_docente']?.toString() ?? '3') ?? 3),
      coordinadores: kpis['coordinadores'] is int ? kpis['coordinadores'] : (int.tryParse(kpis['coordinadores']?.toString() ?? '1') ?? 1),
      solicitudesPendientes: kpis['solicitudes_pendientes'] is int ? kpis['solicitudes_pendientes'] : (int.tryParse(kpis['solicitudes_pendientes']?.toString() ?? '5') ?? 5),
      totalUsuarios: comunidad['total_usuarios'] is int ? comunidad['total_usuarios'] : (int.tryParse(comunidad['total_usuarios']?.toString() ?? '12') ?? 12),
    );
  }
}

class SolicitudItemModel {
  final int id;
  final String fullname;
  final String email;
  final String requestedRole;
  final String documentName;
  final String documentUrl;
  final String formattedDate;

  SolicitudItemModel({
    required this.id,
    required this.fullname,
    required this.email,
    required this.requestedRole,
    required this.documentName,
    required this.documentUrl,
    required this.formattedDate,
  });

  factory SolicitudItemModel.fromJson(Map<String, dynamic> json) {
    return SolicitudItemModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      fullname: json['fullname'] ?? json['nombre_completo'] ?? 'Aspirante',
      email: json['email'] ?? json['correo'] ?? '',
      requestedRole: json['requested_role'] ?? json['rol'] ?? 'aspirante',
      documentName: json['document_name'] ?? json['documento'] ?? 'documento_identidad.pdf',
      documentUrl: json['document_url'] ?? json['url'] ?? '',
      formattedDate: json['formatted_date'] ?? json['fecha'] ?? '',
    );
  }
}

class AdminUserItemModel {
  final dynamic id;
  final String fullname;
  final String email;
  final String username;
  final String role;
  final List<String> classes;

  AdminUserItemModel({
    required this.id,
    required this.fullname,
    required this.email,
    required this.username,
    required this.role,
    required this.classes,
  });

  factory AdminUserItemModel.fromJson(Map<String, dynamic> json) {
    return AdminUserItemModel(
      id: json['id'] ?? 0,
      fullname: json['fullname'] ?? json['nombre'] ?? 'Usuario',
      email: json['email'] ?? '',
      username: json['username'] ?? json['usuario'] ?? '',
      role: json['role'] ?? json['rol'] ?? 'alumno',
      classes: json['classes'] is List
          ? List<String>.from(json['classes'])
          : json['clases'] is List
              ? List<String>.from(json['clases'])
              : [],
    );
  }
}
