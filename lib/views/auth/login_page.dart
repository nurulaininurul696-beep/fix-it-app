import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;
  List<String> _emailHistory = [];

  @override
  void initState() {
    super.initState();
    _loadEmailHistory();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Memuat riwayat email dari lokal storage
  Future<void> _loadEmailHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _emailHistory = prefs.getStringList('saved_emails') ?? [];
    });
  }

  // Menyimpan email baru ke riwayat lokal storage
  Future<void> _saveEmailToHistory(String email) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('saved_emails') ?? [];

    history.remove(email);
    history.insert(0, email);

    if (history.length > 5) {
      history = history.sublist(0, 5);
    }

    await prefs.setStringList('saved_emails', history);
    if (mounted) {
      setState(() {
        _emailHistory = history;
      });
    }
  }

  // Menghapus email dari riwayat
  Future<void> _removeEmailFromHistory(String email) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('saved_emails') ?? [];
    history.remove(email);
    await prefs.setStringList('saved_emails', history);
    if (mounted) {
      setState(() {
        _emailHistory = history;
      });
    }
  }

  Future<void> _handleLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Email dan Password wajib diisi!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Authenticate user via Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      User? user = userCredential.user;

      if (user != null) {
        // Simpan email ke riwayat lokal jika login berhasil
        await _saveEmailToHistory(email);

        DatabaseReference userRef =
        FirebaseDatabase.instance.ref().child('users').child(user.uid);

        // 2. Tandai akun di Realtime Database bahwa pengguna sudah pernah login
        await userRef.update({
          'hasLoggedIn': true,
          'lastLogin': ServerValue.timestamp,
        });

        // 3. Ambil data role dari database
        DataSnapshot snapshot = await userRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> userData =
          snapshot.value as Map<dynamic, dynamic>;
          String role = (userData['role'] ?? '').toString().toLowerCase();

          if (!mounted) return;

          // 4. Routing sesuai role
          if (role == 'mahasiswa') {
            Navigator.pushReplacementNamed(context, '/dashboard_mhs');
          } else if (role == 'admin') {
            Navigator.pushReplacementNamed(context, '/dashboard_admin');
          } else if (role == 'teknisi' || role == 'petugas') {
            Navigator.pushReplacementNamed(context, '/dashboard_teknisi');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('⚠️ Role tidak dikenal: $role')),
            );
          }
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('❌ Data akun tidak ditemukan di database.')),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Gagal masuk. Periksa email dan password.';
      if (e.code == 'user-not-found') {
        message = 'Pengguna tidak ditemukan.';
      } else if (e.code == 'wrong-password') {
        message = 'Password salah.';
      } else if (e.code == 'invalid-email') {
        message = 'Format email tidak valid.';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('❌ $message'), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('❌ Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ikon Kunci & Judul
                      Center(
                        child: Column(
                          children: [
                            Image.network(
                              'https://cdn-icons-png.flaticon.com/512/3064/3064155.png',
                              height: 60,
                              width: 60,
                              errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.vpn_key_outlined,
                                  size: 60, color: Color(0xFF1A3E68)),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A3E68),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Gunakan email resmi kampus untuk melanjutkan akses masuk',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Input Email dengan Autocomplete
                      const Text(
                        'Email kampus SSO',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A3E68),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return const Iterable<String>.empty();
                          }
                          return _emailHistory.where((String option) {
                            return option
                                .toLowerCase()
                                .contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        onSelected: (String selection) {
                          _emailController.text = selection;
                        },
                        fieldViewBuilder:
                            (context, controller, focusNode, onFieldSubmitted) {
                          controller.addListener(() {
                            _emailController.text = controller.text;
                          });

                          return TextField(
                            controller: controller,
                            focusNode: focusNode,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'kia_admin@univsm.ac.id',
                              hintStyle: TextStyle(
                                  color: Colors.grey.shade400, fontSize: 14),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                    color: Colors.grey.shade300, width: 1.5),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: Color(0xFF1A3E68), width: 1.5),
                              ),
                            ),
                          );
                        },
                        optionsViewBuilder: (context, onSelected, options) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4.0,
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              child: Container(
                                constraints: const BoxConstraints(maxHeight: 200),
                                width: MediaQuery.of(context).size.width - 56,
                                child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: options.length,
                                  separatorBuilder: (context, index) =>
                                  const Divider(height: 1),
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    final String option =
                                    options.elementAt(index);
                                    return ListTile(
                                      leading: const Icon(Icons.history,
                                          size: 18, color: Color(0xFF1A3E68)),
                                      title: Text(
                                        option,
                                        style: const TextStyle(
                                            fontSize: 14, color: Colors.black87),
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.close,
                                            size: 16, color: Colors.grey),
                                        onPressed: () {
                                          _removeEmailFromHistory(option);
                                        },
                                      ),
                                      onTap: () {
                                        onSelected(option);
                                      },
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Input Password
                      const Text(
                        'Password',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A3E68),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        obscureText: _isObscure,
                        decoration: InputDecoration(
                          hintText: '********',
                          hintStyle: TextStyle(
                              color: Colors.grey.shade400, fontSize: 14),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                                color: Colors.grey.shade300, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                                color: Color(0xFF1A3E68), width: 1.5),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.black87,
                            ),
                            onPressed: () {
                              setState(() {
                                _isObscure = !_isObscure;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Tombol Verifikasi Akun
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4682B4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _isLoading ? null : _handleLogin,
                          child: _isLoading
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : const Text(
                            'Verifikasi Akun',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}