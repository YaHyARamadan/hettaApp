import 'dart:typed_data';

import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;

class ProfileService {
  Future<UserProfile> _read() async {
    final user = AppServices.supabase.auth.currentUser;
    if (user == null) throw const UnauthorizedFailure('Not signed in.');
    final Map<String, dynamic>? row = await AppServices.supabase
        .from('profiles')
        .select('full_name,phone,avatar_url,is_plus,role')
        .eq('id', user.id)
        .maybeSingle();
    return UserProfile(
      id: user.id,
      fullName: '${row?['full_name'] ?? ''}',
      email: user.email ?? '',
      phone: '${row?['phone'] ?? ''}',
      avatarUrl: '${row?['avatar_url'] ?? ''}',
      isPlus: row?['is_plus'] == true,
      role: UserRole.parse(row?['role']),
    );
  }

  Future<UserProfile> getProfile() => supabaseGuard(_read);

  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
  }) => supabaseGuard(() async {
    final user = AppServices.supabase.auth.currentUser;
    if (user == null) throw const UnauthorizedFailure('Not signed in.');
    await AppServices.supabase
        .from('profiles')
        .update({'full_name': fullName, 'phone': phone})
        .eq('id', user.id);
    return _read();
  });

  Future<String> changeAvatar(Uint8List bytes, {required String extension}) =>
      supabaseGuard(() async {
        final user = AppServices.supabase.auth.currentUser;
        if (user == null) throw const UnauthorizedFailure('Not signed in.');
        final String path = '${user.id}/avatar.$extension';
        await AppServices.supabase.storage
            .from('avatars')
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(
                upsert: true,
                contentType: extension == 'png' ? 'image/png' : 'image/jpeg',
              ),
            );
        final String url =
            '${AppServices.supabase.storage.from('avatars').getPublicUrl(path)}'
            '?v=${DateTime.now().millisecondsSinceEpoch}';
        await AppServices.supabase
            .from('profiles')
            .update({'avatar_url': url})
            .eq('id', user.id);
        return url;
      });
}
