import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_app/core/localization/sections/account_strings.dart';
import 'package:recommendation_app/features/auth/models/user_model.dart';

void main() {
  group('UserModel & AccountStrings', () {
    test('parses user_code, full_name, avatar_url, and preserves copyWith', () {
      final raw = <String, dynamic>{
        'user_id': 'user-123',
        'user_code': 'USR-001',
        'full_name': 'Sinta Wijaya',
        'email': 'sinta@example.com',
        'avatar_url': 'https://example.com/avatar.jpg',
        'role': 'user',
        'is_active': true,
        'created_at': '2026-12-01T08:30:00.000Z',
        'updated_at': '2026-12-19T10:00:00.000Z',
      };

      final user = UserModel.fromJson(raw);
      expect(user.idUser, 'user-123');
      expect(user.userCode, 'USR-001');
      expect(user.namaLengkap, 'Sinta Wijaya');
      expect(user.email, 'sinta@example.com');
      expect(user.fotoProfile, 'https://example.com/avatar.jpg');
      expect(user.role, UserRole.user);
      expect(user.statusAkun, isTrue);
      expect(user.updatedAt, isNotNull);

      final updated = user.copyWith(
        namaLengkap: 'Sinta Dewi',
        fotoProfile: 'https://example.com/new.jpg',
      );
      expect(updated.namaLengkap, 'Sinta Dewi');
      expect(updated.fotoProfile, 'https://example.com/new.jpg');
      expect(updated.userCode, 'USR-001');
      expect(updated.toJson()['full_name'], 'Sinta Dewi');
    });

    test('provides localized account profile labels and formatted dates', () {
      const id = AccountStrings(isEn: false);
      const en = AccountStrings(isEn: true);

      expect(id.profileTitle, 'Profil Akun');
      expect(en.profileTitle, 'Account Profile');
      expect(id.saveProfileBtn, 'Simpan Perubahan');
      expect(en.saveProfileBtn, 'Save Changes');

      final sampleDate = DateTime(2026, 12, 19, 7, 5);
      expect(id.formatDate(sampleDate), '19 Des 2026');
      expect(en.formatDate(sampleDate), '19 Dec 2026');
      expect(id.formatDateTime(sampleDate), '19 Des 2026 · 07:05');
    });
  });
}
