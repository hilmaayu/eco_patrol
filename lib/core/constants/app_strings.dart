class AppStrings {
  // --- GENERAL ---
  static const String appName = 'Eco Patrol';
  static const String loading = 'Memuat data...';
  static const String processing = 'Memproses...';
  static const String error = 'Terjadi kesalahan';
  static const String cancel = 'Batal';
  static const String save = 'Simpan';

  // --- AUTH ---
  static const String loginTitle = 'Eco Patrol Login';
  static const String registerTitle = 'Buat Akun Eco Patrol';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String confirmPasswordLabel = 'Ulangi Password';
  static const String loginButton = 'MASUK';
  static const String errorLogin = 'Email atau Password salah.';
  static const String registerButton = 'DAFTAR SEKARANG';
  static const String toRegisterText = 'Belum punya akun?';
  static const String toRegister2Text = 'Daftar disini';
  static const String toLoginText = 'Sudah punya akun?';
  static const String toLogin2Text = 'Login disini';
  static const String successRegister = 'Akun berhasil dibuat! Silakan Login.';
  static const String errorPasswordMismatch = 'Password tidak sama';
  static const String errorRequired = 'Wajib diisi';
  static const String errorMinLength = 'Min 6 karakter';

  // --- DASHBOARD ---
  static const String dashboardTitle = 'Dashboard Eco Patrol';
  static const String fabLabel = 'Lapor Sampah';
  static const String roleAdmin = 'Admin';
  static const String roleWarga = 'Warga';
  static const String totalLabel = 'Total:';
  static const String tabAllReports = 'Semua Laporan';
  static const String tabMyReports = 'Laporan Saya';
  static const String emptyTitleAdmin = 'Belum ada laporan';
  static const String emptyTitleWarga = 'Belum ada laporan Anda';
  static const String emptyAdmin = 'Tunggu warga membuat laporan pertama';
  static const String emptyWarga =
      'Tekan tombol \'Lapor Sampah\' di bawah untuk membuat laporan';

  // --- REPORT ---
  static const String addReportTitle = 'Buat Laporan Baru';
  static const String detailTitle = 'Detail Laporan';
  static const String editTitle = 'Tandai Selesai';
  static const String labelTitle = 'Judul Laporan';
  static const String labelDesc = 'Deskripsi Detail';
  static const String btnPickGallery = 'Pilih dari Galeri';
  static const String btnPickCamera = 'Ambil dari Kamera';
  static const String btnTakePhoto = 'Ambil Foto Laporan';
  static const String btnRemovePhoto = 'Hapus Foto';
  static const String locationPlaceholder = 'Lokasi belum ditandai';
  static const String btnSubmit = 'Kirim Laporan';
  static const String successReport = 'Laporan berhasil dibuat!';
  static const String errorIncomplete =
      'Harap lengkapi Judul, Deskripsi, Foto, dan Lokasi.';

  static const String infoSection = 'Informasi Laporan';
  static const String descSection = 'Deskripsi Laporan';
  static const String photoSection = 'Foto Laporan';
  static const String photoBefore = 'Foto Sebelum (Pelapor)';
  static const String photoAfter = 'Foto Sesudah (Petugas)';
  static const String photoEmptyBefore = 'Belum ada foto pelapor';
  static const String photoEmptyAfter = 'Belum ada foto hasil pengerjaan';
  static const String locationSection = 'Lokasi Laporan';
  static const String timeSection = 'Waktu Pelaporan';
  static const String handledSection = 'Waktu Ditangani';
  static const String noteSection = 'Catatan Petugas';
  static const String errorLoadImage = 'Gagal memuat gambar';

  static const String statusPending = 'PENDING';
  static const String statusCompleted = 'SELESAI';
  static const String msgPending = 'Menunggu penanganan petugas';
  static const String msgCompleted = 'Laporan selesai ditangani';

  static const String btnMarkComplete = 'Tandai Laporan Selesai';
  static const String btnDelete = 'Hapus Laporan';
  static const String confirmDeleteTitle = 'Konfirmasi Hapus';
  static const String confirmDeleteMsg =
      'Apakah Anda yakin ingin menghapus laporan ini? Tindakan ini tidak dapat dibatalkan.';
  static const String successDelete = 'Laporan berhasil dihapus!';
  static const String successUpdate = 'Laporan Selesai!';

  static const String labelNote = 'Catatan Petugas';
  static const String hintNote = 'Jelaskan tindakan penanganan...';
  static const String labelProofPhoto = 'Foto Bukti Pengerjaan';
  static const String tapToTake = 'Tap untuk ambil foto';
  static const String errorNoPhoto = 'Foto bukti wajib ada!';
  static const String errorNoteMin = 'Catatan minimal 5 karakter';

  // --- SETTINGS ---
  static const String settingsTitle = 'Pengaturan';
  static const String guestUser = 'Tamu';
  static const String sectionAppearance = 'Tampilan';
  static const String labelDarkMode = 'Mode Gelap';
  static const String subLabelDarkMode = 'Aktifkan tema gelap untuk aplikasi';
  static const String sectionAccount = 'Akun';
  static const String btnLogout = 'Keluar Akun';
}
