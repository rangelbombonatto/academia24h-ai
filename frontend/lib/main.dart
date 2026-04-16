import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const apiBaseUrl = 'http://localhost:8000';

void main() {
  runApp(GymApp());
}

class GymApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Academia 24h',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.deepPurple)
            .copyWith(secondary: Colors.deepOrangeAccent),
      ),
      home: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _submitLogin() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await http.post(
      Uri.parse('$apiBaseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': _emailController.text,
        'password': _passwordController.text,
      }),
    );

    setState(() {
      _isLoading = false;
    });

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final user = User.fromJson(body['user']);
      final token = body['token'];
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => user.role == 'admin'
              ? AdminScreen(user: user, token: token)
              : HomeScreen(user: user, token: token),
        ),
      );
      return;
    }

    setState(() {
      final body = jsonDecode(response.body);
      _error = body['detail'] ?? 'Erro ao autenticar';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomPaint(
            painter: GymBackgroundPainter(),
            size: Size.infinite,
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Academia 24h', style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      Text('Acesse seu plano, agende horários e gerencie a academia.', textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(labelText: 'E-mail'),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(labelText: 'Senha'),
                        obscureText: true,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        Text(_error!, style: TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _submitLogin,
                        child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Entrar'),
                      ),
                      const SizedBox(height: 12),
                      Text('Use senha exemplo: senha123', style: TextStyle(color: Colors.grey[700])),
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

class HomeScreen extends StatefulWidget {
  final User user;
  final String token;

  HomeScreen({required this.user, required this.token});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  String? _error;
  List<Activity> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(Uri.parse('$apiBaseUrl/activities'));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as List;
        _activities = body.map((item) => Activity.fromJson(item)).toList();
      } else {
        _error = 'Não foi possível carregar atividades';
      }
    } catch (e) {
      _error = 'Erro de conexão com a API';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _openBooking(Activity activity) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingScreen(user: widget.user, activity: activity),
      ),
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bem-vindo, ${widget.user.name}'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: 'Deslogar',
            onPressed: _logout,
          ),
        ],
      ),
      body: Stack(
        children: [
          CustomPaint(painter: GymBackgroundPainter(), size: Size.infinite),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Colors.white.withOpacity(0.85),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Seu plano', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(widget.user.plan ?? 'Nenhum plano selecionado'),
                        const SizedBox(height: 12),
                        Text('Faturamento', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(widget.user.billing != null ? 'Nome: ${widget.user.billing!.invoiceName}' : 'Sem informações de faturamento'),
                        if (widget.user.billing != null) ...[
                          Text('E-mail: ${widget.user.billing!.invoiceEmail}'),
                          Text('Status: ${widget.user.billing!.status}'),
                          Text('Vencimento: dia ${widget.user.billing!.dueDay}'),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Atividades disponíveis', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Expanded(
                  child: _isLoading
                      ? Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(child: Text(_error!))
                          : ListView.builder(
                              itemCount: _activities.length,
                              itemBuilder: (_, index) {
                                final activity = _activities[index];
                                return ActivityCard(activity: activity, onBook: _openBooking);
                              },
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminScreen extends StatefulWidget {
  final User user;
  final String token;

  AdminScreen({required this.user, required this.token});

  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _isLoading = true;
  String? _error;
  List<User> _users = [];
  List<Activity> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final usersResponse = await http.get(
        Uri.parse('$apiBaseUrl/users'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      final activitiesResponse = await http.get(Uri.parse('$apiBaseUrl/activities'));

      if (usersResponse.statusCode == 200 && activitiesResponse.statusCode == 200) {
        final usersBody = jsonDecode(usersResponse.body) as List;
        final activitiesBody = jsonDecode(activitiesResponse.body) as List;
        _users = usersBody.map((item) => User.fromJson(item)).toList();
        _activities = activitiesBody.map((item) => Activity.fromJson(item)).toList();
      } else {
        _error = 'Erro ao carregar dados de administração';
      }
    } catch (e) {
      _error = 'Falha ao conectar com a API';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showAddUserDialog() async {
    final _nameController = TextEditingController();
    final _emailController = TextEditingController();
    final _passwordController = TextEditingController(text: 'senha123');
    final _planController = TextEditingController();
    final _invoiceNameController = TextEditingController();
    final _invoiceEmailController = TextEditingController();
    String role = 'user';

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Cadastrar usuário'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Nome')),
                TextField(controller: _emailController, decoration: InputDecoration(labelText: 'E-mail')),
                TextField(controller: _passwordController, decoration: InputDecoration(labelText: 'Senha')),
                DropdownButtonFormField<String>(
                  value: role,
                  items: [
                    DropdownMenuItem(value: 'user', child: Text('Usuário')),
                    DropdownMenuItem(value: 'admin', child: Text('Administrador')),
                  ],
                  onChanged: (value) => role = value ?? 'user',
                  decoration: InputDecoration(labelText: 'Perfil'),
                ),
                TextField(controller: _planController, decoration: InputDecoration(labelText: 'Plano')),
                TextField(controller: _invoiceNameController, decoration: InputDecoration(labelText: 'Nome para faturamento')),
                TextField(controller: _invoiceEmailController, decoration: InputDecoration(labelText: 'E-mail de faturamento')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final newUser = {
                  'name': _nameController.text,
                  'email': _emailController.text,
                  'password': _passwordController.text,
                  'role': role,
                  'plan': _planController.text.isEmpty ? null : _planController.text,
                  'billing': _invoiceEmailController.text.isEmpty
                      ? null
                      : {
                          'plan': _planController.text.isEmpty ? 'Sem plano' : _planController.text,
                          'invoice_name': _invoiceNameController.text,
                          'invoice_email': _invoiceEmailController.text,
                          'status': 'Ativo',
                          'due_day': 5,
                        },
                };
                final response = await http.post(
                  Uri.parse('$apiBaseUrl/users'),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer ${widget.token}'
                  },
                  body: jsonEncode(newUser),
                );
                if (response.statusCode == 200) {
                  Navigator.pop(context);
                  await _loadData();
                } else {
                  final body = jsonDecode(response.body);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(body['detail'] ?? 'Erro ao criar usuário')));
                }
              },
              child: Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddActivityDialog() async {
    final _nameController = TextEditingController();
    final _descriptionController = TextEditingController();
    final _durationController = TextEditingController();
    final _scheduleController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Cadastrar atividade'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Nome da atividade')),
                TextField(controller: _descriptionController, decoration: InputDecoration(labelText: 'Descrição')),
                TextField(controller: _durationController, decoration: InputDecoration(labelText: 'Duração (minutos)'), keyboardType: TextInputType.number),
                TextField(controller: _scheduleController, decoration: InputDecoration(labelText: 'Horários (vírgula separado, ex: 06:00,08:00)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final schedule = _scheduleController.text.split(',').map((time) => time.trim()).where((time) => time.isNotEmpty).toList();
                final response = await http.post(
                  Uri.parse('$apiBaseUrl/activities'),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer ${widget.token}'
                  },
                  body: jsonEncode({
                    'name': _nameController.text,
                    'description': _descriptionController.text,
                    'duration_minutes': int.tryParse(_durationController.text) ?? 45,
                    'schedule': schedule,
                  }),
                );
                if (response.statusCode == 200) {
                  Navigator.pop(context);
                  await _loadData();
                } else {
                  final body = jsonDecode(response.body);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(body['detail'] ?? 'Erro ao criar atividade')));
                }
              },
              child: Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (tabContext) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Administração'),
              bottom: TabBar(tabs: [Tab(text: 'Usuários'), Tab(text: 'Atividades')]),
              actions: [
                IconButton(
                  icon: Icon(Icons.logout),
                  tooltip: 'Deslogar',
                  onPressed: _logout,
                ),
              ],
            ),
            body: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!))
                    : TabBarView(
                        children: [
                          _buildUserTab(),
                          _buildActivityTab(),
                        ],
                      ),
            floatingActionButton: FloatingActionButton(
              onPressed: () async {
                final tabIndex = DefaultTabController.of(tabContext)!.index;
                if (tabIndex == 0) {
                  await _showAddUserDialog();
                } else {
                  await _showAddActivityDialog();
                }
              },
              child: Icon(Icons.add),
              tooltip: 'Adicionar registro',
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _users.length,
      itemBuilder: (_, index) {
        final user = _users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('E-mail: ${user.email}'),
                Text('Perfil: ${user.role}'),
                Text('Plano: ${user.plan ?? 'Nenhum'}'),
                if (user.billing != null) ...[
                  Text('Faturamento: ${user.billing!.invoiceEmail}'),
                  Text('Status: ${user.billing!.status}'),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _activities.length,
      itemBuilder: (_, index) {
        final activity = _activities[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(activity.description),
                const SizedBox(height: 6),
                Text('Duração: ${activity.durationMinutes} min'),
                const SizedBox(height: 6),
                Text('Horários: ${activity.schedule.join(', ')}'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class BookingScreen extends StatefulWidget {
  final User user;
  final Activity activity;

  BookingScreen({required this.user, required this.activity});

  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String? _selectedTime;
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;
  String? _status;

  Future<void> _submitBooking() async {
    if (_selectedTime == null) {
      setState(() {
        _status = 'Selecione um horário antes de agendar.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _status = null;
    });

    final response = await http.post(
      Uri.parse('$apiBaseUrl/bookings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': widget.user.id,
        'activity_id': widget.activity.id,
        'date': _selectedDate.toIso8601String().split('T').first,
        'time': _selectedTime,
      }),
    );

    setState(() {
      _isSubmitting = false;
    });

    if (response.statusCode == 200) {
      setState(() {
        _status = 'Agendamento confirmado com sucesso!';
      });
      return;
    }

    final body = jsonDecode(response.body);
    setState(() {
      _status = body['detail'] ?? 'Erro ao agendar';
    });
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Agendar ${widget.activity.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.activity.description, style: TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _chooseDate,
              child: Text('Data: ${_selectedDate.toLocal().toString().split(' ')[0]}'),
            ),
            const SizedBox(height: 16),
            Text('Escolha um horário:', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: widget.activity.schedule.map((time) {
                final isSelected = time == _selectedTime;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedTime = time),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitBooking,
              child: _isSubmitting ? CircularProgressIndicator(color: Colors.white) : Text('Agendar horário'),
            ),
            if (_status != null) ...[
              const SizedBox(height: 16),
              Text(_status!, style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
    );
  }
}

class ActivityCard extends StatelessWidget {
  final Activity activity;
  final void Function(Activity) onBook;

  ActivityCard({required this.activity, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(activity.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(activity.description),
            const SizedBox(height: 12),
            Text('Duração: ${activity.durationMinutes} min'),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: () => onBook(activity), child: Text('Agendar')),
          ],
        ),
      ),
    );
  }
}

class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? plan;
  final Billing? billing;

  User({required this.id, required this.name, required this.email, required this.role, this.plan, this.billing});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'] ?? 'user',
      plan: json['plan'],
      billing: json['billing'] != null ? Billing.fromJson(json['billing']) : null,
    );
  }
}

class Billing {
  final String plan;
  final String invoiceName;
  final String invoiceEmail;
  final String status;
  final int dueDay;

  Billing({required this.plan, required this.invoiceName, required this.invoiceEmail, required this.status, required this.dueDay});

  factory Billing.fromJson(Map<String, dynamic> json) {
    return Billing(
      plan: json['plan'],
      invoiceName: json['invoice_name'],
      invoiceEmail: json['invoice_email'],
      status: json['status'],
      dueDay: json['due_day'],
    );
  }
}

class Activity {
  final int id;
  final String name;
  final String description;
  final int durationMinutes;
  final List<String> schedule;

  Activity({required this.id, required this.name, required this.description, required this.durationMinutes, required this.schedule});

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      durationMinutes: json['duration_minutes'],
      schedule: List<String>.from(json['schedule']),
    );
  }
}

class GymBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradient = LinearGradient(
      colors: [Color(0xFF341F97), Color(0xFF5B2A86), Color(0xFFEC407A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    final circlePaint = Paint()..color = Colors.white.withOpacity(0.1);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.2), 120, circlePaint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.15), 90, circlePaint);
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.75), 140, circlePaint);

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.52), linePaint);
    canvas.drawLine(Offset(0, size.height * 0.6), Offset(size.width, size.height * 0.62), linePaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
