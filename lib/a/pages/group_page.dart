import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as aw;
import 'package:provider/provider.dart';
import '../appwrite/client.dart';
import '../models/auth_state.dart';
import '../models/local_community_store.dart';

/* ─── Appwrite handles ────────────────────────────────────────────── */
final _db   = Databases(appwriteClient);
final _sto  = Storage(appwriteClient);
final _pick = ImagePicker();

class GroupPage extends StatefulWidget {
  final aw.Document? group;
  final LocalGroup? localGroup;
  const GroupPage({super.key, this.group, this.localGroup})
      : assert(group != null || localGroup != null);

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  List<aw.Document> _messages = [];
  List<LocalMessage> _localMessages = [];
  final Set<String> _msgIds   = {};             // quick de-dup
  bool _loading = true;
  final _msgCtl = TextEditingController();
  Timer? _poll;                       // 3-second poller

  bool get _isDemo => widget.localGroup != null;
  String get _groupId => widget.localGroup?.id ?? widget.group!.$id;
  String get _groupName =>
      widget.localGroup?.name ?? (widget.group!.data['name'] as String? ?? 'Group');

  @override
  void initState() {
    super.initState();
    _fetchInitial();
    if (!_isDemo) {
      _poll = Timer.periodic(const Duration(seconds: 3), (_) => _fetchNew());
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _msgCtl.dispose();
    super.dispose();
  }

  /* ─── Initial load (last 50 messages) ───────────────────────────── */
  Future<void> _fetchInitial() async {
    if (_isDemo) {
      final msgs = await LocalCommunityStore.instance.getMessages(_groupId);
      if (mounted) {
        setState(() {
          _localMessages = msgs;
          _loading = false;
        });
      }
      return;
    }

    final res = await _db.listDocuments(
        databaseId: databaseId,
        collectionId: msgsColId,
        queries: [
          Query.equal('groupId', [_groupId]),
          Query.orderDesc('createdAt'),
          Query.limit(50),
        ]);
    if (mounted) {
      setState(() {
        _messages = res.documents;
        _msgIds.addAll(res.documents.map((d) => d.$id));
        _loading = false;
      });
    }
  }

  /* ─── Poll: only fetch messages newer than the newest we have ───── */
  Future<void> _fetchNew() async {
    if (_isDemo || _messages.isEmpty) return;
    final latestIso = _messages.first.data['createdAt'] as String;

    final res = await _db.listDocuments(
        databaseId: databaseId,
        collectionId: msgsColId,
        queries: [
          Query.equal('groupId', [_groupId]),
          Query.greaterThan('createdAt', latestIso),
          Query.orderDesc('createdAt'),
        ]);

    if (res.documents.isNotEmpty && mounted) {
      setState(() {
        for (final d in res.documents) {
          if (_msgIds.add(d.$id)) _messages.insert(0, d);
        }
      });
    }
  }

  /* ─── Send text or image (local insert + server save) ───────────── */
  Future<void> _send({String? text, XFile? img}) async {
    final auth = context.read<AuthState>();

    if (_isDemo) {
      String? dataUri;
      if (img != null) {
        final bytes = await img.readAsBytes();
        final ext = img.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
        dataUri = 'data:image/$ext;base64,${base64Encode(bytes)}';
      }
      final msg = await LocalCommunityStore.instance.addMessage(
        groupId: _groupId,
        authorId: auth.userId,
        authorName: auth.displayName,
        text: text,
        imageDataUri: dataUri,
      );
      if (mounted) {
        setState(() {
          _localMessages.insert(0, msg);
        });
      }
      return;
    }

    try {
      String? fileId;
      if (img != null) {
        final bytes = await img.readAsBytes();
        final up = await _sto.createFile(
            bucketId: bucketId,
            fileId: ID.unique(),
            file: InputFile.fromBytes(filename: img.name, bytes: bytes));
        fileId = up.$id;
      }

      final user = auth.user!;
      final doc = await _db.createDocument(
          databaseId: databaseId,
          collectionId: msgsColId,
          documentId: ID.unique(),
          data: {
            'groupId'   : _groupId,
            'authorId'  : user.$id,
            'authorName': user.name,
            'text'      : text ?? '',
            'imageId'   : fileId,
            'createdAt' : DateTime.now().toUtc().toIso8601String(),
          });

      // instant local display
      if (mounted) {
        setState(() {
          _msgIds.add(doc.$id);
          _messages.insert(0, doc);
        });
      }
    } on AppwriteException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${e.code}: ${e.message}')));
      }
    }
  }

  /* ─── Helpers ───────────────────────────────────────────────────── */
  String _imgUrl(String fid) =>
      '${appwriteClient.endPoint}/storage/buckets/$bucketId/files/$fid/view?project=$projectId';

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')} '
          '${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';

  Widget _buildDataUriImage(String dataUri) {
    final idx = dataUri.indexOf(',');
    if (idx == -1) return const SizedBox.shrink();
    try {
      return Image.memory(
        base64Decode(dataUri.substring(idx + 1)),
        height: 150,
        fit: BoxFit.cover,
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }

  /* ─── UI ─────────────────────────────────────────────────────────── */
  @override
  Widget build(BuildContext ctx) {
    final itemCount = _isDemo ? _localMessages.length : _messages.length;

    return Scaffold(
      appBar: AppBar(title: Text(_groupName)),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                reverse: true,
                itemCount: itemCount,
                itemBuilder: (_, i) {
                  if (_isDemo) {
                    final m = _localMessages[i];
                    final dt = DateTime.parse(m.createdAt).toLocal();
                    return ListTile(
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (m.text.isNotEmpty) Text(m.text),
                          if (m.imageDataUri != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: _buildDataUriImage(m.imageDataUri!),
                            ),
                        ],
                      ),
                      subtitle: Text('${m.authorName} • ${_fmt(dt)}'),
                    );
                  }

                  final m  = _messages[i];
                  final dt = DateTime.parse(m.data['createdAt']).toLocal();
                  return ListTile(
                    title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (m.data['text']?.isNotEmpty == true)
                            Text(m.data['text']),
                          if (m.data['imageId'] != null)
                            Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Image.network(
                                    _imgUrl(m.data['imageId']),
                                    height: 150,
                                    fit: BoxFit.cover)),
                        ]),
                    subtitle: Text(
                        '${m.data['authorName']} • ${_fmt(dt)}'),
                  );
                }),
          ),
          Row(
            children: [
              IconButton(
                  icon: const Icon(Icons.photo),
                  onPressed: () async {
                    final x = await _pick.pickImage(
                        source: ImageSource.gallery);
                    if (x != null) await _send(img: x);
                  }),
              Expanded(
                child: TextField(
                    controller: _msgCtl,
                    decoration:
                    const InputDecoration(hintText: 'Say something…'),
                    onSubmitted: (v) {
                      final t = v.trim();
                      if (t.isNotEmpty) {
                        _send(text: t);
                        _msgCtl.clear();
                      }
                    }),
              ),
              IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    final t = _msgCtl.text.trim();
                    if (t.isNotEmpty) {
                      _send(text: t);
                      _msgCtl.clear();
                    }
                  }),
            ],
          ),
        ],
      ),
    );
  }
}
