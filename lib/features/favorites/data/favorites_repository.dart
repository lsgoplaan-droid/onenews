import 'package:supabase_flutter/supabase_flutter.dart';
import '../../news/data/models/article_model.dart';

class FavoritesRepository {
  final _supabase = Supabase.instance.client;

  String? get _userId => _supabase.auth.currentUser?.id;

  Future<List<Article>> fetchAll() async {
    final uid = _userId;
    if (uid == null) return [];

    final data = await _supabase
        .from('favorites')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false);

    return (data as List)
        .cast<Map<String, dynamic>>()
        .map(Article.fromSupabase)
        .toList();
  }

  Future<void> add(Article article) async {
    final uid = _userId;
    if (uid == null) return;

    await _supabase
        .from('favorites')
        .upsert(article.toSupabase(uid), onConflict: 'user_id,article_url');
  }

  Future<void> remove(String articleUrl) async {
    final uid = _userId;
    if (uid == null) return;

    await _supabase
        .from('favorites')
        .delete()
        .eq('user_id', uid)
        .eq('article_url', articleUrl);
  }

  Future<bool> isFavorite(String articleUrl) async {
    final uid = _userId;
    if (uid == null) return false;

    final data = await _supabase
        .from('favorites')
        .select('id')
        .eq('user_id', uid)
        .eq('article_url', articleUrl)
        .limit(1);

    return (data as List).isNotEmpty;
  }
}
