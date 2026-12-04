import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/campaign_autosave.dart';

final campaignAutosaveExistsProvider = FutureProvider<bool>((ref) async {
  void refresh() => ref.invalidateSelf();
  CampaignAutosave.changes.addListener(refresh);
  ref.onDispose(() => CampaignAutosave.changes.removeListener(refresh));
  final prefs = await SharedPreferences.getInstance();
  return prefs.containsKey('autosave_campaign');
});
