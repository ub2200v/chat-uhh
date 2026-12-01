import 'dart:convert';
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
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  runApp(const ChatUhhApp());
}

class ChatUhhApp extends StatelessWidget {
  const ChatUhhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'chat uhh💖',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFFF85A2),
        scaffoldBackgroundColor: const Color(0xFFFFF0F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF85A2),
          primary: const Color(0xFFFF6B95),
          secondary: const Color(0xFFB388EB),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFF85A2),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}

// --- AUTH SCREEN (LOGIN / SIGNUP / FORGOT PASSWORD) ---
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool loading = false;
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();

  Future<void> submit() async {
    setState(() => loading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
      } else {
        final uname = usernameCtrl.text.trim().toLowerCase();
        if (uname.isEmpty) throw 'Username daalna zaroori hai!';
        final check = await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: uname)
            .get();
        if (check.docs.isNotEmpty) throw 'Yeh username pehle se liya ja chuka hai!';

        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'uid': cred.user!.uid,
          'email': emailCtrl.text.trim(),
          'username': uname,
          'bio': 'Hey there! Using chat uhh💖',
          'pic': '',
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> forgotPassword() async {
    if (emailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle apna email upar box mein likhein!')),
      );
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailCtrl.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset link aapke email par bhej diya gaya hai!')),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('chat uhh💖', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFFFF6B95))),
                  const SizedBox(height: 20),
                  if (!isLogin)
                    TextField(
                      controller: usernameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Unique Username',
                        prefixIcon: const Icon(Icons.alternate_email),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  if (!isLogin) const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    decoration: InputDecoration(
                      labelText: 'Email ID',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  if (isLogin)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(onPressed: forgotPassword, child: const Text('Forgot Password?')),
                    ),
                  const SizedBox(height: 16),
                  loading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF6B95),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: submit,
                          child: Text(isLogin ? 'Login 💖' : 'Create Account ✨'),
                        ),
                  TextButton(
                    onPressed: () => setState(() => isLogin = !isLogin),
                    child: Text(isLogin ? 'Naya account banayein? Sign Up' : 'Pehle se account hai? Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- HOME SCREEN (CHATS + SEARCH + PROFILE) ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int idx = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [const ChatsTab(), const SearchTab(), const ProfileTab()];
    return Scaffold(
      appBar: AppBar(title: const Text('chat uhh💖', style: TextStyle(fontWeight: FontWeight.bold))),
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_rounded), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .where('users', arrayContains: myUid)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('Koi chat nahi hai abhi!\nSearch tab se dost dhoondhein 💖', textAlign: TextAlign.center));
        }
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final users = List<String>.from(data['users']);
            final otherUid = users.firstWhere((u) => u != myUid, orElse: () => myUid);
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(otherUid).get(),
              builder: (context, uSnap) {
                if (!uSnap.hasData) return const SizedBox();
                final uData = uSnap.data!.data() as Map<String, dynamic>? ?? {};
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFFFD1DC),
                    backgroundImage: (uData['pic'] ?? '').isNotEmpty ? NetworkImage(uData['pic']) : null,
                    child: (uData['pic'] ?? '').isEmpty ? const Icon(Icons.favorite, color: Colors.white) : null,
                  ),
                  title: Text('@${uData['username'] ?? 'user'}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(data['lastMsg'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ChatRoomScreen(otherUser: uData)),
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
  String query = '';
  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Username search karein...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final filtered = snap.data!.docs.where((d) {
                final data = d.data() as Map<String, dynamic>;
                return data['uid'] != myUid && (data['username'] ?? '').toString().contains(query);
              }).toList();
              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final u = filtered[i].data() as Map<String, dynamic>;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE6E6FA),
                      backgroundImage: (u['pic'] ?? '').isNotEmpty ? NetworkImage(u['pic']) : null,
                      child: (u['pic'] ?? '').isEmpty ? const Icon(Icons.person) : null,
                    ),
                    title: Text('@${u['username']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(u['bio'] ?? ''),
                    trailing: const Icon(Icons.send_rounded, color: Color(0xFFFF6B95)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ChatRoomScreen(otherUser: u)),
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
  final bioCtrl = TextEditingController();
  final unameCtrl = TextEditingController();
  bool saving = false;

  Future<void> updateProfile(String uid) async {
    setState(() => saving = true);
    try {
      final newUname = unameCtrl.text.trim().toLowerCase();
      if (newUname.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'username': newUname,
          'bio': bioCtrl.text.trim(),
        });
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated 💖')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    if (mounted) setState(() => saving = false);
  }

  Future<void> pickPic(String uid) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (picked == null) return;
    final bytes = await File(picked.path).readAsBytes();
    final base64Img = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    await FirebaseFirestore.instance.collection('users').doc(uid).update({'pic': base64Img});
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final data = snap.data!.data() as Map<String, dynamic>? ?? {};
        if (unameCtrl.text.isEmpty) unameCtrl.text = data['username'] ?? '';
        if (bioCtrl.text.isEmpty) bioCtrl.text = data['bio'] ?? '';
        final pic = data['pic'] ?? '';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => pickPic(uid),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFFFFD1DC),
                  backgroundImage: pic.startsWith('data:image')
                      ? MemoryImage(base64Decode(pic.split(',').last))
                      : (pic.isNotEmpty ? NetworkImage(pic) as ImageProvider : null),
                  child: pic.isEmpty ? const Icon(Icons.camera_alt, size: 32, color: Colors.white) : null,
                ),
              ),
              const SizedBox(height: 8),
              const Text('Photo badalne ke liye tap karein', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 20),
              TextField(
                controller: unameCtrl,
                decoration: InputDecoration(labelText: 'Username', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioCtrl,
                decoration: InputDecoration(labelText: 'Bio', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B95), foregroundColor: Colors.white),
                onPressed: saving ? null : () => updateProfile(uid),
                child: const Text('Save Profile 💖'),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => FirebaseAuth.instance.signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              )
            ],
          ),
        );
      },
    );
  }
}

// --- CHAT ROOM SCREEN (REAL-TIME + PHOTO SHARE + UNSEND) ---
class ChatRoomScreen extends StatefulWidget {
  final Map<String, dynamic> otherUser;
  const ChatRoomScreen({super.key, required this.otherUser});
  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final msgCtrl = TextEditingController();
  late String roomId;
  final myUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    final ids = [myUid, widget.otherUser['uid'].toString()]..sort();
    roomId = ids.join('_');
  }

  Future<void> sendMessage({String? text, String? imageBase64}) async {
    if ((text == null || text.trim().isEmpty) && imageBase64 == null) return;
    msgCtrl.clear();
    final msgData = {
      'sender': myUid,
      'text': text?.trim() ?? '',
      'image': imageBase64 ?? '',
      'time': FieldValue.serverTimestamp(),
    };
    await FirebaseFirestore.instance.collection('chats').doc(roomId).set({
      'users': [myUid, widget.otherUser['uid']],
      'lastMsg': imageBase64 != null ? '📷 Photo' : text!.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await FirebaseFirestore.instance.collection('chats').doc(roomId).collection('messages').add(msgData);
  }

  Future<void> sendPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 45);
    if (picked == null) return;
    final bytes = await File(picked.path).readAsBytes();
    final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    await sendMessage(imageBase64: b64);
  }

  Future<void> unsendMessage(String msgId) async {
    await FirebaseFirestore.instance.collection('chats').doc(roomId).collection('messages').doc(msgId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('@${widget.otherUser['username']}')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(roomId)
                  .collection('messages')
                  .orderBy('time', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final msgs = snap.data!.docs;
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: msgs.length,
                  itemBuilder: (context, i) {
                    final m = msgs[i].data() as Map<String, dynamic>;
                    final isMe = m['sender'] == myUid;
                    final img = m['image'] ?? '';
                    return GestureDetector(
                      onLongPress: isMe
                          ? () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Unsend Message?'),
                                  content: const Text('Yeh message dono taraf se delete ho jayega.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                    TextButton(
                                      onPressed: () {
                                        unsendMessage(msgs[i].id);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Unsend', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            }
                          : null,
                      child: Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isMe ? const Color(0xFFFF85A2) : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: img.isNotEmpty
                              ? Image.memory(base64Decode(img.split(',').last), width: 180)
                              : Text(
                                  m['text'] ?? '',
                                  style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15),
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.photo, color: Color(0xFFFF6B95)), onPressed: sendPhoto),
                Expanded(
                  child: TextField(
                    controller: msgCtrl,
                    decoration: const InputDecoration(hintText: 'Message likhein...', border: InputBorder.none),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: Color(0xFFFF6B95)),
                  onPressed: () => sendMessage(text: msgCtrl.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
