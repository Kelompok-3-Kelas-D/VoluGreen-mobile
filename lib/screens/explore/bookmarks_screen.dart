import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import 'explore_screen.dart';

/// Arsip pribadi relawan, memakai endpoint bookmark yang sama dengan detail kegiatan.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  late Future<List<Activity>> _future = _load();

  Future<List<Activity>> _load() async {
    final rows = await context.read<ApiClient>().get('bookmarks/') as List;
    return [
      for (final row in rows) Activity.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() => _future = next);
    try {
      await next;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Arsip kegiatan')),
    body: FutureBuilder<List<Activity>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorState(message: '${snapshot.error}', onRetry: _reload);
        }
        final activities = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _reload,
          child: activities.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: const [
                    SizedBox(height: 96),
                    Icon(Icons.bookmarks_outlined, size: 32, color: kInkMuted),
                    SizedBox(height: 12),
                    Text(
                      'Arsipmu masih kosong',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kInk, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Simpan kegiatan dari halaman detail untuk menemukannya lagi di sini',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kInkSecondary),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: activities.length,
                  itemBuilder: (context, index) => ActivityCard(
                    activity: activities[index],
                    guest: false,
                    onReturn: _reload,
                  ),
                ),
        );
      },
    ),
  );
}
