import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Alamat backend
// - Emulator Android : otomatis 10.0.2.2
// - Chrome / Windows : otomatis localhost
// - HP asli          : isi lanHost dengan IP LAN PC (cek `ipconfig`), mis. '192.168.1.5'
// ---------------------------------------------------------------------------
const String lanHost = ''; // Kosongkan untuk Chrome di PC. Isi IP LAN (cek ipconfig) jika pakai HP.

String get baseUrl {
  if (lanHost.isNotEmpty) return 'http://$lanHost:3000/api/v1';
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000/api/v1';
  }
  return 'http://localhost:3000/api/v1';
}

// ---------------------------------------------------------------------------
// Google SSO (OAuth 2.0 Web Client ID dari Google Cloud Console)
// Wajib diisi jika menjalankan SSO Login Google di Flutter Web (Chrome).
// Contoh: '1234567890-xxxx.apps.googleusercontent.com'
// ---------------------------------------------------------------------------
const String googleWebClientId = '378928711113-rrmk1gda9816hqi9n85ibdc51q8jtrhe.apps.googleusercontent.com';

// Warna
const Color kGreen = Color(0xFF2F6B4F);
const Color kHoney = Color(0xFFE0A526);