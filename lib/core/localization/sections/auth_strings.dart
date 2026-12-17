/// Kumpulan teks untuk alur Autentikasi dan Splash Screen.
class AuthStrings {
  final bool isEn;

  const AuthStrings({required this.isEn});

  String get tabLogin => isEn ? 'Login' : 'Login';
  String get tabRegister => isEn ? 'Register' : 'Register';

  String get loginTitle => isEn
      ? 'Welcome Back,\nPlease Sign In'
      : 'Selamat Datang Kembali, Silakan\nMasuk ke Akun';
  String get loginSubtitle => isEn
      ? 'Don\'t have an account? Tap register below'
      : 'Belum punya akun? Ketuk daftar di bawah';
  String get registerTitle => isEn
      ? 'Create Your New Account\nto Take the First Step'
      : 'Buat Akun Baru Anda untuk Mulai\nLangkah Pertama';
  String get registerSubtitle => isEn
      ? 'Already have an account? Sign in to continue your journey'
      : 'Sudah memiliki akun? Masuk untuk melanjutkan perjalanan';

  String get emailLabel => 'Email';
  String get emailHint => isEn ? 'Enter your email' : 'Masukkan email Anda';
  String get passwordLabel => isEn ? 'Password' : 'Kata Sandi';
  String get passwordHint =>
      isEn ? 'Password at least 8 characters' : 'Kata sandi minimal 8 karakter';
  String get fullNameLabel => isEn ? 'Full Name' : 'Nama Lengkap';
  String get fullNameHint =>
      isEn ? 'Enter your full name' : 'Masukkan nama lengkap Anda';

  String get rememberMe => isEn ? 'Remember Me' : 'Ingat Saya';
  String get forgotPassword => isEn ? 'Forgot Password?' : 'Lupa Kata Sandi?';

  String get loginButton => isEn ? 'Log In' : 'Log In';
  String get registerButton => isEn ? 'Register' : 'Register';
  String get orLoginWith => isEn ? 'or log in with' : 'atau login dengan';
  String get orRegisterWith =>
      isEn ? 'or register with' : 'atau register dengan';

  // Validation messages
  String get emailRequired =>
      isEn ? 'Email cannot be empty' : 'Email tidak boleh kosong';
  String get emailInvalid =>
      isEn ? 'Enter a valid email address' : 'Masukkan alamat email yang valid';
  String get passwordRequired =>
      isEn ? 'Password cannot be empty' : 'Kata sandi tidak boleh kosong';
  String get passwordMinLength => isEn
      ? 'Password must be at least 8 characters'
      : 'Kata sandi minimal harus 8 karakter';
  String get nameRequired =>
      isEn ? 'Full name cannot be empty' : 'Nama lengkap tidak boleh kosong';

  String translateError(String originalError) {
    final lowerError = originalError.toLowerCase();

    if (lowerError.contains('invalid login credentials') ||
        lowerError.contains('invalid credential') ||
        lowerError.contains('credentials do not match')) {
      return isEn
          ? 'Oops! The email or password you entered doesn\'t match. Please double check.'
          : 'Ups! Surel (email) atau kata sandi yang Anda masukkan belum cocok. Silakan periksa kembali ya.';
    }

    if (lowerError.contains('user already exists') ||
        lowerError.contains('email already in use')) {
      return isEn
          ? 'This email is already registered. Would you like to sign in instead?'
          : 'Surel ini sudah terdaftar di sistem kami. Apakah Anda ingin coba masuk saja?';
    }

    if (lowerError.contains('network') ||
        lowerError.contains('connection') ||
        lowerError.contains('failed host lookup')) {
      return isEn
          ? 'Your internet connection seems unstable. Please check your network and try again.'
          : 'Koneksi internet Anda sedang terganggu. Silakan periksa jaringan internet Anda dan coba lagi.';
    }

    if (lowerError.contains('password') && lowerError.contains('weak')) {
      return isEn
          ? 'Your password is too weak. Please use at least 8 characters.'
          : 'Kata sandi Anda terlalu lemah. Silakan gunakan kombinasi minimal 8 karakter.';
    }

    if (lowerError.contains('terjadi kesalahan sistem saat mencoba masuk:')) {
      return isEn
          ? 'A system error occurred while trying to sign in.'
          : originalError;
    }

    if (lowerError.contains('gagal masuk dengan google:')) {
      return isEn ? 'Failed to sign in with Google.' : originalError;
    }

    if (lowerError.contains('terjadi kesalahan sistem saat mendaftar')) {
      return isEn
          ? 'A system error occurred while creating your account.'
          : originalError;
    }

    if (lowerError.contains('mengirim email pemulihan')) {
      return isEn
          ? 'A system error occurred while sending the recovery email.'
          : originalError;
    }

    if (lowerError.contains('gagal memperoleh google id token')) {
      return isEn
          ? 'Failed to obtain Google ID Token.'
          : originalError;
    }

    if (lowerError.contains('gagal melakukan autentikasi dengan supabase')) {
      return isEn
          ? 'Failed to authenticate with Supabase.'
          : originalError;
    }

    if (lowerError.contains('pengguna tidak ditemukan')) {
      return isEn
          ? 'Sign in failed: User not found.'
          : originalError;
    }

    if (lowerError.contains('terjadi kesalahan pembuatan akun')) {
      return isEn
          ? 'Sign up failed: An error occurred while creating your account.'
          : originalError;
    }

    return isEn
        ? 'A system error occurred while processing your request. ($originalError)'
        : 'Terjadi kendala sistem saat memproses permintaan Anda. ($originalError)';
  }
}
