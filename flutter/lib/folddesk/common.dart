import 'package:flutter/material.dart';

import '../common.dart';
import '../models/platform_model.dart';

const _kPartnerIdOption = 'folddesk-partner-id';

String partnerId() => bind.mainGetLocalOption(key: _kPartnerIdOption);

Future<void> setPartnerId(String id) => bind.mainSetLocalOption(
    key: _kPartnerIdOption, value: id.replaceAll(RegExp(r'\s'), ''));

/// Asks for the other device's ID. Returns true once one is saved.
Future<bool> askForPartnerId(BuildContext context, String device) async {
  final controller = TextEditingController(text: partnerId());
  final id = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Link your $device'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Open FoldDesk on your $device and type the ID it shows.'),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save')),
      ],
    ),
  );
  if (id == null || id.trim().isEmpty) return false;
  await setPartnerId(id);
  return true;
}

/// Opens the linked device, asking for its ID the first time.
Future<void> openPartner(BuildContext context, String device) async {
  if (partnerId().isEmpty && !await askForPartnerId(context, device)) return;
  if (!context.mounted) return;
  connect(context, partnerId());
}

class BigButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const BigButton({
    Key? key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 128),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, size: 52, color: Colors.white),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(subtitle,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One column when narrow (folded), two when wide (open, or on the PC).
class ButtonGrid extends StatelessWidget {
  final List<Widget> children;

  const ButtonGrid({Key? key, required this.children}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth >= 600 ? 2 : 1;
      return Wrap(
        children: children
            .map((child) => SizedBox(
                width: (constraints.maxWidth / columns).floorToDouble(),
                child: child))
            .toList(),
      );
    });
  }
}
