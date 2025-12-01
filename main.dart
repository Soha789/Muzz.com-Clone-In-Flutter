import 'package:flutter/material.dart';

void main() {
  runApp(const MuslimMatchApp());
}

class MuslimMatchApp extends StatelessWidget {
  const MuslimMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Muslim Match',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class UserProfile {
  final String id;
  final String name;
  final int age;
  final String location;
  final String sect;
  final List<String> interests;
  final String bio;
  final String imageUrl;

  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.location,
    required this.sect,
    required this.interests,
    required this.bio,
    required this.imageUrl,
  });
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String _sect = 'Sunni';

  void _continue() {
    final name = _nameController.text.trim();
    final location = _locationController.text.trim().isEmpty
        ? 'Unknown'
        : _locationController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    final currentUser = UserProfile(
      id: 'me',
      name: name,
      age: 25,
      location: location,
      sect: _sect,
      interests: const ['Quran', 'Books', 'Travel'],
      bio: 'Looking for a compatible partner.',
      imageUrl: '',
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(currentUser: currentUser),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Muslim Match',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Find compatible Muslim partners\nin a halal, private space.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Your Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location (City / Country)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _sect,
                    decoration: const InputDecoration(
                      labelText: 'Sect',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Sunni', child: Text('Sunni')),
                      DropdownMenuItem(value: 'Shia', child: Text('Shia')),
                      DropdownMenuItem(
                          value: 'Other / Just Muslim',
                          child: Text('Other / Just Muslim')),
                    ],
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => _sect = val);
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _continue,
                      child: const Text('Continue'),
                    ),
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

class HomeScreen extends StatefulWidget {
  final UserProfile currentUser;

  const HomeScreen({super.key, required this.currentUser});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late List<UserProfile> _allProfiles;
  final Set<String> _likedIds = {};
  final Map<String, List<Message>> _chats = {};

  // Filters
  String _filterSect = 'Any';
  String _filterLocation = '';
  String _filterInterest = '';

  @override
  void initState() {
    super.initState();
    _allProfiles = _generateDummyProfiles();
  }

  List<UserProfile> _generateDummyProfiles() {
    return [
      UserProfile(
        id: '1',
        name: 'Aisha',
        age: 24,
        location: 'Jeddah',
        sect: 'Sunni',
        interests: ['Quran', 'Family', 'Cooking'],
        bio: 'Practicing Muslimah who loves family time and learning.',
        imageUrl: '',
      ),
      UserProfile(
        id: '2',
        name: 'Fatima',
        age: 26,
        location: 'Riyadh',
        sect: 'Sunni',
        interests: ['Teaching', 'Books', 'Calligraphy'],
        bio: 'Teacher who loves books and quiet evenings.',
        imageUrl: '',
      ),
      UserProfile(
        id: '3',
        name: 'Ali',
        age: 28,
        location: 'Dubai',
        sect: 'Shia',
        interests: ['Business', 'Travel', 'Fitness'],
        bio: 'Entrepreneur looking for a pious, kind partner.',
        imageUrl: '',
      ),
      UserProfile(
        id: '4',
        name: 'Omar',
        age: 29,
        location: 'Doha',
        sect: 'Sunni',
        interests: ['Islamic studies', 'Volunteering', 'Sports'],
        bio: 'Active in community work, focused on deen and character.',
        imageUrl: '',
      ),
      UserProfile(
        id: '5',
        name: 'Maryam',
        age: 23,
        location: 'Karachi',
        sect: 'Other / Just Muslim',
        interests: ['Art', 'Quran', 'Nature'],
        bio: 'Loves creativity, nature walks, and Quran recitation.',
        imageUrl: '',
      ),
    ];
  }

  List<UserProfile> get _filteredProfiles {
    return _allProfiles.where((p) {
      if (p.id == widget.currentUser.id) return false;

      if (_filterSect != 'Any' && p.sect != _filterSect) {
        return false;
      }

      if (_filterLocation.trim().isNotEmpty &&
          !p.location
              .toLowerCase()
              .contains(_filterLocation.trim().toLowerCase())) {
        return false;
      }

      if (_filterInterest.trim().isNotEmpty) {
        final keyword = _filterInterest.trim().toLowerCase();
        final inInterests =
            p.interests.any((i) => i.toLowerCase().contains(keyword));
        final inBio = p.bio.toLowerCase().contains(keyword);
        if (!inInterests && !inBio) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void _onLike(UserProfile profile) {
    setState(() {
      if (_likedIds.contains(profile.id)) {
        _likedIds.remove(profile.id);
      } else {
        _likedIds.add(profile.id);
        _chats.putIfAbsent(profile.id, () => []);
      }
    });
  }

  void _openChat(UserProfile profile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          currentUser: widget.currentUser,
          otherUser: profile,
          messages: _chats[profile.id] ?? [],
          onMessagesUpdated: (newMessages) {
            setState(() {
              _chats[profile.id] = newMessages;
            });
          },
        ),
      ),
    );
  }

  void _onNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildDiscoverTab() {
    final theme = Theme.of(context);
    final profiles = _filteredProfiles;

    return Column(
      children: [
        // Filters
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Card(
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.tune,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Filters & Search',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _filterSect,
                          decoration: const InputDecoration(
                            labelText: 'Sect',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Any', child: Text('Any')),
                            DropdownMenuItem(
                                value: 'Sunni', child: Text('Sunni')),
                            DropdownMenuItem(
                                value: 'Shia', child: Text('Shia')),
                            DropdownMenuItem(
                              value: 'Other / Just Muslim',
                              child: Text('Other / Just Muslim'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() => _filterSect = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Location',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (val) {
                            setState(() => _filterLocation = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search by interest / bio',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) {
                      setState(() => _filterInterest = val);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: profiles.isEmpty
              ? const Center(
                  child: Text('No profiles match your filters yet.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: profiles.length,
                  itemBuilder: (context, index) {
                    final p = profiles[index];
                    final isLiked = _likedIds.contains(p.id);

                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  child: Text(
                                    p.name[0],
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${p.name}, ${p.age}',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${p.location} • ${p.sect}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    isLiked
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: isLiked
                                        ? theme.colorScheme.error
                                        : theme.colorScheme.primary,
                                  ),
                                  onPressed: () => _onLike(p),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.bio,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: p.interests
                                  .map(
                                    (i) => Chip(
                                      label: Text(i),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  )
                                  .toList(),
                            ),
                            if (isLiked) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => _openChat(p),
                                  icon: const Icon(Icons.chat_bubble_outline),
                                  label: const Text('Open chat'),
                                ),
                              )
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMatchesTab() {
    final likedProfiles =
        _allProfiles.where((p) => _likedIds.contains(p.id)).toList();

    if (likedProfiles.isEmpty) {
      return const Center(
        child: Text('You have no matches yet. Like some profiles to start.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: likedProfiles.length,
      itemBuilder: (context, index) {
        final p = likedProfiles[index];
        final messages = _chats[p.id] ?? [];
        final lastMessage =
            messages.isNotEmpty ? messages.last.content : 'Say Salam!';

        return ListTile(
          leading: CircleAvatar(
            child: Text(p.name[0]),
          ),
          title: Text(p.name),
          subtitle: Text(
            lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openChat(p),
        );
      },
    );
  }

  Widget _buildProfileTab() {
    final theme = Theme.of(context);
    final user = widget.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(
              user.name[0],
              style: const TextStyle(fontSize: 32),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.name,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${user.location} • ${user.sect}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bio',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.bio,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Interests',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: user.interests
                        .map(
                          (i) => Chip(
                            label: Text(i),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Push notifications are simulated in this demo.\n'
                      'In a real app you would set up FCM or another service.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ListTile(
          leading: Icon(Icons.lock_outline, color: theme.colorScheme.primary),
          title: const Text('Privacy & Security'),
          subtitle: const Text(
              'Your data stays on device in this demo. No real backend connected.'),
        ),
        const Divider(),
        ListTile(
          leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
          title: const Text('About Muslim Match'),
          subtitle: const Text(
              'Demo app showcasing Muslim matchmaking features in Flutter.'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildDiscoverTab(),
      _buildMatchesTab(),
      _buildProfileTab(),
      _buildSettingsTab(),
    ];

    final titles = [
      'Discover',
      'Matches',
      'Profile',
      'Settings',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
      ),
      body: SafeArea(
        child: tabs[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onNavTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite),
            label: 'Matches',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class Message {
  final String id;
  final String senderId;
  final String content;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
  });
}

class ChatScreen extends StatefulWidget {
  final UserProfile currentUser;
  final UserProfile otherUser;
  final List<Message> messages;
  final ValueChanged<List<Message>> onMessagesUpdated;

  const ChatScreen({
    super.key,
    required this.currentUser,
    required this.otherUser,
    required this.messages,
    required this.onMessagesUpdated,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late List<Message> _messages;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _messages = List<Message>.from(widget.messages);
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final msg = Message(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      senderId: widget.currentUser.id,
      content: text,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(msg);
      _controller.clear();
    });

    widget.onMessagesUpdated(_messages);

    // Simple auto-reply demo
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final reply = Message(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        senderId: widget.otherUser.id,
        content: 'JazakAllahu khair for your message!',
        timestamp: DateTime.now(),
      );
      setState(() {
        _messages.add(reply);
      });
      widget.onMessagesUpdated(_messages);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentId = widget.currentUser.id;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              child: Text(widget.otherUser.name[0]),
            ),
            const SizedBox(width: 8),
            Text(widget.otherUser.name),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              reverse: false,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg.senderId == currentId;
                final align =
                    isMe ? Alignment.centerRight : Alignment.centerLeft;
                final bgColor = isMe
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceVariant;
                final textColor = isMe
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant;

                return Align(
                  alignment: align,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg.content,
                      style: TextStyle(color: textColor),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Type a message…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _sendMessage,
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
