import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://nyafinosddiniujwxlkr.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im55YWZpbm9zZGRpbml1and4bGtyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTMyNzg3ODAsImV4cCI6MjEwODg1NDc4MH0.x9QotCRtEfXnx1mdfGcnqk85QgDrQdw71R4InEkV_68';

  static SupabaseClient get client => Supabase.instance.client;

  /// Inicializa Supabase al arrancar la app
  static Future<void> init() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  /// Inicia sesión verificando cuentas demo y cuentas aprobadas por el Administrador
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    // 1. Cuentas demo predeterminadas
    if (cleanEmail == 'admin@iinicia.org' && cleanPass == 'admin123') {
      return {
        'nombre': 'Administrador General',
        'email': cleanEmail,
        'rol': 'admin',
        'isDemo': true,
      };
    } else if (cleanEmail == 'profesor@iinicia.org' &&
        (cleanPass == 'profesor123' || cleanPass == '12345678')) {
      return {
        'nombre': 'Dr. Roberto Méndez',
        'email': cleanEmail,
        'rol': 'maestro',
        'isDemo': true,
      };
    } else if (cleanEmail == 'estudiante@iinicia.org' &&
        (cleanPass == '12345678' || cleanPass == 'demo123')) {
      return {
        'nombre': 'Erik Sánchez Mendoza',
        'email': cleanEmail,
        'rol': 'alumno',
        'isDemo': true,
      };
    }

    // 2. Consulta de usuario en Supabase (tabla mdl_iinicia_solicitudes)
    final res = await client
        .from('mdl_iinicia_solicitudes')
        .select()
        .eq('email', cleanEmail)
        .maybeSingle();

    if (res == null) {
      throw const AuthException('No existe ninguna cuenta registrada con este correo electrónico.');
    }

    if (res['password'] != cleanPass) {
      throw const AuthException('Contraseña incorrecta.');
    }

    final status = (res['status'] ?? 'pendiente').toString().toLowerCase();
    if (status == 'pendiente') {
      throw const AuthException('Tu cuenta aún está pendiente de aprobación por el Administrador en la web.');
    } else if (status == 'rechazado') {
      throw const AuthException('Tu solicitud de registro ha sido rechazada por el Administrador.');
    }

    // Cuenta aprobada: retornar datos del usuario
    return {
      'id': res['id'],
      'nombre': res['fullname'] ?? res['nombre_completo'] ?? cleanEmail.split('@').first,
      'email': res['email'],
      'rol': res['requested_role'] ?? res['role'] ?? 'alumno',
      'estado': 'aprobado',
      'isDemo': false,
    };
  }

  /// Envía la solicitud de registro a la tabla mdl_iinicia_solicitudes con estado pendiente
  static Future<void> signUp({
    required String nombre,
    required String email,
    required String password,
    required String rol,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    
    // Verificar si ya existe una solicitud con este correo
    final existing = await client
        .from('mdl_iinicia_solicitudes')
        .select('id, status')
        .eq('email', cleanEmail)
        .maybeSingle();

    if (existing != null) {
      if (existing['status'] == 'aprobado') {
        throw const AuthException('Ya existe una cuenta activa con este correo. Por favor inicia sesión.');
      } else {
        throw const AuthException('Ya existe una solicitud pendiente registrada con este correo.');
      }
    }

    await client.from('mdl_iinicia_solicitudes').insert({
      'fullname': nombre.trim(),
      'nombre_completo': nombre.trim(),
      'email': cleanEmail,
      'password': password.trim(),
      'role': rol.toLowerCase(),
      'requested_role': rol.toLowerCase(),
      'status': 'pendiente',
    });
  }

  static Future<void> signOut() async {
    // Limpiar sesión local
    await client.auth.signOut();
  }
}
