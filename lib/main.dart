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
  static const Color rosePrimary = Color(0xFFE91E63);
  static const Color deepRose = Color(0xFFC2185B);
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
          backgroundColor: RomanticColors.blushBg,
          foregroundColor: RomanticColors.darkPlum,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: RomanticColors.mutedMauve, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(color: RomanticColors.roseGold.withOpacity(0.4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(color: RomanticColors.roseGold.withOpacity(0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: RomanticColors.rosePrimary, width: 1.6),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: RomanticColors.rosePrimary),
              ),
            );
          }
          if (snapshot.hasData) {
            return const HomeChatsScreen();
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
          'bio': 'Living in a romantic fairytale 💖',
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
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: RomanticColors.rosePrimary.withOpacity(0.12),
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
                        letterSpacing: 0.5,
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
                          prefixIcon: Icon(Icons.person_outline, color: RomanticColors.rosePrimary),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _usernameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Unique Username (e.g. angel_01)',
                          prefixIcon: Icon(Icons.alternate_email, color: RomanticColors.rosePrimary),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Email Address',
                        prefixIcon: Icon(Icons.mail_outline_rounded, color: RomanticColors.rosePrimary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Secret Password',
                        prefixIcon: Icon(Icons.lock_outline_rounded, color: RomanticColors.rosePrimary),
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
                          elevation: 4,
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

class HomeChatsScreen extends StatefulWidget {
  const HomeChatsScreen({super.key});

  @override
  State<HomeChatsScreen> createState() => _HomeChatsScreenState();
}

class _HomeChatsScreenState extends State<HomeChatsScreen> {
  final currentUser = FirebaseAuth.instance.currentUser!;
  String searchQuery = '';

  String _getChatId(String uid1, String uid2) {
    return uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text(
              'chat uhh💖',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: RomanticColors.darkPlum,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: RomanticColors.deepRose),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              onChanged: (val) => setState(() => searchQuery = val.trim().toLowerCase().replaceAll('@', '')),
              decoration: InputDecoration(
                hintText: 'Search by @username or name... 💕',
                prefixIcon: const Icon(Icons.search_rounded, color: RomanticColors.rosePrimary),
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: RomanticColors.rosePrimary),
                  );
                }

                final users = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data['uid'] == currentUser.uid) return false;
                  if (searchQuery.isEmpty) return true;
                  final uname = (data['username'] ?? '').toString().toLowerCase();
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  return uname.contains(searchQuery) || name.contains(searchQuery);
                }).toList();

                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_border_rounded,
                            size: 56, color: RomanticColors.roseGold.withOpacity(0.7)),
                        const SizedBox(height: 10),
                        const Text(
                          'No cuties found yet 🌸\nInvite your friends to chat uhh💖',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: RomanticColors.mutedMauve, fontSize: 15),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index].data() as Map<String, dynamic>;
                    final name = user['name'] ?? 'Sweetheart';
                    final username = user['username'] ?? 'user';
                    final peerUid = user['uid'];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: RomanticColors.rosePrimary.withOpacity(0.06),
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
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '💖',
                            style: const TextStyle(
                              color: RomanticColors.deepRose,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: RomanticColors.darkPlum,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          '@$username • Tap to send love 💌',
                          style: const TextStyle(color: RomanticColors.mutedMauve, fontSize: 13),
                        ),
                        trailing: const Icon(Icons.favorite_rounded, color: RomanticColors.roseGold, size: 22),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RomanticChatScreen(
                                chatId: _getChatId(currentUser.uid, peerUid),
                                peerName: name,
                                peerUsername: username,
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
      ),
    );
  }
}

class RomanticChatScreen extends StatefulWidget {
  final String chatId;
  final String peerName;
  final String peerUsername;

  const RomanticChatScreen({
    super.key,
    required this.chatId,
    required this.peerName,
    required this.peerUsername,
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
    _msgCtrl.clear();

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .collection('messages')
        .add({
      'senderId': currentUid,
      'text': text?.trim() ?? '',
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
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: RomanticColors.roseGold.withOpacity(0.2),
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: RomanticColors.softPink,
              child: Text(
                widget.peerName.isNotEmpty ? widget.peerName[0].toUpperCase() : '💖',
                style: const TextStyle(color: RomanticColors.deepRose, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.peerName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: RomanticColors.darkPlum),
                ),
                Text(
                  '@${widget.peerUsername} • online 💖',
                  style: const TextStyle(fontSize: 12, color: RomanticColors.rosePrimary),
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
                color: RomanticColors.rosePrimary,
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
                      child: CircularProgressIndicator(color: RomanticColors.rosePrimary),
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
                                          backgroundColor: RomanticColors.rosePrimary,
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
                                      colors: [Color(0xFFFF6090), Color(0xFFE91E63)],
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
                                  color: RomanticColors.rosePrimary.withOpacity(0.08),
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
                                            color: isMe ? Colors.white : RomanticColors.rosePrimary),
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
                    color: RomanticColors.rosePrimary.withOpacity(0.07),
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
                            colors: [Color(0xFFFF6090), Color(0xFFE91E63)],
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
