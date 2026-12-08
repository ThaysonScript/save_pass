import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:save_pass/src/controller/sqlite_password_controller.dart';
import 'package:save_pass/src/model/user_profile_model.dart';
import 'package:save_pass/ui/colors.dart';
import 'package:save_pass/ui/components/app_button.dart';
import 'package:save_pass/ui/components/custom_text_field.dart';
import 'package:save_pass/ui/text_styles.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  SQlitePasswordController? _controller;
  bool _profileLoaded = false;
  bool _isObscure = true;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final controller = context.read<SQlitePasswordController>();
    if (_controller != controller) {
      _controller?.removeListener(_syncProfile);
      _controller = controller;
      _controller!.addListener(_syncProfile);
    }
    _syncProfile();
  }

  /// Preenche os campos com os dados salvos assim que o perfil é carregado.
  void _syncProfile() {
    if (_profileLoaded) return;

    final UserProfileModel? profile = _controller?.profile;
    if (profile == null) return;

    _profileLoaded = true;
    _usernameController.text = profile.username;
    _emailController.text = profile.email;
    _passwordController.text = profile.password;
  }

  @override
  void dispose() {
    _controller?.removeListener(_syncProfile);
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    final String username = value?.trim() ?? '';
    if (username.isEmpty) {
      return 'Informe o nome de usuário';
    }
    if (username.length < 3) {
      return 'O nome deve ter pelo menos 3 caracteres';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Informe o e-mail de recuperação';
    }
    if (!_emailRegex.hasMatch(email)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';
    if (password.isEmpty) {
      return 'Informe a senha';
    }
    if (password.length < 6) {
      return 'A senha deve ter pelo menos 6 caracteres';
    }
    return null;
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final UserProfileModel profile = UserProfileModel(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    await context.read<SQlitePasswordController>().saveProfile(profile);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perfil salvo com sucesso!'),
        backgroundColor: AppColors.primary,
      ),
    );
    Navigator.pop(context);
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyle.bodyText1),
    );
  }

  Widget _avatarPreview() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _usernameController,
      builder: (context, value, _) {
        final String username = value.text.trim();
        final String initials = username.length >= 2
            ? username.substring(0, 2).toUpperCase()
            : 'US';

        return Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryLight, AppColors.primary],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: Text(
              initials,
              style: AppTextStyle.headline2.copyWith(
                color: AppColors.black900,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          tooltip: 'Voltar',
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Meu perfil'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _avatarPreview()),
                const SizedBox(height: 24),
                Text('Seus dados', style: AppTextStyle.headline5),
                const SizedBox(height: 4),
                Text(
                  'Mantenha suas informações de recuperação atualizadas.',
                  style: AppTextStyle.caption.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
                const SizedBox(height: 28),
                _label('Nome de usuário'),
                CustomTextField(
                  hintText: 'Como podemos te chamar?',
                  controller: _usernameController,
                  validator: _validateUsername,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 20),
                _label('E-mail de recuperação'),
                CustomTextField(
                  hintText: 'seuemail@exemplo.com',
                  controller: _emailController,
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 20),
                _label('Senha'),
                CustomTextField(
                  hintText: 'Mínimo de 6 caracteres',
                  controller: _passwordController,
                  validator: _validatePassword,
                  obscureText: _isObscure,
                  textInputAction: TextInputAction.done,
                  suffix: IconButton(
                    tooltip: _isObscure ? 'Mostrar senha' : 'Ocultar senha',
                    icon: Icon(
                      _isObscure ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.gray200,
                    ),
                    onPressed: () {
                      setState(() => _isObscure = !_isObscure);
                    },
                  ),
                ),
                const SizedBox(height: 32),
                AppButton(
                  text: _isSaving ? 'Salvando...' : 'Salvar perfil',
                  onPressed: _isSaving ? () {} : _saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
