import 'package:flutter/material.dart';

class HomeWidget extends StatelessWidget {
  final String textL;
  final Icon iconData;
  final String previousDate;
  final String nextDate;

  const HomeWidget({
    Key? key,
    required this.textL,
    required this.iconData,
    required this.previousDate,
    required this.nextDate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildInfoCard(
          icon: Icons.arrow_upward,
          iconColor: Colors.green,
          title: "Earnings",
          value: _formatCurrency(textL),
          value2: '',
        ),
        /*_buildInfoCard(
          icon: Icons.date_range,
          iconColor: Colors.redAccent,
          title: "Previous Payout",
          value: previousDate,
          value2: '',
        ),*/
        _buildInfoCard(
          icon: Icons.schedule,
          iconColor: Colors.deepPurple,
          title: "Amount Payout",
          value: "",
          value2: "${_formatCurrency(textL)}",
          isHighlight: true,
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String value2,
    bool isHighlight = false,
  }) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: isHighlight
                ? LinearGradient(
                    colors: [Colors.deepPurple.withOpacity(0.06), Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 14.0,
              horizontal: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withOpacity(0.12),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: isHighlight ? Colors.deepPurple : Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (value2.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    value2,
                    style: TextStyle(
                      fontSize: 12,
                      color: isHighlight ? Colors.deepPurple : Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatCurrency(String raw) {
    final cleaned = raw.replaceAll(RegExp(r"[^0-9.-]"), '');
    final value = double.tryParse(cleaned) ?? 0.0;
    final parts = value.toStringAsFixed(2).split('.');
    final integer = parts[0];
    final decimals = parts[1];
    final reg = RegExp(r"\B(?=(\d{3})+(?!\d))");
    final formattedInt = integer.replaceAllMapped(reg, (m) => ',${m.group(0)}');
    return 'GHS$formattedInt.$decimals';
  }
}
