import 'dart:async';
import 'api_service.dart';

class SchoolService {
  /// Stream periódico de los cursos del alumno en sesión
  static Stream<List<Map<String, dynamic>>> streamCursos() {
    return Stream.multi((controller) {
      ApiService.getCursos().then((data) {
        if (!controller.isClosed) controller.add(data);
      }).catchError((_) {});

      final timer = Timer.periodic(const Duration(seconds: 4), (_) async {
        try {
          final data = await ApiService.getCursos();
          if (!controller.isClosed) controller.add(data);
        } catch (_) {}
      });

      controller.onCancel = () => timer.cancel();
    });
  }

  /// Stream periódico de publicaciones del canal
  static Stream<List<Map<String, dynamic>>> streamPublicaciones(
    int courseId, {
    String channel = 'general',
  }) {
    return Stream.multi((controller) {
      ApiService.getPosts(courseId, channel: channel).then((data) {
        if (!controller.isClosed) controller.add(data);
      }).catchError((_) {});

      final timer = Timer.periodic(const Duration(seconds: 3), (_) async {
        try {
          final data = await ApiService.getPosts(courseId, channel: channel);
          if (!controller.isClosed) controller.add(data);
        } catch (_) {}
      });

      controller.onCancel = () => timer.cancel();
    });
  }

  /// Enviar una nueva publicación o duda al canal
  static Future<void> publicarMensaje({
    required int courseId,
    required String authorName,
    required String authorEmail,
    required String authorRole,
    required String message,
    int parentId = 0,
    String channel = 'general',
  }) async {
    if (parentId > 0) {
      await ApiService.responderPost(
        postId: parentId,
        message: message,
      );
    } else {
      await ApiService.crearPost(
        courseId: courseId,
        message: message,
        channel: channel,
      );
    }
  }

  /// Stream periódico de las tareas de una materia
  static Stream<List<Map<String, dynamic>>> streamTareas(int courseId) {
    return Stream.multi((controller) {
      ApiService.getTareas(courseId).then((data) {
        if (!controller.isClosed) controller.add(data);
      }).catchError((_) {});

      final timer = Timer.periodic(const Duration(seconds: 4), (_) async {
        try {
          final data = await ApiService.getTareas(courseId);
          if (!controller.isClosed) controller.add(data);
        } catch (_) {}
      });

      controller.onCancel = () => timer.cancel();
    });
  }

  /// Entregar una tarea
  static Future<void> entregarTarea({
    required int taskId,
    required String studentName,
    required String studentEmail,
    required String content,
    String? fileUrl,
  }) async {
    await ApiService.entregarTarea(
      taskId: taskId,
      content: content,
      filePath: fileUrl,
    );
  }

  /// Stream periódico de archivos y recursos compartidos
  static Stream<List<Map<String, dynamic>>> streamArchivos(int courseId) {
    return Stream.multi((controller) {
      ApiService.getArchivos(courseId).then((data) {
        if (!controller.isClosed) controller.add(data);
      }).catchError((_) {});

      final timer = Timer.periodic(const Duration(seconds: 4), (_) async {
        try {
          final data = await ApiService.getArchivos(courseId);
          if (!controller.isClosed) controller.add(data);
        } catch (_) {}
      });

      controller.onCancel = () => timer.cancel();
    });
  }
}
