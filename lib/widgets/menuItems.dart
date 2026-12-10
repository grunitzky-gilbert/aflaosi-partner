import "package:flutter/material.dart";
import "package:get/get.dart";
import "package:partners/screen/aboutUs.dart";
import 'package:url_launcher/url_launcher.dart';

class MenuItems extends StatelessWidget {
  const MenuItems({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Make Money
        _buildMenuItem(
          icon: Icons.monetization_on,
          text: 'SHOP',
          onTap: () async {
            // Handle "Make Money" tap action here
            await launchUrl(Uri.parse("https://aflaosi.com"));
          },
        ),

        // Followers
        _buildMenuItem(
          icon: Icons.group,
          text: 'SELL',
          onTap: () async {
            await launchUrl(Uri.parse("https://business.aflaosi.com"));
          },
        ),

        // Product Management
        _buildMenuItem(
          icon: Icons.shopping_bag,
          text: 'ABOUT US',
          onTap: () {
            Get.to(() => AflaosiPartnerPage());
          },
        ),
        // Product Management
        _buildMenuItem(
          icon: Icons.shopping_bag,
          text: 'PRIVACY',
          onTap: () async {
            await launchUrl(
              Uri.parse("https://partners.aflaosi.com/privacy-policy"),
            );
          },
        ),

        // FAQ
      ],
    );
  }

  /// 🔧 Helper method to build a menu item
  Widget _buildMenuItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        child: Row(
          children: [
            Icon(icon, color: Colors.deepPurple),
            const SizedBox(width: 12),
            Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
