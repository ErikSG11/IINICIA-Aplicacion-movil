class CourseModel {
  final int id;
  final String fullname;
  final String shortname;
  final String summary;
  final String teacherName;
  final String teacherEmail;
  final String color;
  final String imageUrl;
  final Map<String, dynamic> metrics;
  final List<Map<String, dynamic>> channels;

  CourseModel({
    required this.id,
    required this.fullname,
    required this.shortname,
    required this.summary,
    required this.teacherName,
    required this.teacherEmail,
    required this.color,
    required this.imageUrl,
    required this.metrics,
    required this.channels,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    final courseId = json['id'] is int ? json['id'] : int.parse(json['id'].toString());
    final rawImageUrl = json['image_url'] ?? json['imageUrl'] ?? json['imagen'] ?? '';
    final resolvedImage = rawImageUrl.toString().isNotEmpty
        ? rawImageUrl.toString()
        : 'http://192.168.82.230:8080/api/image.php?course_id=$courseId';

    return CourseModel(
      id: courseId,
      fullname: json['fullname'] ?? json['nombre'] ?? '',
      shortname: json['shortname'] ?? json['code'] ?? '',
      summary: json['summary'] ?? json['descripcion'] ?? '',
      teacherName: json['teacher_name'] ?? json['maestro'] ?? 'Docente ÍNICIA',
      teacherEmail: json['teacher_email'] ?? '',
      color: json['color'] ?? '#008CE3',
      imageUrl: resolvedImage,
      metrics: Map<String, dynamic>.from(json['metrics'] ?? {
        'publicaciones': 0,
        'tareas': 0,
        'archivos': 0,
      }),
      channels: json['channels'] is List
          ? List<Map<String, dynamic>>.from(json['channels'])
          : [
              {'id': 'general', 'name': 'General'},
              {'id': 'dudas', 'name': 'Dudas'},
              {'id': 'material', 'name': 'Material'},
            ],
    );
  }
}

class TaskModel {
  final int id;
  final String title;
  final String description;
  final int points;
  final int duedate;
  final String duedateFormatted;
  final String miEstado; // "pendiente" | "entregada"
  final String? calificacion;
  final Map<String, dynamic>? miEntrega;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
    required this.duedate,
    required this.duedateFormatted,
    required this.miEstado,
    this.calificacion,
    this.miEntrega,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      title: json['title'] ?? json['titulo'] ?? 'Tarea sin título',
      description: json['description'] ?? json['descripcion'] ?? '',
      points: json['points'] is int
          ? json['points']
          : (int.tryParse(json['points']?.toString() ?? '100') ?? 100),
      duedate: json['duedate'] is int
          ? json['duedate']
          : (int.tryParse(json['duedate']?.toString() ?? '0') ?? 0),
      duedateFormatted: json['duedate_formatted'] ?? json['fecha_limite'] ?? '',
      miEstado: json['mi_estado'] ?? 'pendiente',
      calificacion: json['calificacion']?.toString(),
      miEntrega: json['mi_entrega'] is Map
          ? Map<String, dynamic>.from(json['mi_entrega'])
          : null,
    );
  }
}

class PostModel {
  final int id;
  final int courseId;
  final String channel;
  final String title;
  final String message;
  final String authorName;
  final String authorEmail;
  final String authorRole;
  final String createdAt;
  final List<PostModel> replies;

  PostModel({
    required this.id,
    required this.courseId,
    required this.channel,
    required this.title,
    required this.message,
    required this.authorName,
    required this.authorEmail,
    required this.authorRole,
    required this.createdAt,
    required this.replies,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      courseId: json['course_id'] is int
          ? json['course_id']
          : (int.tryParse(json['course_id']?.toString() ?? '1') ?? 1),
      channel: json['channel'] ?? 'general',
      title: json['title'] ?? '',
      message: json['message'] ?? json['mensaje'] ?? '',
      authorName: json['author_name'] ?? json['autor'] ?? 'Usuario',
      authorEmail: json['author_email'] ?? '',
      authorRole: json['author_role'] ?? json['rol'] ?? 'alumno',
      createdAt: json['created_at'] ?? json['fecha'] ?? '',
      replies: json['replies'] is List
          ? (json['replies'] as List)
              .map((r) => PostModel.fromJson(Map<String, dynamic>.from(r)))
              .toList()
          : [],
    );
  }
}

class SharedFileModel {
  final int id;
  final String filename;
  final String fileurl;
  final String filesize;
  final String filetype;
  final String uploaderName;
  final String formattedDate;

  SharedFileModel({
    required this.id,
    required this.filename,
    required this.fileurl,
    required this.filesize,
    required this.filetype,
    required this.uploaderName,
    required this.formattedDate,
  });

  factory SharedFileModel.fromJson(Map<String, dynamic> json) {
    return SharedFileModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      filename: json['filename'] ?? json['nombre'] ?? 'archivo.pdf',
      fileurl: json['fileurl'] ?? json['url'] ?? '',
      filesize: json['filesize'] ?? json['tamano'] ?? '100 KB',
      filetype: json['filetype'] ?? json['tipo'] ?? 'document',
      uploaderName: json['uploader_name'] ?? json['subido_por'] ?? 'Docente',
      formattedDate: json['formatted_date'] ?? json['fecha'] ?? '',
    );
  }
}
