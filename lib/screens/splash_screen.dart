import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/auth_provider.dart';
import '../services/app_config_service.dart';
import '../utils/constants.dart';
import 'main_screen.dart';
import 'auth/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _logoUrl;
  String _appName = 'KAZARIA';
  String _appDescription = 'Marketplace';
  bool _isLoadingLogo = true;

  @override
  void initState() {
    super.initState();
    _loadAppConfig();
    // Attendre que le widget soit construit avant d'initialiser
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _loadAppConfig() async {
    try {
      final appConfigService = AppConfigService();
      final response = await appConfigService.getAppLogo();
      
      if (response['success'] && mounted) {
        setState(() {
          _logoUrl = response['logo'];
          _appName = response['app_name'] ?? 'KAZARIA';
          _appDescription = 'Marketplace';
          _isLoadingLogo = false;
        });
      } else {
        setState(() {
          _isLoadingLogo = false;
        });
      }
    } catch (e) {
      print('Erreur lors du chargement du logo: $e');
      setState(() {
        _isLoadingLogo = false;
      });
    }
  }

  Future<void> _initializeApp() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Vérifier l'état d'authentification
    await authProvider.checkAuthStatus();
    
    // Attendre au moins 2 secondes pour le splash screen
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    // Navigation vers l'écran approprié
    if (authProvider.isAuthenticated) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo depuis l'API
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _isLoadingLogo
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    )
                  : _logoUrl != null
                      ? ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: _logoUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                              ),
                            ),
                            errorWidget: (context, url, error) => const Center(
                              child: Text(
                                'K',
                                style: TextStyle(
                                  fontSize: 60,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        )
                      : const Center(
                          child: Text(
                            'K',
                            style: TextStyle(
                              fontSize: 60,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
            ),
            const SizedBox(height: 24),
            Text(
              _appName,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _appDescription,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.white,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}

