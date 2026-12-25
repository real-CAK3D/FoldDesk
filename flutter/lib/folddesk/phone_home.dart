import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../common.dart';
import '../mobile/pages/connection_page.dart';
import '../mobile/pages/home_page.dart';
import '../mobile/pages/server_page.dart';
import '../models/platform_model.dart';
import '../models/server_model.dart';
import 'common.dart';

class PhoneHomePage extends StatefulWidget implements PageShape {
  PhoneHomePage({Key? key}) : super(key: key);

  @override
  final title = 'Home';

  @override
  final icon = const Icon(Icons.home);

  @override
  final List<Widget> appBarActions = [];

  @override
  State<PhoneHomePage> createState() => _PhoneHomePageState();
}

class _PhoneHomePageState extends State<PhoneHomePage> {
  Timer? _idTimer;

  @override
  void initState() {
    super.initState();
    gFFI.serverModel.fetchID();
    _idTimer = Timer.periodic(
        const Duration(seconds: 3), (_) => gFFI.serverModel.fetchID());
    gFFI.serverModel.checkAndroidPermission();
  }

  @override
  void dispose() {
    _idTimer?.cancel();
    super.dispose();
  }

  void _toggleSharing(ServerModel model) {
    if (!model.isStart &&
        bind.mainGetLocalOption(key: 'show-scam-warning') != 'N') {
      showScamWarning(context, model);
    } else {
      model.toggleService();
    }
  }

  void _openMoreConnections() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Other devices')),
          body: ConnectionPage(appBarActions: const []),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, child) {
        final sharing = model.isStart;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              ButtonGrid(children: [
                BigButton(
                  icon: Icons.desktop_windows,
                  title: 'My PC',
                  subtitle: 'See and use your computer',
                  color: const Color(0xFF1F5FBF),
                  onTap: () => openPartner(context, 'PC'),
                ),
                BigButton(
                  icon: sharing ? Icons.stop_circle : Icons.mobile_screen_share,
                  title: sharing ? 'Stop sharing' : 'Share my phone',
                  subtitle: sharing
                      ? 'Your PC can open this phone now'
                      : 'Lets your PC open this phone',
                  color: sharing
                      ? const Color(0xFFB3402A)
                      : const Color(0xFF217A4B),
                  onTap: () => _toggleSharing(model),
                ),
              ]),
              const SizedBox(height: 16),
              const Text("This phone's ID", style: TextStyle(fontSize: 16)),
              SelectableText(model.serverId.text,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextButton(
                  onPressed: () => askForPartnerId(context, 'PC'),
                  child: const Text('Change linked PC')),
              TextButton(
                  onPressed: _openMoreConnections,
                  child: const Text('Other devices')),
            ],
          ),
        );
      }),
    );
  }
}
