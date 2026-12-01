import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  runApp(const ChatUhhApp());
}

class RomanticColors {
  static const Color blushBg = Color(0xFFFFF5F8);
  static const Color softPink = Color(0xFFFFE4EC);
  static const Color rosePrimary = Color(0xFFFF6B9D);
  static const Color deepRose = Color(0xFFE91E63);
  static const Color roseGold = Color(0xFFF48FB1);
  static const Color darkPlum = Color(0xFF4A152C);
  static const Color mutedMauve = Color(0xFF8E5A6E);
}

class ChatUhhApp extends StatelessWidget {
  const ChatUhhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'chat uhh💖',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: RomanticColors.blushBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: RomanticColors.rosePrimary,
          primary: RomanticColors.rosePrimary,
          secondary: RomanticColors.roseGold,
          surface: RomanticColors.blushBg,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: RomanticColors.rosePrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: RomanticColors.mutedMauve, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: RomanticColors.roseGold.withOpacity(0.5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: RomanticColors.roseGold.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: RomanticColors.deepRose, width: 1.6),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: RomanticColors.deepRose),
              ),
            );
          }
          if (snapshot.hasData) {
            return const MainNavigationScreen();
          }
          return const RomanticAuthScreen();
        },
      ),
    );
  }
}

class RomanticAuthScreen extends StatefulWidget {
  const RomanticAuthScreen({super.key});

  @override
  State<RomanticAuthScreen> createState() => _RomanticAuthScreenState();
}

class _RomanticAuthScreenState extends State<RomanticAuthScreen> {
  bool isLogin = true;
  bool isLoading = false;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      _showMsg('Please enter email & password 💌');
      return;
    }

    setState(() => isLoading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: pass,
        );
      } else {
        final name = _nameCtrl.text.trim();
        final rawUser = _usernameCtrl.text.trim().toLowerCase().replaceAll('@', '');
        if (name.isEmpty || rawUser.length < 3) {
          _showMsg('Name & 3+ char username required 🌸');
          setState(() => isLoading = false);
          return;
        }

        final existing = await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: rawUser)
            .get();
        if (existing.docs.isNotEmpty) {
          _showMsg('Username @$rawUser already taken 💔');
          setState(() => isLoading = false);
          return;
        }

        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: pass,
        );

        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'uid': cred.user!.uid,
          'name': name,
          'username': rawUser,
          'email': email,
          'bio': 'Hey there! Using chat uhh💖',
          'photoUrl': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseAuthException catch (e) {
      _showMsg(e.message ?? 'Authentication failed');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      _showMsg('Enter your email first to reset password 💌');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _showMsg('Password reset link sent to $email 💖');
    } catch (e) {
      _showMsg('Could not send reset email');
    }
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: RomanticColors.deepRose,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFDCE6), Color(0xFFFFF5F8), Color(0xFFFFE4EC)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: RomanticColors.deepRose.withOpacity(0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF7597), Color(0xFFE91E63)],
                        ),
                      ),
                      child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 42),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'chat uhh💖',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: RomanticColors.darkPlum,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isLogin ? 'Welcome back, sweetheart ✨' : 'Create your love space 💕',
                      style: const TextStyle(color: RomanticColors.mutedMauve, fontSize: 14),
                    ),
                    const SizedBox(height: 22),
                    if (!isLogin) ...[
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Your Cute Name',
                          prefixIcon: Icon(Icons.person_outline, color: RomanticColors.deepRose),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _usernameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Unique Username (e.g. kissu)',
                          prefixIcon: Icon(Icons.alternate_email, color: RomanticColors.deepRose),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Email Address',
                        prefixIcon: Icon(Icons.mail_outline_rounded, color: RomanticColors.deepRose),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Secret Password',
                        prefixIcon: Icon(Icons.lock_outline_rounded, color: RomanticColors.deepRose),
                      ),
                    ),
                    if (isLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _forgotPassword,
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(color: RomanticColors.deepRose, fontSize: 13),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: RomanticColors.rosePrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                isLogin ? 'Enter Love Space 💖' : 'Join chat uhh💖',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() => isLogin = !isLogin),
                      child: Text(
                        isLogin
                            ? "New here? Create an account 💕"
                            : "Already have an account? Login 💌",
                        style: const TextStyle(
                          color: RomanticColors.darkPlum,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      ChatsTab(onSwitchToSearch: () => setState(() => _selectedIndex = 1)),
      const SearchTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'chat uhh💖',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white),
        ),
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: RomanticColors.blushBg,
        indicatorColor: RomanticColors.softPink,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded, color: RomanticColors.darkPlum),
            selectedIcon: Icon(Icons.chat_bubble_rounded, color: RomanticColors.deepRose),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded, color: RomanticColors.darkPlum),
            selectedIcon: Icon(Icons.search_rounded, color: RomanticColors.deepRose),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, color: RomanticColors.darkPlum),
            selectedIcon: Icon(Icons.person_rounded, color: RomanticColors.deepRose),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class ChatsTab extends StatelessWidget {
  final VoidCallback onSwitchToSearch;
  const ChatsTab({super.key, required this.onSwitchToSearch});

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .where('participants', arrayContains: currentUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: RomanticColors.deepRose),
          );
        }

        final chats = snapshot.data!.docs;
        if (chats.isEmpty) {
          return Center(
            child: GestureDetector(
              onTap: onSwitchToSearch,
              child: const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Koi chat nahi hai abhi!\nSearch tab se dost dhoondhein 💖',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: RomanticColors.darkPlum,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chatData = chats[index].data() as Map<String, dynamic>;
            final participants = List<String>.from(chatData['participants'] ?? []);
            final peerUid = participants.firstWhere((id) => id != currentUid, orElse: () => currentUid);
            final lastMessage = (chatData['lastMessage'] ?? 'Tap to chat 💌').toString();

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(peerUid).get(),
              builder: (context, userSnap) {
                final userData = userSnap.data?.data() as Map<String, dynamic>? ?? {};
                final peerName = (userData['name'] ?? 'Sweetheart').toString();
                final peerUsername = (userData['username'] ?? 'user').toString();
                final photoUrl = (userData['photoUrl'] ?? '').toString();

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: RomanticColors.deepRose.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: RomanticColors.softPink,
                      backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                      child: photoUrl.isEmpty
                          ? Text(
                              peerName.isNotEmpty ? peerName[0].toUpperCase() : '💖',
                              style: const TextStyle(
                                color: RomanticColors.deepRose,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            )
                          : null,
                    ),
                    title: Text(
                      peerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: RomanticColors.darkPlum,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: RomanticColors.mutedMauve, fontSize: 13),
                    ),
                    trailing: const Icon(Icons.favorite_rounded, color: RomanticColors.roseGold, size: 20),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RomanticChatScreen(
                            chatId: chats[index].id,
                            peerUid: peerUid,
                            peerName: peerName,
                            peerUsername: peerUsername,
                            peerPhoto: photoUrl,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final currentUid = FirebaseAuth.instance.currentUser!.uid;
  String query = '';

  String _getChatId(String uid1, String uid2) {
    return uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: TextField(
            onChanged: (val) => setState(() => query = val.trim().toLowerCase().replaceAll('@', '')),
            decoration: const InputDecoration(
              hintText: 'Search by @username or name... 💕',
              prefixIcon: Icon(Icons.search_rounded, color: RomanticColors.deepRose),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: RomanticColors.deepRose),
                );
              }

              final users = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                if (data['uid'] == currentUid) return false;
                if (query.isEmpty) return true;
                final uname = (data['username'] ?? '').toString().toLowerCase();
                final name = (data['name'] ?? '').toString().toLowerCase();
                return uname.contains(query) || name.contains(query);
              }).toList();

              if (users.isEmpty) {
                return const Center(
                  child: Text(
                    'No friends found yet 🌸\nShare chat uhh💖 APK with your friends!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: RomanticColors.mutedMauve, fontSize: 15),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index].data() as Map<String, dynamic>;
                  final name = (user['name'] ?? 'Sweetheart').toString();
                  final username = (user['username'] ?? 'user').toString();
                  final bio = (user['bio'] ?? '').toString();
                  final photoUrl = (user['photoUrl'] ?? '').toString();
                  final peerUid = user['uid'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: RomanticColors.deepRose.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: RomanticColors.softPink,
                        backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                        child: photoUrl.isEmpty
                            ? Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '💖',
                                style: const TextStyle(
                                  color: RomanticColors.deepRose,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        '$name (@$username)',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: RomanticColors.darkPlum,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        bio.isNotEmpty ? bio : 'Tap to send love 💌',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: RomanticColors.mutedMauve, fontSize: 13),
                      ),
                      trailing: const Icon(Icons.favorite_rounded, color: RomanticColors.rosePrimary),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RomanticChatScreen(
                              chatId: _getChatId(currentUid, peerUid),
                              peerUid: peerUid,
                              peerName: name,
                              peerUsername: username,
                              peerPhoto: photoUrl,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final currentUser = FirebaseAuth.instance.currentUser!;
  final _usernameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String photoUrl = '';
  bool isLoaded = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
    final data = doc.data() ?? {};
    if (mounted) {
      setState(() {
        _usernameCtrl.text = (data['username'] ?? '').toString();
        _bioCtrl.text = (data['bio'] ?? 'Hey there! Using chat uhh💖').toString();
        photoUrl = (data['photoUrl'] ?? '').toString();
        isLoaded = true;
      });
    }
  }

  Future<void> _changePhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked == null) return;

    setState(() => isSaving = true);
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://catbox.moe/user/api.php'),
      );
      request.fields['reqtype'] = 'fileupload';
      request.files.add(await http.MultipartFile.fromPath('fileToUpload', File(picked.path).path));

      final response = await request.send();
      final url = await response.stream.bytesToString();

      if (url.startsWith('http')) {
        await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).update({
          'photoUrl': url.trim(),
        });
        if (mounted) {
          setState(() => photoUrl = url.trim());
          _showSnack('Profile photo updated 💖');
        }
      }
    } catch (e) {
      _showSnack('Photo upload failed 💔');
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  Future<void> _saveProfile() async {
    final newUsername = _usernameCtrl.text.trim().toLowerCase().replaceAll('@', '');
    final newBio = _bioCtrl.text.trim();
    if (newUsername.length < 3) {
      _showSnack('Username kam se kam 3 letters ka rakhein 🌸');
      return;
    }

    setState(() => isSaving = true);
    try {
      final check = await FirebaseFirestore.instance
          .collection('users')
          .where('username', isEqualTo: newUsername)
          .get();
      final takenByOther = check.docs.any((d) => d.id != currentUser.uid);
      if (takenByOther) {
        _showSnack('Username @$newUsername already taken 💔');
        setState(() => isSaving = false);
        return;
      }

      await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).set({
        'username': newUsername,
        'bio': newBio,
      }, SetOptions(merge: true));

      _showSnack('Profile saved! 💖');
    } catch (e) {
      _showSnack('Save failed, try again');
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: RomanticColors.deepRose,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoaded) {
      return const Center(
        child: CircularProgressIndicator(color: RomanticColors.deepRose),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        children: [
          GestureDetector(
            onTap: isSaving ? null : _changePhoto,
            child: CircleAvatar(
              radius: 54,
              backgroundColor: RomanticColors.softPink,
              backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child: photoUrl.isEmpty
                  ? const Icon(Icons.person_rounded, size: 52, color: RomanticColors.deepRose)
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: isSaving ? null : _changePhoto,
            child: const Text(
              'Photo badalne ke liye tap karein',
              style: TextStyle(color: RomanticColors.mutedMauve, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _usernameCtrl,
            decoration: const InputDecoration(
              labelText: 'Username',
              labelStyle: TextStyle(color: RomanticColors.darkPlum),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bioCtrl,
            decoration: const InputDecoration(
              labelText: 'Bio',
              labelStyle: TextStyle(color: RomanticColors.darkPlum),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: isSaving ? null : _saveProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: RomanticColors.rosePrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              elevation: 3,
            ),
            child: isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text(
                    'Save Profile 💖',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout_rounded, color: RomanticColors.rosePrimary, size: 20),
            label: const Text(
              'Logout',
              style: TextStyle(color: RomanticColors.rosePrimary, fontSize: 15),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: RomanticColors.rosePrimary.withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
          ),
        ],
      ),
    );
  }
}

class RomanticChatScreen extends StatefulWidget {
  final String chatId;
  final String peerUid;
  final String peerName;
  final String peerUsername;
  final String peerPhoto;

  const RomanticChatScreen({
    super.key,
    required this.chatId,
    required this.peerUid,
    required this.peerName,
    required this.peerUsername,
    required this.peerPhoto,
  });

  @override
  State<RomanticChatScreen> createState() => _RomanticChatScreenState();
}

class _RomanticChatScreenState extends State<RomanticChatScreen> {
  final _msgCtrl = TextEditingController();
  final currentUid = FirebaseAuth.instance.currentUser!.uid;
  bool isUploading = false;

  Future<void> _sendMessage({String? text, String? mediaUrl, String mediaType = 'text'}) async {
    if ((text == null || text.trim().isEmpty) && mediaUrl == null) return;
    final cleanText = text?.trim() ?? '';
    _msgCtrl.clear();

    final chatRef = FirebaseFirestore.instance.collection('chats').doc(widget.chatId);
    await chatRef.set({
      'participants': [currentUid, widget.peerUid],
      'lastMessage': cleanText.isNotEmpty ? cleanText : (mediaType == 'video' ? '🎥 Video' : '📷 Photo'),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await chatRef.collection('messages').add({
      'senderId': currentUid,
      'text': cleanText,
      'mediaUrl': mediaUrl ?? '',
      'mediaType': mediaType,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _pickAndUploadMedia(bool isVideo) async {
    final picker = ImagePicker();
    final picked = isVideo
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);

    if (picked == null) return;
    setState(() => isUploading = true);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://catbox.moe/user/api.php'),
      );
      request.fields['reqtype'] = 'fileupload';
      request.files.add(await http.MultipartFile.fromPath('fileToUpload', File(picked.path).path));

      final response = await request.send();
      final url = await response.stream.bytesToString();

      if (url.startsWith('http')) {
        await _sendMessage(
          text: isVideo ? '🎥 Sent a sweet video' : '',
          mediaUrl: url.trim(),
          mediaType: isVideo ? 'video' : 'image',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Media upload failed, try again 💔')),
        );
      }
    } finally {
      if (mounted) setState(() => isUploading = false);
    }
  }

  Future<void> _unsendMessage(String docId) async {
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .collection('messages')
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: RomanticColors.rosePrimary,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: RomanticColors.softPink,
              backgroundImage: widget.peerPhoto.isNotEmpty ? NetworkImage(widget.peerPhoto) : null,
              child: widget.peerPhoto.isEmpty
                  ? Text(
                      widget.peerName.isNotEmpty ? widget.peerName[0].toUpperCase() : '💖',
                      style: const TextStyle(color: RomanticColors.deepRose, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.peerName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  '@${widget.peerUsername} • online 💖',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF5F8), Color(0xFFFFEBF1)],
          ),
        ),
        child: Column(
          children: [
            if (isUploading)
              const LinearProgressIndicator(
                color: RomanticColors.deepRose,
                backgroundColor: RomanticColors.softPink,
              ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('chats')
                    .doc(widget.chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: RomanticColors.deepRose),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'Say hi with love 💖\nLong-press your message anytime to unsend',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: RomanticColors.mutedMauve, fontSize: 14),
                      ),
                    );
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final isMe = data['senderId'] == currentUid;
                      final text = (data['text'] ?? '').toString();
                      final mediaUrl = (data['mediaUrl'] ?? '').toString();
                      final mediaType = (data['mediaType'] ?? 'text').toString();

                      return GestureDetector(
                        onLongPress: isMe
                            ? () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: RomanticColors.blushBg,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                    title: const Text('Unsend Message? 💔',
                                        style: TextStyle(color: RomanticColors.darkPlum)),
                                    content: const Text('This will remove the message for both of you.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Cancel', style: TextStyle(color: RomanticColors.mutedMauve)),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: RomanticColors.deepRose,
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          _unsendMessage(doc.id);
                                        },
                                        child: const Text('Unsend'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            : null,
                        child: Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.74,
                            ),
                            decoration: BoxDecoration(
                              gradient: isMe
                                  ? const LinearGradient(
                                      colors: [Color(0xFFFF6B9D), Color(0xFFE91E63)],
                                    )
                                  : null,
                              color: isMe ? null : Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(20),
                                topRight: const Radius.circular(20),
                                bottomLeft: Radius.circular(isMe ? 20 : 4),
                                bottomRight: Radius.circular(isMe ? 4 : 20),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: RomanticColors.deepRose.withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (mediaType == 'image' && mediaUrl.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.network(mediaUrl, fit: BoxFit.cover),
                                  ),
                                if (mediaType == 'video' && mediaUrl.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.black12,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.play_circle_fill_rounded,
                                            color: isMe ? Colors.white : RomanticColors.deepRose),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            mediaUrl,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isMe ? Colors.white : RomanticColors.darkPlum,
                                              fontSize: 12,
                                              decoration: TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (text.isNotEmpty) ...[
                                  if (mediaUrl.isNotEmpty) const SizedBox(height: 6),
                                  Text(
                                    text,
                                    style: TextStyle(
                                      color: isMe ? Colors.white : RomanticColors.darkPlum,
                                      fontSize: 15,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: RomanticColors.deepRose.withOpacity(0.07),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.photo_rounded, color: RomanticColors.rosePrimary),
                      onPressed: () => _pickAndUploadMedia(false),
                    ),
                    IconButton(
                      icon: const Icon(Icons.videocam_rounded, color: RomanticColors.roseGold),
                      onPressed: () => _pickAndUploadMedia(true),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (val) => _sendMessage(text: val),
                        decoration: InputDecoration(
                          hintText: 'Write something sweet... 💖',
                          fillColor: RomanticColors.blushBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _sendMessage(text: _msgCtrl.text),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFFF6B9D), Color(0xFFE91E63)],
                          ),
                        ),
                        child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
