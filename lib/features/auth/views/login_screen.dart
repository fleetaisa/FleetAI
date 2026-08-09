import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_assets.dart';
import '../viewmodels/login_viewmodel.dart';
import '../../map/views/map_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel();
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    setState(() {});
  }

  Future<void> _handleSubmit() async {
    final success = await _viewModel.submit(context);
    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MapScreen()),
      );
    }
  }

  Widget _buildTabToggle() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.deepNavy,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _viewModel.toggleMode(false),
              child: Container(
                decoration: BoxDecoration(
                  gradient: !_viewModel.isSignUpMode ? AppColors.primaryGradient : null,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Log In',
                  style: AppTypography.buttonText.copyWith(
                    color: !_viewModel.isSignUpMode ? AppColors.textWhite : AppColors.mutedGray,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _viewModel.toggleMode(true),
              child: Container(
                decoration: BoxDecoration(
                  gradient: _viewModel.isSignUpMode ? AppColors.primaryGradient : null,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Sign Up',
                  style: AppTypography.buttonText.copyWith(
                    color: _viewModel.isSignUpMode ? AppColors.textWhite : AppColors.mutedGray,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textWhite),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.deepNavy,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.mutedGray.withValues(alpha: 0.2)),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword && !_viewModel.isPasswordVisible,
            style: AppTypography.bodyLarge,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.mutedGray),
              prefixIcon: Icon(prefixIcon, color: AppColors.mutedGray),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        _viewModel.isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.mutedGray,
                      ),
                      onPressed: _viewModel.togglePasswordVisibility,
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton(String label, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.deepNavy,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.mutedGray.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepNavy,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top branding section
            Expanded(
              flex: 3,
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AppAssets.logo,
                        height: 90,
                        width: 90,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'GROW Fleet AI',
                        style: AppTypography.headlineLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Bottom Sheet Panel
            Expanded(
              flex: 7,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.panelNavy,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTabToggle(),
                        const SizedBox(height: 32),
                        
                        if (_viewModel.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Text(
                              _viewModel.errorMessage!,
                              style: AppTypography.bodyMedium.copyWith(color: Colors.redAccent),
                              textAlign: TextAlign.center,
                            ),
                          ),

                        if (_viewModel.isSignUpMode) ...[
                          _buildTextField(
                            label: 'Full Name',
                            controller: _viewModel.nameController,
                            hint: 'David Johnson',
                            prefixIcon: Icons.person_outline,
                          ),
                          const SizedBox(height: 20),
                          _buildTextField(
                            label: 'Phone Number',
                            controller: _viewModel.phoneController,
                            hint: '+1 234 567 8900',
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 20),
                        ],

                        _buildTextField(
                          label: 'Email Address',
                          controller: _viewModel.emailController,
                          hint: 'davidjohnson@gmail.com',
                          prefixIcon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 20),

                        _buildTextField(
                          label: 'Enter Password',
                          controller: _viewModel.passwordController,
                          hint: '••••••••',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                        ),
                        const SizedBox(height: 20),

                        if (_viewModel.isSignUpMode) ...[
                          _buildTextField(
                            label: 'Confirm Password',
                            controller: _viewModel.confirmPasswordController,
                            hint: '••••••••',
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Sub-actions row
                        Row(
                          children: [
                            SizedBox(
                              height: 24,
                              width: 24,
                              child: Checkbox(
                                value: _viewModel.isSignUpMode ? _viewModel.agreeToTerms : _viewModel.rememberMe,
                                onChanged: _viewModel.isSignUpMode ? _viewModel.toggleTerms : _viewModel.toggleRememberMe,
                                activeColor: AppColors.electricPurple,
                                checkColor: AppColors.textWhite,
                                side: BorderSide(color: AppColors.mutedGray.withValues(alpha: 0.5)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _viewModel.isSignUpMode
                                  ? Text.rich(
                                      TextSpan(
                                        text: 'I agree to the ',
                                        style: AppTypography.bodyMedium,
                                        children: [
                                          TextSpan(
                                            text: 'Terms & Conditions',
                                            style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.signalCyan),
                                          ),
                                          const TextSpan(text: ' and '),
                                          TextSpan(
                                            text: 'Privacy Policy',
                                            style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.signalCyan),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Text('Remember me', style: AppTypography.bodyMedium),
                            ),
                            if (!_viewModel.isSignUpMode)
                              TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'Forgot Password?',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.signalCyan,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Action Button
                        GestureDetector(
                          onTap: _viewModel.isLoading ? null : _handleSubmit,
                          child: Container(
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.electricPurple.withValues(alpha: 0.3),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Center(
                              child: _viewModel.isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textWhite),
                                    )
                                  : Text(
                                      _viewModel.isSignUpMode ? 'Sign Up' : 'Log In',
                                      style: AppTypography.buttonText,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: AppColors.mutedGray.withValues(alpha: 0.2))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text('or continue with', style: AppTypography.bodySmall),
                            ),
                            Expanded(child: Divider(color: AppColors.mutedGray.withValues(alpha: 0.2))),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Social Buttons
                        Row(
                          children: [
                            _buildSocialButton('Google', Icons.g_mobiledata_rounded, Colors.redAccent),
                            const SizedBox(width: 16),
                            _buildSocialButton('Facebook', Icons.facebook_rounded, Colors.blueAccent),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
