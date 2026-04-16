import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'database_helper.dart';
import 'notification_service.dart';
import 'date_utils.dart';
import 'package:url_launcher/url_launcher.dart';
import 'settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await NotificationService.init();
  } catch (e) {
    print('❌ NotificationService init failed: $e');
  }
  runApp(const BirthdayApp());
}

class BirthdayApp extends StatelessWidget {
  const BirthdayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFB347),
          secondary: Color(0xFFFF6B9D),
          surface: Color(0xFF1A1A1A),
        ),
        fontFamily: 'Georgia',
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController birthdayController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  List<Map<String, dynamic>> birthdayList = [];
  bool _formExpanded = false;
  late AnimationController _formAnimController;
  late Animation<double> _formAnim;

  @override
  void initState() {
    super.initState();
    _formAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _formAnim = CurvedAnimation(
      parent: _formAnimController,
      curve: Curves.easeInOut,
    );
    loadBirthdays();
  }

  @override
  void dispose() {
    _formAnimController.dispose();
    super.dispose();
  }

  Future<void> openWhatsApp(String phone, String message) async {
    String cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (!cleaned.startsWith('+')) {
      cleaned = '+91$cleaned';
    }
    final String encoded = Uri.encodeComponent(message.isNotEmpty
        ? message
        : "Hey! Wishing you a very Happy Birthday! 🎂🎉");
    final Uri whatsappUri = Uri.parse("https://wa.me/$cleaned?text=$encoded");
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("WhatsApp not found on this device"),
            backgroundColor: Color(0xFF333333),
          ),
        );
      }
    }
  }

  void _toggleForm() {
    setState(() => _formExpanded = !_formExpanded);
    if (_formExpanded) {
      _formAnimController.forward();
    } else {
      _formAnimController.reverse();
    }
  }

  int daysUntilBirthday(String date) => getDaysUntilBirthday(date);

  String daysLabel(int days) {
    if (days == 0) return "🎉 TODAY!";
    if (days == 1) return "Tomorrow!";
    return "$days days";
  }

  Color daysColor(int days) {
    if (days == 0) return const Color(0xFFFF6B9D);
    if (days <= 7) return const Color(0xFFFFB347);
    if (days <= 30) return const Color(0xFF7DD9FF);
    return const Color(0xFF888888);
  }

  int calculateTurningAge(String date) {
    final parts = date.split('/');
    int birthYear = int.parse(parts[2]);
    return DateTime.now().year - birthYear;
  }

  DateTime getNextBirthday(String date) => getNextBirthdayDate(date);

  Future<void> loadBirthdays() async {
    try {
      final data = await DatabaseHelper.instance.getAllBirthdays();
      final sorted = List<Map<String, dynamic>>.from(data);
      sorted.sort((a, b) => getNextBirthday(a['birthday'])
          .compareTo(getNextBirthday(b['birthday'])));
      setState(() => birthdayList = sorted);
    } catch (e) {
      print('❌ loadBirthdays failed: $e');
    }
  }

  Future<void> saveBirthday() async {
    if (nameController.text.isEmpty || birthdayController.text.isEmpty) return;
    try {
      final int id = await DatabaseHelper.instance.insertBirthday({
        'name': nameController.text,
        'phone': phoneController.text,
        'birthday': birthdayController.text,
        'message': messageController.text,
      });
      try {
        await NotificationService.scheduleAllNotificationsForContact(
          id: id,
          name: nameController.text,
          date: birthdayController.text,
          customMessage: messageController.text,
        );
      } catch (e) {
        print('❌ Notification scheduling failed: $e');
      }
      await loadBirthdays();
      nameController.clear();
      phoneController.clear();
      birthdayController.clear();
      messageController.clear();
      _toggleForm();
      HapticFeedback.lightImpact();
    } catch (e) {
      print('❌ Save failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving: $e"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void showEditDialog(Map<String, dynamic> item) {
    final editName = TextEditingController(text: item['name']);
    final editPhone = TextEditingController(text: item['phone']);
    final editBirthday = TextEditingController(text: item['birthday']);
    final editMessage = TextEditingController(text: item['message']);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Edit Birthday",
                  style: TextStyle(
                    color: Color(0xFFFFB347),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(editName, "Name", Icons.person_outline),
                const SizedBox(height: 12),
                _buildTextField(editPhone, "Phone", Icons.phone_outlined),
                const SizedBox(height: 12),
                _buildDateField(editBirthday, context),
                const SizedBox(height: 12),
                _buildTextField(editMessage, "Custom Message", Icons.message_outlined),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel",
                          style: TextStyle(color: Color(0xFF888888))),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB347),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      onPressed: () async {
                        try {
                          await DatabaseHelper.instance.updateBirthday(item['id'], {
                            'name': editName.text,
                            'phone': editPhone.text,
                            'birthday': editBirthday.text,
                            'message': editMessage.text,
                          });
                          await NotificationService.cancelNotificationsForContact(item['id']);
                          await NotificationService.scheduleAllNotificationsForContact(
                            id: item['id'],
                            name: editName.text,
                            date: editBirthday.text,
                            customMessage: editMessage.text,
                          );
                          Navigator.pop(context);
                          await loadBirthdays();
                        } catch (e) {
                          print('❌ Edit save failed: $e');
                        }
                      },
                      child: const Text("Save"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF888888)),
        prefixIcon: Icon(icon, color: const Color(0xFFFFB347), size: 20),
        filled: true,
        fillColor: const Color(0xFF242424),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFFB347), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDateField(TextEditingController controller, BuildContext ctx) {
    return TextField(
      controller: controller,
      readOnly: true,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: "Birthday",
        labelStyle: const TextStyle(color: Color(0xFF888888)),
        prefixIcon: const Icon(Icons.cake_outlined, color: Color(0xFFFF6B9D), size: 20),
        filled: true,
        fillColor: const Color(0xFF242424),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFFB347), width: 1.5),
        ),
      ),
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: ctx,
          initialDate: DateTime(2000),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          builder: (context, child) => Theme(
            data: ThemeData.dark().copyWith(
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFFFFB347),
                surface: Color(0xFF1A1A1A),
              ),
            ),
            child: child!,
          ),
        );
        if (pickedDate != null) {
          controller.text =
              "${pickedDate.day.toString().padLeft(2, '0')}/"
              "${pickedDate.month.toString().padLeft(2, '0')}/"
              "${pickedDate.year}";
        }
      },
    );
  }

  Widget _buildBirthdayCard(Map<String, dynamic> item) {
    int age = calculateTurningAge(item['birthday']);
    int days = daysUntilBirthday(item['birthday']);
    Color accent = daysColor(days);
    String label = daysLabel(days);

    return Dismissible(
      key: Key(item['id'].toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFF4444),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 26),
      ),
      onDismissed: (direction) async {
        await NotificationService.cancelNotificationsForContact(item['id']);
        await DatabaseHelper.instance.deleteBirthday(item['id']);
        await loadBirthdays();
      },
      child: GestureDetector(
        onTap: () => showEditDialog(item),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: days == 0
                  ? const Color(0xFFFF6B9D)
                  : days <= 7
                      ? const Color(0xFFFFB347).withOpacity(0.5)
                      : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [accent.withOpacity(0.8), accent.withOpacity(0.3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      item['name'][0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "🎂 Turning $age  •  📅 ${item['birthday']}",
                        style: const TextStyle(color: Color(0xFF888888), fontSize: 12),
                      ),
                      if (item['phone'] != null && item['phone'].toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            "📞 ${item['phone']}",
                            style: const TextStyle(color: Color(0xFF666666), fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => openWhatsApp(item['phone'] ?? '', item['message'] ?? ''),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF25D366).withOpacity(0.4), width: 1),
                    ),
                    child: const Icon(Icons.chat, color: Color(0xFF25D366), size: 18),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withOpacity(0.4), width: 1),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Birthday",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Color(0xFFFFB347), Color(0xFFFF6B9D)],
                              ).createShader(bounds),
                              child: const Text(
                                "Reminder 🎂",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1A1A),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFF2A2A2A)),
                              ),
                              child: Text(
                                "${birthdayList.length} saved",
                                style: const TextStyle(color: Color(0xFF888888), fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SettingsScreen()),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1A),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF2A2A2A)),
                                ),
                                child: const Icon(
                                  Icons.settings_outlined,
                                  color: Color(0xFF888888),
                                  size: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    GestureDetector(
                      onTap: _toggleForm,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: _formExpanded
                              ? null
                              : const LinearGradient(
                                  colors: [Color(0xFFFFB347), Color(0xFFFF6B9D)],
                                ),
                          color: _formExpanded ? const Color(0xFF1A1A1A) : null,
                          borderRadius: BorderRadius.circular(16),
                          border: _formExpanded
                              ? Border.all(color: const Color(0xFF2A2A2A))
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _formExpanded ? Icons.close : Icons.add,
                              color: _formExpanded ? const Color(0xFF888888) : Colors.black,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formExpanded ? "Cancel" : "Add Birthday",
                              style: TextStyle(
                                color: _formExpanded ? const Color(0xFF888888) : Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizeTransition(
                      sizeFactor: _formAnim,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF2A2A2A)),
                        ),
                        child: Column(
                          children: [
                            _buildTextField(nameController, "Name", Icons.person_outline),
                            const SizedBox(height: 12),
                            _buildTextField(phoneController, "Phone Number", Icons.phone_outlined),
                            const SizedBox(height: 12),
                            _buildDateField(birthdayController, context),
                            const SizedBox(height: 12),
                            _buildTextField(messageController, "Custom Message (optional)", Icons.message_outlined),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFB347),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: saveBirthday,
                                child: const Text(
                                  "Save Birthday",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    if (birthdayList.isNotEmpty)
                      const Text(
                        "Upcoming",
                        style: TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 13,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            if (birthdayList.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("🎂", style: TextStyle(fontSize: 48)),
                      SizedBox(height: 12),
                      Text(
                        "No birthdays saved yet",
                        style: TextStyle(color: Color(0xFF555555), fontSize: 16),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Tap 'Add Birthday' to get started",
                        style: TextStyle(color: Color(0xFF444444), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildBirthdayCard(birthdayList[index]),
                    childCount: birthdayList.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}