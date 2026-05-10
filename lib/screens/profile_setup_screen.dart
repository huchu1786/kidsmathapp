import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/storage_service.dart';
import '../models/user_profile.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedAvatar = '🦁';

  final List<String> _avatars = ['🦁', '🦄', '🐼', '🚀', '👸', '🦖', '🐯', '🐸', '🦊', '🦋', '🐙', '🦕'];

  void _saveAndContinue() async {
    if (_nameController.text.trim().isEmpty) return;
    final profile = UserProfile(
      name: _nameController.text.trim(),
      avatar: _selectedAvatar,
    );
    await context.read<StorageService>().saveProfile(profile);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Title
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF4DC9F6), Color(0xFFC44DFF)],
                ).createShader(bounds),
                child: Text(
                  'Create Your Profile!',
                  style: AppTheme.titleStyle.copyWith(fontSize: 30, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.3, end: 0),

              const SizedBox(height: 6),
              Text(
                'Choose an avatar and enter your name 🎉',
                style: AppTheme.bodyStyle.copyWith(color: AppTheme.slate800.withOpacity(0.55), fontSize: 15),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 30),

              // Selected avatar big display
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4DC9F6), Color(0xFFC44DFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4DC9F6).withOpacity(0.5),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(_selectedAvatar, style: const TextStyle(fontSize: 58)),
                ),
              )
                  .animate(key: ValueKey(_selectedAvatar))
                  .scale(duration: 350.ms, curve: Curves.elasticOut),

              const SizedBox(height: 24),

              // Avatar grid
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(radius: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pick your avatar:', style: AppTheme.bodyStyle.copyWith(fontSize: 15, color: AppTheme.slate800.withOpacity(0.6))),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: _avatars.asMap().entries.map((e) {
                        final avatar = e.value;
                        final isSelected = _selectedAvatar == avatar;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedAvatar = avatar),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isSelected
                                  ? const LinearGradient(colors: [Color(0xFF4DC9F6), Color(0xFF0099CC)])
                                  : null,
                              color: isSelected ? null : Colors.white.withOpacity(0.8),
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected ? const Color(0xFF4DC9F6).withOpacity(0.5) : Colors.black.withOpacity(0.08),
                                  blurRadius: isSelected ? 16 : 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              border: Border.all(
                                color: isSelected ? const Color(0xFF4DC9F6) : Colors.white,
                                width: 2.5,
                              ),
                            ),
                            child: Center(
                              child: Text(avatar, style: TextStyle(fontSize: isSelected ? 28 : 26)),
                            ),
                          ),
                        ).animate(delay: (e.key * 40).ms).scale(duration: 300.ms, curve: Curves.easeOut);
                      }).toList(),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 20),

              // Name input
              Container(
                decoration: AppTheme.glassCard(radius: 20),
                child: TextField(
                  controller: _nameController,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.words,
                  style: AppTheme.titleStyle.copyWith(fontSize: 26),
                  decoration: InputDecoration(
                    hintText: 'Your name...',
                    hintStyle: AppTheme.titleStyle.copyWith(color: Colors.black26, fontSize: 22),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Text('✏️', style: TextStyle(fontSize: 24)),
                    ),
                    prefixIconConstraints: const BoxConstraints(minWidth: 50, minHeight: 40),
                  ),
                  onSubmitted: (_) => _saveAndContinue(),
                ),
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 30),

              // Start button
              GestureDetector(
                onTap: _saveAndContinue,
                child: Container(
                  width: double.infinity,
                  height: 66,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF57D163), Color(0xFF1E8A2A)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF57D163).withOpacity(0.55),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🚀', style: TextStyle(fontSize: 26)),
                      const SizedBox(width: 10),
                      Text(
                        'Start Adventure!',
                        style: AppTheme.buttonTextStyle.copyWith(fontSize: 22),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 20),
            ],
          ),
        ),
      );
  }
}
