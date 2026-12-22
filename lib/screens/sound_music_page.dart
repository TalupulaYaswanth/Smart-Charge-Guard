import 'package:flutter/material.dart';
import '../services/battery_service.dart';
import '../theme/smart_charge_theme.dart';

class SoundMusicPage extends StatelessWidget {
  final VoidCallback onMenuTap;
  final String selectedPlatform;
  final String selectedSongTitle;
  final String selectedSongArtist;
  final String? selectedSongArtwork;
  final TextEditingController uriController;
  final bool isSpotifyInstalled;
  final bool isJioSaavnInstalled;
  final bool isYtMusicInstalled;
  final ValueChanged<String> onPlatformSelected;
  final VoidCallback onOpenSongCatalog;
  final Future<void> Function({bool showFeedback}) onSavePreferences;
  final void Function(String uri, String title, String artist) onApplyPreset;
  final VoidCallback onTestAlarm;

  static const List<String> _platforms = [
    'Search Songs',
    'Spotify',
    'JioSaavn',
    'YouTube Music',
    'Default Ringtone/URL',
  ];

  const SoundMusicPage({
    super.key,
    required this.onMenuTap,
    required this.selectedPlatform,
    required this.selectedSongTitle,
    required this.selectedSongArtist,
    required this.selectedSongArtwork,
    required this.uriController,
    required this.isSpotifyInstalled,
    required this.isJioSaavnInstalled,
    required this.isYtMusicInstalled,
    required this.onPlatformSelected,
    required this.onOpenSongCatalog,
    required this.onSavePreferences,
    required this.onApplyPreset,
    required this.onTestAlarm,
  });

  String _getHintForPlatform(String platform) {
    switch (platform) {
      case 'Search Songs':
        return 'Audio stream link or select a song from catalog';
      case 'Spotify':
        return 'Paste Spotify link (https://open.spotify.com/track/...) or song name';
      case 'JioSaavn':
        return 'Paste JioSaavn link (https://www.jiosaavn.com/song/...) or song name';
      case 'YouTube Music':
        return 'Paste YouTube Music link or song name';
      case 'Default Ringtone/URL':
      default:
        return 'Direct MP3/AAC stream link (or leave empty for loud system chime)';
    }
  }

  IconData _getIconForPlatform(String platform) {
    switch (platform) {
      case 'Search Songs':
        return Icons.queue_music_rounded;
      case 'Spotify':
        return Icons.music_note_rounded;
      case 'JioSaavn':
        return Icons.radio_rounded;
      case 'YouTube Music':
        return Icons.play_circle_filled_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final batteryService = BatteryService.instance;

    return SafeArea(
      child: Column(
        children: [
          SmartPageTopBar(
            title: 'Alarm Sound',
            subtitle: 'Music platform, song search & stream URL',
            onMenuTap: onMenuTap,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GlassCard(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Alarm Song / Music Source',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Builder(
                              builder: (_) {
                                final isCustom = BatteryService.resolveTriggerMode(
                                      selectedPlatform,
                                      uriController.text.trim(),
                                    ) ==
                                    BatteryService.modeCustom;
                                final badgeColor = isCustom
                                    ? SmartChargeColors.blueGlow
                                    : SmartChargeColors.greenGlow;
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withOpacity(0.16),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: badgeColor.withOpacity(0.65),
                                    ),
                                  ),
                                  child: Text(
                                    isCustom ? 'CUSTOM TRIGGER' : 'DEFAULT MODE',
                                    style: TextStyle(
                                      color: badgeColor,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _platforms.map((platform) {
                            final isSelected = selectedPlatform == platform;
                            return ChoiceChip(
                              avatar: Icon(
                                _getIconForPlatform(platform),
                                size: 16,
                                color: isSelected ? Colors.white : SmartChargeColors.textSecondary,
                              ),
                              label: Text(
                                platform,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : SmartChargeColors.textSecondary,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: SmartChargeColors.bluePrimary,
                              backgroundColor: const Color(0xFF0A1424),
                              side: BorderSide(
                                color: isSelected
                                    ? SmartChargeColors.blueGlow
                                    : Colors.white12,
                              ),
                              onSelected: (_) => onPlatformSelected(platform),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        if (selectedPlatform == 'Search Songs') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: SmartChargeColors.bluePrimary.withOpacity(0.18),
                                foregroundColor: SmartChargeColors.blueBright,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: const BorderSide(color: SmartChargeColors.blueGlow, width: 1.2),
                                ),
                                elevation: 0,
                              ),
                              icon: const Icon(Icons.search_rounded, size: 20),
                              label: const Text(
                                'SEARCH & SELECT ANY SONG',
                                style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4),
                              ),
                              onPressed: onOpenSongCatalog,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A1424),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: selectedSongArtwork != null && selectedSongArtwork!.isNotEmpty
                                      ? Image.network(
                                          selectedSongArtwork!,
                                          width: 44,
                                          height: 44,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            width: 44,
                                            height: 44,
                                            color: SmartChargeColors.bluePrimary.withOpacity(0.14),
                                            child: const Icon(Icons.music_note, color: SmartChargeColors.blueGlow),
                                          ),
                                        )
                                      : Container(
                                          width: 44,
                                          height: 44,
                                          color: SmartChargeColors.bluePrimary.withOpacity(0.14),
                                          child: const Icon(Icons.music_note, color: SmartChargeColors.blueGlow),
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        selectedSongTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        selectedSongArtist,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: SmartChargeColors.textMuted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_rounded, color: SmartChargeColors.blueGlow, size: 20),
                                  tooltip: 'Change Song',
                                  onPressed: onOpenSongCatalog,
                                ),
                              ],
                            ),
                          ),
                        ] else if (selectedPlatform == 'Spotify') ...[
                          _buildAppPlatformCard(
                            color: const Color(0xFF1DB954),
                            icon: Icons.music_note_rounded,
                            title: 'Spotify Music Alarm',
                            subtitle: 'Launches Spotify app & triggers playback',
                            installed: isSpotifyInstalled,
                            openLabel: 'OPEN SPOTIFY',
                            installLabel: 'INSTALL SPOTIFY',
                            onOpen: () => batteryService.openAppOrUri('Spotify', uriController.text.trim()),
                            onInstall: () => batteryService.openAppOrUri('Spotify', 'market://details?id=com.spotify.music'),
                            presets: const ['Wake Up Happy', 'Morning Motivation', 'Top Hits 2026'],
                            onPresetTap: (preset) => onApplyPreset(
                              'spotify:search:${Uri.encodeComponent(preset)}',
                              'Spotify: $preset',
                              'Spotify Playlist Search',
                            ),
                          ),
                        ] else if (selectedPlatform == 'JioSaavn') ...[
                          _buildAppPlatformCard(
                            color: const Color(0xFF2BC5B4),
                            icon: Icons.radio_rounded,
                            title: 'JioSaavn Music Alarm',
                            subtitle: 'Launches JioSaavn app & starts playback on alert',
                            installed: isJioSaavnInstalled,
                            openLabel: 'OPEN JIOSAAVN',
                            installLabel: 'INSTALL JIOSAAVN',
                            onOpen: () => batteryService.openAppOrUri('JioSaavn', uriController.text.trim()),
                            onInstall: () => batteryService.openAppOrUri('JioSaavn', 'market://details?id=com.jiosaavn.android'),
                            presets: const ['Bollywood Wake Up', 'Morning Bhajans', 'Trending Hindi'],
                            onPresetTap: (preset) => onApplyPreset(
                              'jiosaavn://search/${Uri.encodeComponent(preset)}',
                              'JioSaavn: $preset',
                              'JioSaavn Playlist',
                            ),
                          ),
                        ] else if (selectedPlatform == 'YouTube Music') ...[
                          _buildAppPlatformCard(
                            color: const Color(0xFFFF3355),
                            icon: Icons.play_circle_filled_rounded,
                            title: 'YouTube Music Alarm',
                            subtitle: 'Opens YouTube Music track or search query on alert',
                            installed: isYtMusicInstalled,
                            openLabel: 'OPEN YT MUSIC',
                            installLabel: 'INSTALL YT MUSIC',
                            onOpen: () => batteryService.openAppOrUri('YouTube Music', uriController.text.trim()),
                            onInstall: () => batteryService.openAppOrUri(
                              'YouTube Music',
                              'market://details?id=com.google.android.apps.youtube.music',
                            ),
                            presets: const [],
                            onPresetTap: (_) {},
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A1424),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: SmartChargeColors.greenPrimary.withOpacity(0.28),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.volume_up_rounded, color: SmartChargeColors.greenGlow, size: 28),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Built-in Crystal Chime Alert',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      Text(
                                        'Loud system alarm tone. Works 100% offline with full volume override.',
                                        style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        Text(
                          '$selectedPlatform Track URL / Link / Query',
                          style: const TextStyle(color: SmartChargeColors.textSecondary, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: uriController,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: _getHintForPlatform(selectedPlatform),
                            hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                            filled: true,
                            fillColor: const Color(0xFF0A1424),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                            ),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.save_rounded, color: SmartChargeColors.greenGlow),
                              tooltip: 'Save Sound Config',
                              onPressed: () => onSavePreferences(showFeedback: true),
                            ),
                          ),
                          onSubmitted: (_) => onSavePreferences(showFeedback: true),
                        ),

                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, color: SmartChargeColors.greenGlow, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  BatteryService.resolveTriggerMode(
                                            selectedPlatform,
                                            uriController.text.trim(),
                                          ) ==
                                          BatteryService.modeCustom
                                      ? 'Single Mode: Default alarm is suppressed. Only $selectedPlatform trigger will run.'
                                      : 'Single Mode: Custom triggers are disabled. Only the default system alarm will ring.',
                                  style: const TextStyle(color: SmartChargeColors.textSecondary, fontSize: 11.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SmartChargeColors.greenPrimary,
                        foregroundColor: const Color(0xFF041A10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 22),
                      label: const Text(
                        'PREVIEW & TEST ALARM SOUND',
                        style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4),
                      ),
                      onPressed: onTestAlarm,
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

  Widget _buildAppPlatformCard({
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool installed,
    required String openLabel,
    required String installLabel,
    required VoidCallback onOpen,
    required VoidCallback onInstall,
    required List<String> presets,
    required ValueChanged<String> onPresetTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1424),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.black, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(color: SmartChargeColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (installed ? color : SmartChargeColors.warning).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: installed ? color : SmartChargeColors.warning),
                ),
                child: Text(
                  installed ? 'Installed' : 'Missing',
                  style: TextStyle(
                    color: installed ? color : SmartChargeColors.warning,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color,
                    side: BorderSide(color: color),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: Text(openLabel, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                  onPressed: onOpen,
                ),
              ),
              if (!installed) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SmartChargeColors.textSecondary,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(installLabel, style: const TextStyle(fontSize: 11)),
                    onPressed: onInstall,
                  ),
                ),
              ],
            ],
          ),
          if (presets.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text('Quick Presets:', style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: presets
                  .map(
                    (preset) => ActionChip(
                      label: Text(preset, style: const TextStyle(fontSize: 11, color: Colors.white)),
                      backgroundColor: const Color(0xFF152236),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      onPressed: () => onPresetTap(preset),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
