import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../desktop/pages/connection_page.dart';
import 'common.dart';

class PcHomePane extends StatefulWidget {
  const PcHomePane({Key? key}) : super(key: key);

  @override
  State<PcHomePane> createState() => _PcHomePaneState();
}

class _PcHomePaneState extends State<PcHomePane> {
  bool _showOtherDevices = false;

  @override
  Widget build(BuildContext context) {
    if (_showOtherDevices) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
              onPressed: () => setState(() => _showOtherDevices = false),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Home')),
          const Expanded(child: ConnectionPage()),
        ],
      );
    }
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ButtonGrid(children: [
                  BigButton(
                    icon: Icons.smartphone,
                    title: 'My Phone',
                    subtitle: 'Tap "Share my phone" on it first',
                    color: const Color(0xFF1F5FBF),
                    onTap: () => openPartner(context, 'phone'),
                  ),
                  BigButton(
                    icon: Icons.video_call,
                    title: 'Messenger',
                    subtitle: 'Messages and video calls',
                    color: const Color(0xFF7A3FB5),
                    onTap: () =>
                        launchUrl(Uri.parse('https://www.facebook.com/messages')),
                  ),
                  BigButton(
                    icon: Icons.people,
                    title: 'Facebook',
                    subtitle: 'Open Facebook',
                    color: const Color(0xFF217A4B),
                    onTap: () =>
                        launchUrl(Uri.parse('https://www.facebook.com')),
                  ),
                ]),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  children: [
                    TextButton(
                        onPressed: () => askForPartnerId(context, 'phone'),
                        child: const Text('Change linked phone')),
                    TextButton(
                        onPressed: () =>
                            setState(() => _showOtherDevices = true),
                        child: const Text('Other devices')),
                  ],
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Padding(
            padding: const EdgeInsets.all(10), child: OnlineStatusWidget()),
      ],
    );
  }
}
