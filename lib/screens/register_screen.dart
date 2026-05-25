import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  final int returnIndex;
  const RegisterScreen({super.key, this.returnIndex = 0});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    auth.clearError();

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        _errorSnackBar('Please fill in all fields.'),
      );
      return;
    }

    final success = await auth.register(name, email, password);

    if (!mounted) return;

    if (success) {
      Navigator.pushNamedAndRemoveUntil(
        context, '/', (route) => false, arguments: widget.returnIndex,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        _errorSnackBar(auth.errorMessage ?? 'Registration failed.'),
      );
    }
  }

  SnackBar _errorSnackBar(String message) {
    return SnackBar(
      content: Text(
        message,
        style: GoogleFonts.manrope(color: Colors.white, fontSize: 13),
      ),
      backgroundColor: const Color(0xFFA73B21),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Row(
                        children: [
                          const Icon(Icons.chevron_left, color: Color(0xFF785A1A), size: 24),
                          Text(
                            "BACK",
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              color: const Color(0xFF785A1A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      "SAHAMA FASHION",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: const Color(0xFF785A1A),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Main Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    const SizedBox(height: 48),
                    Text(
                      "Create Account",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF31332F),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Join our community for a curated shopping experience and exclusive rewards.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF5E605B),
                      ),
                    ),
                    const SizedBox(height: 64),

                    // Name Field
                    _buildInputField(
                      label: "FULL NAME",
                      icon: Icons.person_outline,
                      hint: "John Doe",
                      controller: _nameController,
                    ),
                    const SizedBox(height: 24),

                    // Email Field
                    _buildInputField(
                      label: "EMAIL ADDRESS",
                      icon: Icons.mail_outline,
                      hint: "name@example.com",
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),

                    // Password Field
                    _buildPasswordField(),
                    const SizedBox(height: 48),

                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: auth.isLoading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF785A1A),
                          foregroundColor: const Color(0xFFFFF8F1),
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 10,
                          shadowColor: const Color(0xFF785A1A).withValues(alpha: 0.2),
                        ),
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFFFF8F1),
                                ),
                              )
                            : Text(
                                "JOIN NOW",
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 3,
                                  fontSize: 12,
                                ),
                              ),
                      ),
                    ),

                    // Divider
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Row(
                        children: [
                          Expanded(child: Divider(color: const Color(0xFFB2B2AD).withValues(alpha: 0.15))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "OR",
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFB2B2AD),
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: const Color(0xFFB2B2AD).withValues(alpha: 0.15))),
                        ],
                      ),
                    ),

                    // Secondary Action
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushReplacementNamed(
                          context, '/login', arguments: widget.returnIndex,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFEEE9),
                          foregroundColor: const Color(0xFF31332F),
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          "SIGN IN TO ACCOUNT",
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Social Auth
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _socialButton("assets/images/social/google.png"),
                        const SizedBox(width: 24),
                        _socialButton("assets/images/social/facebook.png"),
                        const SizedBox(width: 24),
                        _socialButton("assets/images/social/apple.png"),
                      ],
                    ),
                    const SizedBox(height: 64),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: const Color(0xFF785A1A),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFEFEEE9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: GoogleFonts.manrope(fontSize: 14, color: const Color(0xFF31332F)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.manrope(color: const Color(0xFFB2B2AD), fontSize: 14),
              prefixIcon: Icon(icon, color: const Color(0xFFB2B2AD), size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "PASSWORD",
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: const Color(0xFF785A1A),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFEFEEE9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: GoogleFonts.manrope(fontSize: 14, color: const Color(0xFF31332F)),
            decoration: InputDecoration(
              hintText: "••••••••",
              hintStyle: GoogleFonts.manrope(color: const Color(0xFFB2B2AD), fontSize: 14),
              prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFB2B2AD), size: 20),
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: const Color(0xFFB2B2AD),
                  size: 20,
                ),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialButton(String iconUrl) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Color(0xFFEFEEE9),
        shape: BoxShape.circle,
      ),
      child: Image.asset(iconUrl, width: 24, height: 24),
    );
  }
}
