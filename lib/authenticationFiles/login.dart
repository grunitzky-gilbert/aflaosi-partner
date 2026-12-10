import 'dart:convert';
import 'package:partners/authenticationFiles/register.dart';
import 'package:partners/screen/forgot_password.dart';
import 'package:partners/screen/home.dart';
import 'package:partners/service/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../Widgets/cartAnnes.dart';
import '../Widgets/custom_snackbar.dart';
import '../Widgets/loading_view.dart';
import '../theme/palette.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:partners/screen/AflaosiPaymentScreen.dart';

class LoginScreen extends StatefulWidget {
  static const String routeName = '/loginScreen';
  static Route route() {
    return MaterialPageRoute(
      settings: RouteSettings(name: routeName),
      builder: (_) => LoginScreen(),
    );
  }

  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreen();
}

class _LoginScreen extends State<LoginScreen> {
  final TextEditingController merchant_email = new TextEditingController();
  final TextEditingController merchant_password = new TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool loading = false;
  bool _obscurePassword = true;



  @override
  void initState() {
    getUser();
    super.initState();
  }

  @override
  void dispose() {
    merchant_email.dispose();
    merchant_password.dispose();
    super.dispose();
  }

  Future<void> verifyAndNavigateUser(
    BuildContext context,
    Map<String, dynamic> agent,
  ) async {
    // 1. Target your new backend configuration status route
    final url = Uri.parse(
      "https://aflaosi.com/api/paystack/check-status/${agent['agentId']}",
    );

    try {
      final res = await http.get(url);
      final data = json.decode(res.body);

      if (data['success'] == true) {
        bool hasPaymentSetup = data['hasPaymentMethod'];
        if (Navigator.canPop(context)) Navigator.of(context).pop();


        if (hasPaymentSetup) {
          // CASE A: Account is configured. Send them straight to the Dashboard Home.
          Get.offAll(() => HomeScreen(agent: agent));
        } else {
          // CASE B: Missing configuration profile. Redirect them to Setup.
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Please configure your payout wallet settings to continue.",
              ),
              backgroundColor: Colors.orange,
            ),
          );

          Get.offAll(() => AflaosiPaymentScreen(agent: agent));
        }
      } else {
                  if (Navigator.canPop(context)) Navigator.of(context).pop();

        _showErrorAlert(
          context,
          "Authentication verification layer rejected the request.",
        );
      }
    } catch (e) {
                if (Navigator.canPop(context)) Navigator.of(context).pop();

      _showErrorAlert(
        context,
        "Network exception. Check your server connection status.",
      );
    }
  }

  void _showErrorAlert(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  getUser() async {
    final prefs = await SharedPreferences.getInstance();
    call_api api = call_api();
    final jsonString = prefs.getString('agent');
    if (jsonString != null) {
      Map<String, dynamic> agent = jsonDecode(jsonString);
      if (agent != null) {
        
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
    
        final dData =await api.getAgent(
          agent['agentId'],
          agent['agentAuthorization'],
        );

        if(dData['message']=='Agent Retrieved'){
           Map<String, dynamic> busines = dData['data'];
          final usr_str_data = jsonEncode(busines);
          prefs.setString("agent", usr_str_data);
            verifyAndNavigateUser(context, busines);

        }else{
            verifyAndNavigateUser(context, agent);


        }
         customSnackBar(
          "Hi ${agent['fName']},",
          "Welcome back",
          Palette.success,
        );
      }
      //customSnackBar("Hi ${new_user.business_name},","Welcome back",Palette.success);
    }
  }

  void checkPlatformAndHandleRedirect(BuildContext context) async {
    // Show the dialog to Android users
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Open App'),
          content: Text(
            'Do you want to open the app or continue using the web version?',
          ),
          actions: <Widget>[
            TextButton(child: Text('Open App'), onPressed: () async {}),
            TextButton(
              child: Text('Continue on Web'),
              onPressed: () async {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final merchant_email_editField = TextFormField(
      autofocus: false,
      controller: merchant_email,
      keyboardType: TextInputType.emailAddress,
      /*validator: (){},*/
      //onSaved:(value){merchant_email.text=value!;},
      textInputAction: TextInputAction.next,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        return null;
      },

      decoration: InputDecoration(
        prefixIcon: Icon(Icons.email, color: Colors.deepPurple),
        labelText: 'Email',
        contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
        hintText: "Email",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(2)),
      ),
    );

    final merchant_password_editField = TextFormField(
      autofocus: false,
      controller: merchant_password,
      obscureText: true,
      onSaved: (value) {
        //merchant_password.text=value!;
      },
      textInputAction: TextInputAction.done,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        // You can add more email validation logic if needed.
        return null;
      },
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.vpn_key, color: Colors.deepPurple),
        labelText: 'Password',
        contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
        hintText: "Password",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(2)),
      ),
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
           padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                 Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      size: 36,
                      color: Colors.deepPurple,
                    ),
                  ),
                  SizedBox(height: 20),
                                    const Text(
                    "Welcome Back",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sign in to access your dashboard",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 36),
  TextFormField(
                    controller: merchant_email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!GetUtils.isEmail(value.trim())) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'name@business.com',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Colors.deepPurple,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.deepPurple,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                   // --- PASSWORD FIELD ---
                  TextFormField(
                    controller: merchant_password,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Colors.deepPurple,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.deepPurple,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                                   // --- FORGOT PASSWORD ---
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Get.to(() => ForgotPasswordPage()),
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- LOGIN BUTTON ---
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          sign_vendor_(
                            merchant_email.text.toString().trim(),
                            merchant_password.text.toString().trim(),
                          );
                        }
                      },
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- REGISTER LINK ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.to(() => RegisterScreen()),
                        child: const Text(
                          "Register",
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
               
                ]
                ,
              ),
            ),
          ),
        ),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  _showAlertDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  void loader(BuildContext context) async {
    setState(() {
      loading = true;
    });
    await _showAlertDialog(context);
    // Simulate authentication
    await Future.delayed(Duration(seconds: 20));
    setState(() {
      loading = false;
    });
  }

  sign_vendor_(String email, String pass) async {
    final prefs = await SharedPreferences.getInstance();
    call_api call_center = new call_api();
    // Show loader dialog

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
    try {
      final value = await call_center.agentSigin(pass, email);
      if (value['message'] == 'Login successful!') {
        Map<String, dynamic> busines = value['data'];
        final usr_str_data = jsonEncode(busines);
        prefs.setString("agent", usr_str_data);
        customSnackBar(
          "Hi ${busines['fName']},",
          "Welcome back",
          Palette.success,
        );

        verifyAndNavigateUser(context, busines);
      } else {
          if (Navigator.canPop(context)) Navigator.of(context).pop();

        customSnackBar("LogIn Error", value['message'], Palette.error);
      }
    } catch (e) {
          if (Navigator.canPop(context)) Navigator.of(context).pop();
      customSnackBar("Error", e.toString(), Palette.error);
    }
  }
}
