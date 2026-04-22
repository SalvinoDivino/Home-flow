import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _contentController;
  late Animation<double> _logoScale;
  late Animation<double> _contentOpacity;
  late Animation<Offset> _contentSlide;

  bool _showAddProfile = false;
  final _nameController = TextEditingController();
  String _selectedAvatar = '👤';
  String _selectedColor = '#3d5af1';

  final List<String> _avatarOptions = [
    '👤', '👩', '👨', '👧', '👦', '👴', '👵', '🧑',
    '👩‍💻', '👨‍💻', '👩‍🍳', '👨‍🍳', '🧑‍🎨', '🧑‍🚀', '🦸', '🧙',
  ];

  final List<String> _colorOptions = [
    '#3d5af1', '#6c4ef2', '#22c55e', '#f59e0b',
    '#ef4444', '#06b6d4', '#ec4899', '#8b5cf6',
  ];

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _contentController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);

    _logoScale = CurvedAnimation(parent: _logoController, curve: Curves.elasticOut);
    _contentOpacity = CurvedAnimation(parent: _contentController, curve: Curves.easeIn);
    _contentSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _contentController, curve: Curves.easeOut));

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 400), () => _contentController.forward());
  }

  @override
  void dispose() {
    _logoController.dispose();
    _contentController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo animated
                    ScaleTransition(
                      scale: _logoScale,
                      child: Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.secondary.withOpacity(0.4),
                                  blurRadius: 24,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.home_rounded, color: Colors.white, size: 44),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'HomeFlow',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Gestión inteligente del hogar',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Content animated
                    SlideTransition(
                      position: _contentSlide,
                      child: FadeTransition(
                        opacity: _contentOpacity,
                        child: _showAddProfile ? _buildAddProfileForm() : _buildProfileList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileList() {
    final auth = context.watch<AuthService>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Quién eres?',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Selecciona tu perfil para continuar',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 24),

        // Profile cards
        ...auth.profiles.map((profile) => _ProfileCard(
          profile: profile,
          onTap: () => _loginAs(profile),
        )),

        const SizedBox(height: 16),

        // Add profile button
        GestureDetector(
          onTap: () => setState(() => _showAddProfile = true),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.border, width: 1),
              borderRadius: BorderRadius.circular(16),
              color: AppTheme.surfaceLight.withOpacity(0.3),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline, color: AppTheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Añadir perfil',
                  style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w500, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddProfileForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios_rounded, color: AppTheme.textSecondary, size: 18),
              onPressed: () => setState(() => _showAddProfile = false),
            ),
            Text(
              'Nuevo perfil',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Avatar selection
        Text('Elige un avatar', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        Container(
          decoration: AppTheme.glassDecoration(),
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _avatarOptions.map((emoji) => GestureDetector(
              onTap: () => setState(() => _selectedAvatar = emoji),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _selectedAvatar == emoji ? AppTheme.primary.withOpacity(0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedAvatar == emoji ? AppTheme.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
              ),
            )).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // Color selection
        Text('Color de perfil', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        Row(
          children: _colorOptions.map((hex) {
            final color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = hex),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _selectedColor == hex ? Colors.white : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Name field
        TextField(
          controller: _nameController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Tu nombre',
            prefixIcon: Icon(Icons.person_outline, color: AppTheme.textSecondary),
          ),
        ),

        const SizedBox(height: 24),

        ElevatedButton(
          onPressed: _createProfile,
          child: const Text('Crear perfil'),
        ),
      ],
    );
  }

  Future<void> _loginAs(UserProfile profile) async {
    final auth = context.read<AuthService>();
    await auth.login(profile);
  }

  Future<void> _createProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduce un nombre'), backgroundColor: AppTheme.danger),
      );
      return;
    }
    final auth = context.read<AuthService>();
    await auth.addProfile(name, _selectedAvatar, _selectedColor);
    setState(() => _showAddProfile = false);
    _nameController.clear();
  }
}

class _ProfileCard extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onTap;

  const _ProfileCard({required this.profile, required this.onTap});

  @override
  State<_ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<_ProfileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.profile.colorValue;
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _hovered ? AppTheme.surfaceLight : AppTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hovered ? color.withOpacity(0.6) : AppTheme.border,
              width: 1.5,
            ),
            boxShadow: _hovered
                ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 16, spreadRadius: 2)]
                : [],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.4), width: 2),
                ),
                child: Center(child: Text(widget.profile.avatar, style: const TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.profile.name,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Toca para entrar',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: _hovered ? color : AppTheme.textMuted,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
