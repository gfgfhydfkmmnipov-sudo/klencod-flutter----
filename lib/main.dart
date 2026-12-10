import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qureo Solver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF6366F1),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: const LoginScreen(),
    );
  }
}

// ==========================================
// 1. شاشة تسجيل الدخول
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;
  String _error = '';

  Future<void> _login() async {
    setState(() { _isLoading = true; _error = ''; });
    
    try {
      // ⚠️ ملاحظة هامة: التطبيق ده بيعمل محاكاة للدخول 
      // عشان يحل بجد، لازم السيرفر البايثون (app.py) يكون شغال
      await Future.delayed(const Duration(seconds: 2)); 
      
      if (_idController.text.isNotEmpty && _passController.text.isNotEmpty) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (context) => SubjectScreen(name: _idController.text),
        ));
      } else {
        setState(() { _error = 'أدخل البيانات كاملة'; });
      }
    } catch (e) {
      setState(() { _error = e.toString(); });
    }
    
    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('الحل التلقائي', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
              const SizedBox(height: 30),
              if (_error.isNotEmpty) Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(_error, style: const TextStyle(color: Colors.red)),
              ),
              TextField(
                controller: _idController,
                decoration: const InputDecoration(labelText: 'رقم الطالب', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading ? const CircularProgressIndicator() : const Text('تسجيل الدخول'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. شاشة اختيار المواد
// ==========================================
class SubjectScreen extends StatelessWidget {
  final String name;
  const SubjectScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر المادة'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مرحباً، $name', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            _buildSubjectBtn(context, 'JavaScript', '⚡', Colors.amber),
            const SizedBox(height: 10),
            _buildSubjectBtn(context, 'Python', '🐍', Colors.green),
            const SizedBox(height: 10),
            _buildSubjectBtn(context, 'Financial Literacy', '💰', Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectBtn(BuildContext context, String subject, String icon, Color color) {
    return ListTile(
      tileColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Text(icon, style: const TextStyle(fontSize: 24)),
      title: Text(subject, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (context) => ProgressScreen(subject: subject),
        ));
      },
    );
  }
}

// ==========================================
// 3. شاشة شريط التقدم (محاكاة الحل)
// ==========================================
class ProgressScreen extends StatefulWidget {
  final String subject;
  const ProgressScreen({super.key, required this.subject});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  double _progress = 0.0;
  String _status = 'جارٍ التجهيز...';
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    _startSolving();
  }

  void _startSolving() async {
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() {
        _progress = i / 10;
        if (i < 4) _status = 'قراءة المحاضرات...';
        else if (i < 8) _status = 'حل الاختبارات...';
        else _status = 'التأكد من النتائج...';
      });
    }
    
    if (mounted) {
      setState(() {
        _status = '✅ اكتملت العملية بنجاح!';
        _isDone = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject)),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LinearProgressIndicator(
              value: _progress,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 20),
            Text('${(_progress * 100).toInt()}%', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(_status, style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 40),
            if (_isDone)
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('رجوع'),
              )
          ],
        ),
      ),
    );
  }
}