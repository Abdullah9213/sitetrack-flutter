import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late SupabaseClient _client;
  
  SupabaseClient get client => _client;
  User? get currentUser => _client.auth.currentUser;
  
  // Initialize Supabase
  Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  // Authentication methods
  Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUpWithEmail(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // Database operations for companies
  Future<List<Map<String, dynamic>>> getCompanies() async {
    final response = await _client
        .from(SupabaseConfig.companiesTable)
        .select();
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> createCompany(String name, String description) async {
    final response = await _client
        .from(SupabaseConfig.companiesTable)
        .insert({
          'name': name,
          'description': description,
        })
        .select()
        .single();
    return response;
  }

  // Database operations for sites
  Future<List<Map<String, dynamic>>> getSitesByCompany(String companyId) async {
    final response = await _client
        .from(SupabaseConfig.sitesTable)
        .select()
        .eq('company_id', companyId);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> insertSites(List<Map<String, dynamic>> sites) async {
    await _client
        .from(SupabaseConfig.sitesTable)
        .insert(sites);
  }

  // Search functionality
  Future<List<Map<String, dynamic>>> searchSites(String query) async {
    final response = await _client
        .from(SupabaseConfig.sitesTable)
        .select()
        .or('site_id.ilike.%$query%,location.ilike.%$query%,address.ilike.%$query%');
    return List<Map<String, dynamic>>.from(response);
  }

  // User profile operations
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final response = await _client
        .from(SupabaseConfig.usersTable)
        .select()
        .eq('id', userId)
        .maybeSingle();
    return response;
  }

  Future<void> createUserProfile({
    required String userId,
    required String email,
    required String name,
    String role = 'user',
    String? companyId,
  }) async {
    await _client
        .from(SupabaseConfig.usersTable)
        .insert({
          'id': userId,
          'email': email,
          'name': name,
          'role': role,
          'company_id': companyId,
        });
  }

  // File upload tracking
  Future<void> trackFileUpload({
    required String companyId,
    required String filename,
    required int recordsCount,
    required String uploadedBy,
  }) async {
    await _client
        .from(SupabaseConfig.fileUploadsTable)
        .insert({
          'company_id': companyId,
          'filename': filename,
          'records_count': recordsCount,
          'uploaded_by': uploadedBy,
        });
  }

  // Real-time subscriptions
  RealtimeChannel subscribeToSites(String companyId, Function(List<Map<String, dynamic>>) onData) {
    return _client
        .channel('sites_$companyId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: SupabaseConfig.sitesTable,
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'company_id',
            value: companyId,
          ),
          callback: (payload) async {
            // Fetch updated data when changes occur
            final sites = await getSitesByCompany(companyId);
            onData(sites);
          },
        )
        .subscribe();
  }
}
