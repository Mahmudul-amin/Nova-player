import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../viewmodels/audio_player_viewmodel.dart';

class EqualizerScreen extends StatelessWidget {
  const EqualizerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioPlayerViewModel>(
      builder: (context, model, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0B0F1A), Color(0xFF1A1040)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('Equalizer', style: TextStyle(fontWeight: FontWeight.bold)),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                TextButton(
                  onPressed: model.resetEqualizer,
                  child: const Text('RESET', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildPresets(model),
                  const SizedBox(height: 30),
                  // Adjusted height for faders to prevent overflow
                  SizedBox(
                    height: 300, 
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(10, (index) => Expanded(child: _buildFader(context, model, index))),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildBassControls(model),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPresets(AudioPlayerViewModel model) {
    final presets = model.presetNames;
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: presets.length,
        itemBuilder: (context, index) {
          final name = presets[index];
          final isSelected = model.selectedPreset == name; 
          return GestureDetector(
            onTap: () => model.setPreset(name),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: isSelected ? null : Border.all(color: Colors.white12),
              ),
              child: Center(
                child: Text(
                  name,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFader(BuildContext context, AudioPlayerViewModel model, int index) {
    final bands = ['60', '150', '400', '1k', '2.4k', '4k', '6k', '8k', '12k', '16k'];
    
    return Column(
      children: [
        Text(
          model.equalizerGains[index].toStringAsFixed(0),
          style: const TextStyle(color: AppTheme.primaryColor, fontSize: 10, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text('+12', style: TextStyle(color: Colors.white30, fontSize: 8)),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              activeTrackColor: AppTheme.primaryColor,
              inactiveTrackColor: Colors.white12,
              thumbColor: Colors.white,
              trackShape: const RectangularSliderTrackShape(),
            ),
            child: RotatedBox(
              quarterTurns: 3,
              child: Slider(
                value: model.equalizerGains[index],
                min: -12.0,
                max: 12.0,
                onChanged: (v) => model.setEqualizerGain(index, v),
              ),
            ),
          ),
        ),
        const Text('-12', style: TextStyle(color: Colors.white30, fontSize: 8)),
        const SizedBox(height: 8),
        Text(bands[index], style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildBassControls(AudioPlayerViewModel model) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(
            child: _buildEffectCard(
              icon: Icons.speaker_group_rounded,
              label: 'BASS BOOST',
              value: model.bassBoost,
              onChanged: model.setBassBoost,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildEffectCard(
              icon: Icons.surround_sound_rounded,
              label: 'VIRTUAL',
              value: 0.0, 
              onChanged: (v) {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEffectCard({required IconData icon, required String label, required double value, required Function(double) onChanged}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 24),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.white70)),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              activeTrackColor: AppTheme.primaryColor,
              inactiveTrackColor: Colors.white12,
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: value,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
