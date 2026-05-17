import 'package:flutter/material.dart';

import '../state/app_controller.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _showPassword = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchMode(bool isLogin) {
    setState(() {
      _isLogin = isLogin;
      _showPassword = false;
    });
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (_isLogin) {
      final error = await widget.controller.login(
        email: email,
        password: password,
      );

      if (!mounted) {
        return;
      }

      if (error != null) {
        _showMessage(error, isError: true);
      }
    } else {
      await widget.controller.register(
        name: _nameController.text.trim(),
        email: email,
        password: password,
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError
            ? Colors.redAccent
            : Theme.of(context).colorScheme.primary,
      ),
    );
  }

  String? _validateName(String? value) {
    if (_isLogin) {
      return null;
    }

    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Введите имя.';
    }
    if (text.length < 2) {
      return 'Имя должно быть не короче 2 символов.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Введите почту.';
    }

    final pattern = RegExp(r'^[\w\.\-]+@[\w\.\-]+\.\w+$');
    if (!pattern.hasMatch(text)) {
      return 'Введите корректный email.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Введите пароль.';
    }
    if (text.length < 6) {
      return 'Пароль должен быть не короче 6 символов.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFFFAEFE0),
              Color(0xFFF7F4EE),
              Color(0xFFF2F7F5),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth > 720 ? 500.0 : 440.0;

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x140B6E69),
                            blurRadius: 36,
                            offset: Offset(0, 18),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Container(
                                height: 190,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: <Color>[
                                      Color(0xFF0B6E69),
                                      Color(0xFF154B5E),
                                      Color(0xFFE07A2F),
                                    ],
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(22),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: const <Widget>[
                                      CircleAvatar(
                                        radius: 26,
                                        backgroundColor: Color(0x2BFFFFFF),
                                        child: Icon(
                                          Icons.explore_rounded,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                      Spacer(),
                                      Text(
                                        'Куда сходить?',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800,
                                          height: 1.05,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Учебное приложение для подбора мест с локальной регистрацией и фильтрами.',
                                        style: TextStyle(
                                          color: Color(0xFFE8F4F0),
                                          fontSize: 15,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF2EFE8),
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _ModeButton(
                                        label: 'Вход',
                                        icon: Icons.login_rounded,
                                        isActive: _isLogin,
                                        onTap: () => _switchMode(true),
                                      ),
                                    ),
                                    Expanded(
                                      child: _ModeButton(
                                        label: 'Регистрация',
                                        icon: Icons.person_add_alt_rounded,
                                        isActive: !_isLogin,
                                        onTap: () => _switchMode(false),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: _isLogin
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        key: const ValueKey('name'),
                                        padding:
                                            const EdgeInsets.only(bottom: 14),
                                        child: TextFormField(
                                          controller: _nameController,
                                          textInputAction:
                                              TextInputAction.next,
                                          validator: _validateName,
                                          decoration: const InputDecoration(
                                            labelText: 'Имя',
                                            hintText: 'Например, Анна',
                                            prefixIcon: Icon(
                                              Icons.person_outline_rounded,
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                validator: _validateEmail,
                                decoration: const InputDecoration(
                                  labelText: 'Почта',
                                  hintText: 'example@mail.ru',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: !_showPassword,
                                textInputAction: TextInputAction.done,
                                validator: _validatePassword,
                                onFieldSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  labelText: 'Пароль',
                                  hintText: 'Не короче 6 символов',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _showPassword = !_showPassword;
                                      });
                                    },
                                    icon: Icon(
                                      _showPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              FilledButton(
                                onPressed: _isSubmitting ? null : _submit,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    _isSubmitting
                                        ? 'Подождите...'
                                        : _isLogin
                                            ? 'Войти'
                                            : 'Создать аккаунт',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextButton(
                                onPressed: () => _switchMode(!_isLogin),
                                child: Text(
                                  _isLogin
                                      ? 'Нет аккаунта? Зарегистрироваться'
                                      : 'Уже есть аккаунт? Войти',
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Авторизация локальная: данные сохраняются только внутри приложения.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF6C7A7D),
                                  height: 1.4,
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
            },
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: isActive ? const Color(0xFF0B6E69) : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 18,
              color: isActive ? Colors.white : const Color(0xFF6F7B7E),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? Colors.white : const Color(0xFF6F7B7E),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
