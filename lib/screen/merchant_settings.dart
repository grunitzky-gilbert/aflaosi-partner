import 'package:partners/authenticationFiles/login.dart';
import 'package:partners/service/api_calls.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Widgets/custom_snackbar.dart';
import '../theme/palette.dart';
import 'package:partners/screen/deleteAccount.dart';

class ProfileSettingsScreen extends StatefulWidget {
  final Map<String, dynamic> agent;
  const ProfileSettingsScreen({Key? key, required this.agent})
    : super(key: key);

  @override
  _ProfileSettingsScreenState createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  // Use widget.agent directly to avoid redundancy
  Widget? _currentScreen;
  String _currentTitle = "PERSONAL DETAILS";
  call_api api = call_api();

  @override
  void initState() {
    super.initState();
    // Default screen
    _currentScreen = PersonalDetails(agent: widget.agent);
  }

  void _updateScreen(Widget newScreen, String title) {
    setState(() {
      _currentScreen = newScreen;
      _currentTitle = title;
    });
    Navigator.pop(context); // Close drawer
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
         backgroundColor: const Color(0xFFF8F9FA),
   
      appBar: AppBar(
        elevation:0,
        backgroundColor:Colors.transparent,
        title: Text(
          _currentTitle,
          style: const TextStyle(color: Colors.black, fontSize: 16),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      // --- THE DRAWER ---
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.deepPurple),
              accountName: Text(widget.agent['fName'] ?? "Aflaosi Partner"),
              accountEmail: Text(widget.agent['agentEmail'] ?? ""),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: widget.agent['agentPicture'] != null
                    ? MemoryImage(
                        api.convertBufferToUint8List(
                          widget.agent['agentPicture'],
                        ),
                      )
                    : null, // Shows backgroundColor if null
                child: widget.agent['agentPicture'] == null
                    ? Icon(
                        Icons.person,
                        color: Color(0xFF673AB7),
                      ) // Fallback icon
                    : null,
              ),
            ),
            _drawerTile(
              Icons.person,
              "Personal Details",
              () => _updateScreen(
                PersonalDetails(agent: widget.agent),
                "PERSONAL DETAILS",
              ),
            ),

            _drawerTile(
              Icons.share,
              "Invite Friends",
              () => _updateScreen(InviteFriends(), "INVITE FRIENDS"),
            ),
            const Spacer(),
            const Divider(),
            _drawerTile(Icons.logout, "Sign Out", _handleLogout),
            _drawerTile(
              Icons.delete_forever,
              "Delete Account",
              _handleDeleteAccount,
              color: Colors.red,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width > 800 ? size.width * 0.2 : 20,
            vertical: 20,
          ),
          child: _currentScreen,
        ),
      ),
    );
  }

  Widget _drawerTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color color = Colors.deepPurple,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("agent");
    Get.offAll(() => const LoginScreen());
  }

  Future<void> _handleDeleteAccount() async {
    // Re-use your API delete logic here
    customSnackBar("Notice", "Account deletion requested", Palette.success);
    Get.offAll(() => const deleteAccount());
  }
}

// --- SUB-WIDGET: PERSONAL DETAILS ---
class PersonalDetails extends StatelessWidget {
  final Map<String, dynamic> agent;
  PersonalDetails({required this.agent});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: Colors.deepPurple,
          child: Icon(Icons.person, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 30),
        TextFormField(
          initialValue: agent['fName'],
          decoration: const InputDecoration(
            labelText: "Full Name",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () {
              customSnackBar(
                "Notice",
                "Name can not be change now",
                Palette.success,
              );
            },
            child: const Text(
              "UPDATE PROFILE",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

// --- SUB-WIDGET: INVITE FRIENDS ---
class InviteFriends extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const playStoreUrl =
        'https://play.google.com/store/apps/details?id=com.aflaosi.partners';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.card_giftcard, size: 80, color: Colors.deepPurple),
        const SizedBox(height: 20),
        const Text(
          "Invite friends and earn rewards!",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () =>
              Share.share("Join me on Aflaosi Partners! $playStoreUrl"),
          icon: const Icon(Icons.share, color: Colors.white),
          label: const Text(
            "SHARE LINK",
            style: TextStyle(color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
        ),
      ],
    );
  }
}
