import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';
import '../../core/secure_storage_image.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _search = TextEditingController();
  String _category = 'All';
  final _categories = const ['All', 'Music', 'Dance', 'Writing', 'Sports', 'Science', 'Public speaking', 'Technology'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Discover talents', style: TextStyle(fontWeight: FontWeight.w900))),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by name, skill or location'),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: _categories
                    .map((category) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _category == category,
                            onSelected: (_) => setState(() => _category = category),
                          ),
                        ))
                    .toList(),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: AppServices.talents.where('status', isEqualTo: 'published').orderBy('updatedAt', descending: true).limit(60).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const _Message('Talent profiles are not available right now.');
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final query = _search.text.trim().toLowerCase();
                  final documents = snapshot.data!.docs.where((document) {
                    final data = document.data();
                    final rawCategories = data['categories'];
                    final categories = rawCategories is List ? rawCategories.whereType<String>().toList() : <String>[];
                    final matchesCategory = _category == 'All' || categories.any((value) => value.toLowerCase() == _category.toLowerCase());
                    final haystack = '${_text(data['displayName'])} ${_text(data['location'])} ${categories.join(' ')} ${_text(data['headline'])}'.toLowerCase();
                    return matchesCategory && haystack.contains(query);
                  }).toList();
                  if (documents.isEmpty) return const _Message('No talent profiles match this search yet.');
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: documents.length,
                    itemBuilder: (context, index) {
                      final data = documents[index].data();
                      final name = _text(data['displayName']).trim().isEmpty ? 'TACIA member' : _text(data['displayName']);
                      final photoPath = data['photoPath'];
                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Brand.border)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(13),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFEDE5F7),
                            child: photoPath is String && photoPath.isNotEmpty
                                ? ClipOval(child: SecureStorageImage(path: photoPath, width: 40, height: 40, placeholder: Text(_initial(name), style: const TextStyle(color: Brand.purple, fontWeight: FontWeight.w900))))
                                : Text(_initial(name), style: const TextStyle(color: Brand.purple, fontWeight: FontWeight.w900)),
                          ),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${_text(data['headline']).isEmpty ? 'Talent profile' : _text(data['headline'])}\n${_text(data['location']).isEmpty ? 'Location not provided' : _text(data['location'])}', maxLines: 2),
                          isThreeLine: true,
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

String _text(dynamic value) => value is String ? value : '';
String _initial(String value) => value.trim().isEmpty ? 'T' : value.trim().substring(0, 1).toUpperCase();

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Brand.muted)),
        ),
      );
}
