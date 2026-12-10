import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import 'kit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  Role role = Role.buyer;
  final login = TextEditingController(), pass = TextEditingController();
  String error = '';
  bool hide = true;

  @override
  void dispose() {
    login.dispose();
    pass.dispose();
    super.dispose();
  }

  void fillDemo() {
    setState(() {
      login.text = role == Role.admin ? demoAdminLogin : demoBuyerLogin;
      pass.text = role == Role.admin ? demoAdminPass : demoBuyerPass;
      error = '';
    });
  }

  void go() {
    FocusScope.of(context).unfocus();
    if (!context.act.login(role, login.text, pass.text)) {
      setState(() => error = 'Неверный логин или пароль');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        SizedBox(
          height: 250 + top,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/products/banner.jpg', fit: BoxFit.cover, errorBuilder: (_, _, _) => ColoredBox(color: p.accentDark)),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.accentDark.withValues(alpha: .55), p.accentDark.withValues(alpha: .92)],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 28,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16)),
                  child: Icon(Icons.shopping_bag_rounded, color: p.accent, size: 30),
                ),
                const SizedBox(height: 14),
                const Text('Башха', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text('Свежие продукты рядом с домом',
                    style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 15)),
              ]),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Seg<Role>(
              items: const [(Role.buyer, 'Покупатель'), (Role.admin, 'Админ')],
              value: role,
              onChanged: (r) => setState(() {
                role = r;
                error = '';
              }),
            ),
            const SizedBox(height: 18),
            TextField(
              key: const Key('login'),
              controller: login,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(hintText: 'Логин', prefixIcon: Icon(Icons.person_outline_rounded)),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('pass'),
              controller: pass,
              obscureText: hide,
              keyboardType: role == Role.buyer ? TextInputType.number : TextInputType.text,
              onSubmitted: (_) => go(),
              decoration: InputDecoration(
                hintText: 'Пароль',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => hide = !hide),
                  icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
            ),
            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 4),
                child: Text(error, style: TextStyle(color: p.bad, fontWeight: FontWeight.w600)),
              ),
            const SizedBox(height: 18),
            BigButton('Войти', key: const Key('enter'), onTap: go),
            const SizedBox(height: 18),
            CardBox(
              color: p.tint,
              child: Row(children: [
                Icon(Icons.info_outline_rounded, color: p.accentDark),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Демо-вход', style: TextStyle(fontWeight: FontWeight.w800, color: p.accentDark)),
                    const SizedBox(height: 2),
                    Text(
                      role == Role.admin ? 'admin / admin' : '$demoBuyerLogin / $demoBuyerPass',
                      style: TextStyle(color: p.ink),
                    ),
                  ]),
                ),
                TextButton(onPressed: fillDemo, child: Text('Подставить', style: TextStyle(color: p.accentDark, fontWeight: FontWeight.w700))),
              ]),
            ),
            const SizedBox(height: 10),
            Text('Работает без интернета. Все данные хранятся только на этом телефоне.',
                textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}
