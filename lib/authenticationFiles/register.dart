import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:partners/authenticationFiles/login.dart';
import 'package:partners/screen/AflaosiPaymentScreen.dart';
import 'package:partners/screen/home.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/widgets/cartAnnes.dart';
import 'package:partners/widgets/custom_button.dart';
import 'package:partners/widgets/loading_view.dart';
import '../Widgets/custom_snackbar.dart';
import '../theme/palette.dart';

class RegisterScreen extends StatefulWidget {
  static const String routeName = '/RegisterScreen';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => RegisterScreen(),
    );
  }

  RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  bool loading = false;
  bool _obscurePassword = true;
  bool _isLoading = true;

  final TextEditingController _countryCodeController = TextEditingController();
  final TextEditingController user_phone_number = TextEditingController();
  final TextEditingController _userName = TextEditingController();
  final TextEditingController user_country = TextEditingController();
  final TextEditingController user_city = TextEditingController();
  final TextEditingController user_email = TextEditingController();
  final TextEditingController user_password = TextEditingController();

  XFile? userImage;
  Uint8List? userImage1;
  final ImagePicker _picker = ImagePicker();
  String downloadUrl2 = "";
  String generated_token = "";
  String fcmToken3 = "";
  String _selectedCountry = "Ghana";

  final Map<String, String> countryCallingCodes = {
    'Afghanistan': '+93',
    'Albania': '+355',
    'Algeria': '+213',
    'Andorra': '+376',
    'Angola': '+244',
    'Antigua and Barbuda': '+1-268',
    'Argentina': '+54',
    'Armenia': '+374',
    'Australia': '+61',
    'Austria': '+43',
    'Azerbaijan': '+994',
    'Bahamas': '+1-242',
    'Bahrain': '+973',
    'Bangladesh': '+880',
    'Barbados': '+1-246',
    'Belarus': '+375',
    'Belgium': '+32',
    'Belize': '+501',
    'Benin': '+229',
    'Bhutan': '+975',
    'Bolivia': '+591',
    'Bosnia and Herzegovina': '+387',
    'Botswana': '+267',
    'Brazil': '+55',
    'Brunei': '+673',
    'Bulgaria': '+359',
    'Burkina Faso': '+226',
    'Burundi': '+257',
    'Cabo Verde': '+238',
    'Cambodia': '+855',
    'Cameroon': '+237',
    'Canada': '+1',
    'Central African Republic': '+236',
    'Chad': '+235',
    'Chile': '+56',
    'China': '+86',
    'Colombia': '+57',
    'Comoros': '+269',
    'Congo (Brazzaville)': '+242',
    'Congo (Kinshasa)': '+243',
    'Costa Rica': '+506',
    'Croatia': '+385',
    'Cuba': '+53',
    'Cyprus': '+357',
    'Czech Republic': '+420',
    'Denmark': '+45',
    'Djibouti': '+253',
    'Dominica': '+1-767',
    'Dominican Republic': '+1-809, +1-829, +1-849',
    'Ecuador': '+593',
    'Egypt': '+20',
    'El Salvador': '+503',
    'Equatorial Guinea': '+240',
    'Eritrea': '+291',
    'Estonia': '+372',
    'Eswatini': '+268',
    'Ethiopia': '+251',
    'Fiji': '+679',
    'Finland': '+358',
    'France': '+33',
    'Gabon': '+241',
    'Gambia': '+220',
    'Georgia': '+995',
    'Germany': '+49',
    'Ghana': '+233',
    'Greece': '+30',
    'Grenada': '+1-473',
    'Guatemala': '+502',
    'Guinea': '+224',
    'Guinea-Bissau': '+245',
    'Guyana': '+592',
    'Haiti': '+509',
    'Honduras': '+504',
    'Hungary': '+36',
    'Iceland': '+354',
    'India': '+91',
    'Indonesia': '+62',
    'Iran': '+98',
    'Iraq': '+964',
    'Ireland': '+353',
    'Israel': '+972',
    'Italy': '+39',
    'Jamaica': '+1-876',
    'Japan': '+81',
    'Jordan': '+962',
    'Kazakhstan': '+7',
    'Kenya': '+254',
    'Kiribati': '+686',
    'North Korea': '+850',
    'South Korea': '+82',
    'Kosovo': '+383',
    'Kuwait': '+965',
    'Kyrgyzstan': '+996',
    'Laos': '+856',
    'Latvia': '+371',
    'Lebanon': '+961',
    'Lesotho': '+266',
    'Liberia': '+231',
    'Libya': '+218',
    'Lithuania': '+370',
    'Luxembourg': '+352',
    'Macedonia (FYROM)': '+389',
    'Madagascar': '+261',
    'Malawi': '+265',
    'Malaysia': '+60',
    'Maldives': '+960',
    'Mali': '+223',
    'Malta': '+356',
    'Marshall Islands': '+692',
    'Mauritania': '+222',
    'Mauritius': '+230',
    'Mexico': '+52',
    'Micronesia': '+691',
    'Moldova': '+373',
    'Monaco': '+377',
    'Mongolia': '+976',
    'Montenegro': '+382',
    'Morocco': '+212',
    'Mozambique': '+258',
    'Myanmar (Burma)': '+95',
    'Namibia': '+264',
    'Nauru': '+674',
    'Nepal': '+977',
    'Netherlands': '+31',
    'New Zealand': '+64',
    'Nicaragua': '+505',
    'Niger': '+227',
    'Nigeria': '+234',
    'Norway': '+47',
    'Oman': '+968',
    'Pakistan': '+92',
    'Palau': '+680',
    'Panama': '+507',
    'Papua New Guinea': '+675',
    'Paraguay': '+595',
    'Peru': '+51',
    'Philippines': '+63',
    'Poland': '+48',
    'Portugal': '+351',
    'Qatar': '+974',
    'Romania': '+40',
    'Russia': '+7',
    'Rwanda': '+250',
    'Saint Kitts and Nevis': '+1-869',
    'Saint Lucia': '+1-758',
    'Saint Vincent and the Grenadines': '+1-784',
    'Samoa': '+685',
    'San Marino': '+378',
    'Sao Tome and Principe': '+239',
    'Saudi Arabia': '+966',
    'Senegal': '+221',
    'Serbia': '+381',
    'Seychelles': '+248',
    'Sierra Leone': '+232',
    'Singapore': '+65',
    'Slovakia': '+421',
    'Slovenia': '+386',
    'Solomon Islands': '+677',
    'Somalia': '+252',
    'South Africa': '+27',
    'South Sudan': '+211',
    'Spain': '+34',
    'Sri Lanka': '+94',
    'Sudan': '+249',
    'Suriname': '+597',
    'Sweden': '+46',
    'Switzerland': '+41',
    'Syria': '+963',
    'Tajikistan': '+992',
    'Tanzania': '+255',
    'Thailand': '+66',
    'Timor-Leste': '+670',
    'Togo': '+228',
    'Tonga': '+676',
    'Trinidad and Tobago': '+1-868',
    'Tunisia': '+216',
    'Turkey': '+90',
    'Turkmenistan': '+993',
    'Tuvalu': '+688',
    'Uganda': '+256',
    'Ukraine': '+380',
    'United Arab Emirates': '+971',
    'United Kingdom': '+44',
    'United States': '+1',
    'Uruguay': '+598',
    'Uzbekistan': '+998',
    'Vanuatu': '+678',
    'Vatican City': '+379',
    'Venezuela': '+58',
    'Vietnam': '+84',
    'Yemen': '+967',
    'Zambia': '+260',
    'Zimbabwe': '+263',
  };

  final List<String> _countries = [
    'Afghanistan',
    'Albania',
    'Algeria',
    'Andorra',
    'Angola',
    'Antigua and Barbuda',
    'Argentina',
    'Armenia',
    'Australia',
    'Austria',
    'Azerbaijan',
    'Bahamas',
    'Bahrain',
    'Bangladesh',
    'Barbados',
    'Belarus',
    'Belgium',
    'Belize',
    'Benin',
    'Bhutan',
    'Bolivia',
    'Bosnia and Herzegovina',
    'Botswana',
    'Brazil',
    'Brunei',
    'Bulgaria',
    'Burkina Faso',
    'Burundi',
    'Cabo Verde',
    'Cambodia',
    'Cameroon',
    'Canada',
    'Central African Republic',
    'Chad',
    'Chile',
    'China',
    'Colombia',
    'Comoros',
    'Congo (Brazzaville)',
    'Congo (Kinshasa)',
    'Costa Rica',
    'Croatia',
    'Cuba',
    'Cyprus',
    'Czech Republic',
    'Denmark',
    'Djibouti',
    'Dominica',
    'Dominican Republic',
    'Ecuador',
    'Egypt',
    'El Salvador',
    'Equatorial Guinea',
    'Eritrea',
    'Estonia',
    'Eswatini',
    'Ethiopia',
    'Fiji',
    'Finland',
    'France',
    'Gabon',
    'Gambia',
    'Georgia',
    'Germany',
    'Ghana',
    'Greece',
    'Grenada',
    'Guatemala',
    'Guinea',
    'Guinea-Bissau',
    'Guyana',
    'Haiti',
    'Honduras',
    'Hungary',
    'Iceland',
    'India',
    'Indonesia',
    'Iran',
    'Iraq',
    'Ireland',
    'Israel',
    'Italy',
    'Jamaica',
    'Japan',
    'Jordan',
    'Kazakhstan',
    'Kenya',
    'Kiribati',
    'North Korea',
    'South Korea',
    'Kosovo',
    'Kuwait',
    'Kyrgyzstan',
    'Laos',
    'Latvia',
    'Lebanon',
    'Lesotho',
    'Liberia',
    'Libya',
    'Lithuania',
    'Luxembourg',
    'Macedonia (FYROM)',
    'Madagascar',
    'Malawi',
    'Malaysia',
    'Maldives',
    'Mali',
    'Malta',
    'Marshall Islands',
    'Mauritania',
    'Mauritius',
    'Mexico',
    'Micronesia',
    'Moldova',
    'Monaco',
    'Mongolia',
    'Montenegro',
    'Morocco',
    'Mozambique',
    'Myanmar (Burma)',
    'Namibia',
    'Nauru',
    'Nepal',
    'Netherlands',
    'New Zealand',
    'Nicaragua',
    'Niger',
    'Nigeria',
    'Norway',
    'Oman',
    'Pakistan',
    'Palau',
    'Panama',
    'Papua New Guinea',
    'Paraguay',
    'Peru',
    'Philippines',
    'Poland',
    'Portugal',
    'Qatar',
    'Romania',
    'Russia',
    'Rwanda',
    'Saint Kitts and Nevis',
    'Saint Lucia',
    'Saint Vincent and the Grenadines',
    'Samoa',
    'San Marino',
    'Sao Tome and Principe',
    'Saudi Arabia',
    'Senegal',
    'Serbia',
    'Seychelles',
    'Sierra Leone',
    'Singapore',
    'Slovakia',
    'Slovenia',
    'Solomon Islands',
    'Somalia',
    'South Africa',
    'South Sudan',
    'Spain',
    'Sri Lanka',
    'Sudan',
    'Suriname',
    'Sweden',
    'Switzerland',
    'Syria',
    'Tajikistan',
    'Tanzania',
    'Thailand',
    'Timor-Leste',
    'Togo',
    'Tonga',
    'Trinidad and Tobago',
    'Tunisia',
    'Turkey',
    'Turkmenistan',
    'Tuvalu',
    'Uganda',
    'Ukraine',
    'United Arab Emirates',
    'United Kingdom',
    'United States',
    'Uruguay',
    'Uzbekistan',
    'Vanuatu',
    'Vatican City',
    'Venezuela',
    'Vietnam',
    'Yemen',
    'Zambia',
    'Zimbabwe',
  ];

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await getToken();
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> getToken() async {
    try {
      String? token;
      if (kIsWeb) {
        token = await FirebaseMessaging.instance.getToken(
          vapidKey:
              'BCtzWU1TLUkVYav1TG-DKmx6gzKKTOVQPZx02zG48EV_C8eT3ImzGmfOwaTzS69zHh9QskFSbM29ASnbhuCtfHQ',
        );
      } else {
        token = await FirebaseMessaging.instance.getToken();
      }

      if (token != null) {
        setState(() => fcmToken3 = token!);
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }
  }

  Future<void> _pickImage() async {
    userImage = await _picker.pickImage(source: ImageSource.gallery);
    if (userImage != null) {
      final bytes = await userImage!.readAsBytes();
      setState(() {
        userImage1 = bytes;
      });
    }
  }

  InputDecoration _buildInputDecoration({
    required String labelText,
    required IconData prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: labelText,
      prefixIcon: Icon(prefixIcon, color: Colors.deepPurple),
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "Create Account",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: kIsWeb ? size.width * 0.2 : 20.0,
              vertical: 24.0,
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Card(
                elevation: 4,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          "Get Started",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Fill in your details below to register",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Avatar Picker Widget
                        Center(
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 48,
                                backgroundColor: Colors.deepPurple.shade50,
                                backgroundImage: userImage1 != null
                                    ? MemoryImage(userImage1!)
                                    : null,
                                child: userImage1 == null
                                    ? Icon(
                                        Icons.person,
                                        size: 48,
                                        color: Colors.deepPurple.shade300,
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: InkWell(
                                  onTap: _pickImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(
                                      color: Colors.deepPurple,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Full Name
                        TextFormField(
                          controller: _userName,
                          keyboardType: TextInputType.name,
                          decoration: _buildInputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icons.person_outline,
                          ),
                          validator: (val) => val == null || val.isEmpty
                              ? 'Please enter your full name'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Country Dropdown
                        DropdownButtonFormField<String>(
                          value: _selectedCountry,
                          isExpanded: true,
                          decoration: _buildInputDecoration(
                            labelText: 'Country',
                            prefixIcon: Icons.public,
                          ),
                          items: _countries.map((country) {
                            return DropdownMenuItem(
                              value: country,
                              child: Text(
                                country,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            if (newValue != null) {
                              setState(() => _selectedCountry = newValue);
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Phone Number
                        TextFormField(
                          controller: user_phone_number,
                          keyboardType: TextInputType.phone,
                          decoration: _buildInputDecoration(
                            labelText: 'Phone Number',
                            prefixIcon: Icons.phone_outlined,
                            prefixText:
                                "${countryCallingCodes[_selectedCountry]} ",
                          ),
                          validator: (val) => val == null || val.isEmpty
                              ? 'Please enter phone number'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // City
                        TextFormField(
                          controller: user_city,
                          keyboardType: TextInputType.text,
                          decoration: _buildInputDecoration(
                            labelText: 'City',
                            prefixIcon: Icons.location_city_outlined,
                          ),
                          validator: (val) => val == null || val.isEmpty
                              ? 'Please enter city'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Email
                        TextFormField(
                          controller: user_email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _buildInputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icons.email_outlined,
                          ),
                          validator: (val) => val == null || val.isEmpty
                              ? 'Please enter email'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Password
                        TextFormField(
                          controller: user_password,
                          obscureText: _obscurePassword,
                          decoration: _buildInputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (val) => val == null || val.isEmpty
                              ? 'Please enter password'
                              : null,
                        ),
                        const SizedBox(height: 28),

                        // Submit Button
                        CartButtonAnn(
                          title: 'CREATE ACCOUNT',
                          press: () {
                            validate_details(
                              _userName.text,
                              user_phone_number.text,
                              _selectedCountry,
                              user_city.text,
                              user_email.text,
                              user_password.text,
                              userImage1,
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // Login Footer Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Already have an account? ",
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 14,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Get.to(() => LoginScreen()),
                              child: const Text(
                                "Log In",
                                style: TextStyle(
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Password validation logic preserved strictly
  bool validatePassword(String password) {
    if (password.length < 8) return false;
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return false;
    return true;
  }

  void validate_details(
    String? _userName,
    String? user_phone_number,
    String? user_country,
    String? user_city,
    String? user_email,
    String? user_password,
    Uint8List? user_photo,
  ) {
    if (_userName == null || _userName.isEmpty) {
      customSnackBar(
        "Empty field",
        "Your name must not be empty",
        Palette.error,
      );
      return;
    }
    if (user_phone_number == null || user_phone_number.isEmpty) {
      customSnackBar(
        "Empty field",
        "Your phone number must not be empty",
        Palette.error,
      );
      return;
    }
    if (user_country == null || user_country.isEmpty) {
      customSnackBar(
        "Empty field",
        "Your country must not be empty",
        Palette.error,
      );
      return;
    }
    if (user_city == null || user_city.isEmpty) {
      customSnackBar(
        "Empty field",
        "Your city must not be empty",
        Palette.error,
      );
      return;
    }
    if (user_email == null || user_email.isEmpty) {
      customSnackBar(
        "Empty field",
        "Your email must not be empty",
        Palette.error,
      );
      return;
    }
    if (user_password == null || user_password.isEmpty) {
      customSnackBar(
        "Empty field",
        "Password must not be empty",
        Palette.error,
      );
      return;
    }

    if (!validatePassword(user_password)) {
      customSnackBar(
        "Password Error",
        "Password must contain at least one uppercase letter, one lowercase letter, one digit, one special character and must be of length 8 and above",
        Palette.error,
      );
      return;
    }

    if (user_photo == null) {
      customSnackBar("Empty field", "Please upload your photo", Palette.error);
      return;
    }

    Register_vendor_to_merchant_hub(
      _userName,
      user_phone_number,
      user_country,
      user_city,
      user_email,
      user_password,
      user_photo,
    );
  }

  Future<void> Register_vendor_to_merchant_hub(
    String _userName,
    String user_phone_number,
    String user_country,
    String user_city,
    String user_email,
    String user_password,
    Uint8List user_photo,
  ) async {
    call_api callCenter = call_api();
    final prefs = await SharedPreferences.getInstance();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();;
      },
    );

    var user_id = Uuid().v4().toString().substring(0, 5);
    callCenter.getToken(user_id).then((valueT) {
      String user_authorization_code = valueT;
      callCenter
          .addAgent(
            _userName,
            user_id.toString().toLowerCase(),
            user_country,
            user_city,
            user_phone_number,
            user_photo,
            0.0,
            user_authorization_code,
            fcmToken3,
            user_email,
            user_password,
          )
          .then((value) {
            if (value['message'] == 'Account created successfully') {
              final Map<String, dynamic> userDe = {
                "fName": _userName,
                "agentPhoneNumber": user_phone_number,
                "agentCountry": user_country,
                "agentCity": user_city,
                "agentIP": "",
                "agentWallet": 0.0,
                "agentEmail": user_email,
                "agentPassword": user_password,
                "agentPicture": user_photo,
                "agentId": user_id,
                "agentAuthorization": user_authorization_code,
                "AgentToken": fcmToken3,
              };
              final usr_str_data = jsonEncode(userDe);
              prefs.setString("agent", usr_str_data);
              customSnackBar(
                "Account Created",
                value['message'],
                Palette.success,
              );
             if (Navigator.canPop(context)) Navigator.of(context).pop();

              Get.offAll(() => AflaosiPaymentScreen(agent: userDe));
            } else {
              customSnackBar(
                "Registration Error! ",
                value['message'],
                Palette.error,
              );
        if (Navigator.canPop(context)) Navigator.of(context).pop();
            }
          });
    });
  }
}
