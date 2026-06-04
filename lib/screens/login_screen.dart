import 'package:flutter/material.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shakeAnimation;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _logoVisible = false;
  bool _formVisible = false;

  bool _emailVisible = false;
  bool _passwordVisible = false;
  bool _buttonVisible = false;

  double _buttonScale = 1.0;
  bool _isLoading = false;
  bool _isSuccess = false;
  double _checkmarkScale = 0.0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _startIntroAnimations();
  }

  void _startIntroAnimations() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _logoVisible = true);
    });

    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _formVisible = true);
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _emailVisible = true);
    });

    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) setState(() => _passwordVisible = true);
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _buttonVisible = true);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _shake() {
    _controller.reset();
    _controller.forward();
  }

  void _reset() {
    setState(() {
      _isSuccess = false;
      _isLoading = false;
      _checkmarkScale = 0.0;
      _emailController.clear();
      _passwordController.clear();
      _logoVisible = false;
      _formVisible = false;
      _emailVisible = false;
      _passwordVisible = false;
      _buttonVisible = false;
    });
    _startIntroAnimations();
  }

  void _onButtonTapDown(TapDownDetails details) {
    if (_isLoading || _isSuccess) return;
    setState(() => _buttonScale = 0.95);
  }

  void _onButtonTapUp(TapUpDetails details) {
    if (_isLoading || _isSuccess) return;
    setState(() => _buttonScale = 1.0);
  }

  void _onButtonTapCancel() {
    setState(() => _buttonScale = 1.0);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _shake();
      _showError('Please fill all fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _isSuccess = false;
      _checkmarkScale = 0.0;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    if (_emailController.text == 'test@test.com' &&
        _passwordController.text == '123456') {
      setState(() {
        _isLoading = false;
        _isSuccess = true;
      });

      await Future.delayed(const Duration(milliseconds: 100));

      if (mounted) {
        setState(() => _checkmarkScale = 1.0);
      }

      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) => const HomeScreen()))
            .then((_) {
              _reset();
            });
      }
    } else {
      setState(() {
        _isLoading = false;
      });
      _shake();
      _showError('Invalid credentials');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Screen Animations'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Stack(
        children: [
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedOpacity(
                opacity: _logoVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 800),
                child: Icon(
                  Icons.lock,
                  size: 80,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            bottom: _formVisible ? 40 : -300,
            left: 0,
            right: 0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _isSuccess
                    ? SizedBox(
                        key: const ValueKey('success'),
                        height: 250,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedScale(
                              scale: _checkmarkScale,
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.elasticOut,
                              child: const Hero(
                                tag: 'success_icon',
                                child: Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 100,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _isLoading
                    ? SizedBox(
                        key: const ValueKey('loading'),
                        height: 250,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      )
                    : AnimatedBuilder(
                        key: const ValueKey('form'),
                        animation: _shakeAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(_shakeAnimation.value, 0),
                            child: child,
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedOpacity(
                              opacity: _emailVisible ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 400),
                              child: AnimatedPadding(
                                duration: const Duration(milliseconds: 400),
                                padding: EdgeInsets.only(
                                  top: _emailVisible ? 0 : 20,
                                ),
                                child: TextField(
                                  controller: _emailController,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(Icons.email),
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            AnimatedOpacity(
                              opacity: _passwordVisible ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 400),
                              child: AnimatedPadding(
                                duration: const Duration(milliseconds: 400),
                                padding: EdgeInsets.only(
                                  top: _passwordVisible ? 0 : 20,
                                ),
                                child: TextField(
                                  controller: _passwordController,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(Icons.lock),
                                    border: OutlineInputBorder(),
                                  ),
                                  obscureText: true,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            AnimatedOpacity(
                              opacity: _buttonVisible ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 400),
                              child: AnimatedPadding(
                                duration: const Duration(milliseconds: 400),
                                padding: EdgeInsets.only(
                                  top: _buttonVisible ? 0 : 20,
                                ),
                                child: GestureDetector(
                                  onTapDown: _onButtonTapDown,
                                  onTapUp: _onButtonTapUp,
                                  onTapCancel: _onButtonTapCancel,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 100),
                                    transform: Matrix4.identity()
                                      ..scale(_buttonScale),
                                    transformAlignment: Alignment.center,
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: 50,
                                      child: ElevatedButton(
                                        onPressed: _login,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              theme.colorScheme.primary,
                                          foregroundColor:
                                              theme.colorScheme.onPrimary,
                                        ),
                                        child: const Text('Login'),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
