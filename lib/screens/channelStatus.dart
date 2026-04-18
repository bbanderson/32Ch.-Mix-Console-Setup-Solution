import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChannelStatus extends StatefulWidget {
  const ChannelStatus({super.key});

  @override
  State<ChannelStatus> createState() => _ChannelStatusState();
}

class _ChannelStatusState extends State<ChannelStatus> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('channels').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
              ),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('ChannelState')),
        );
      },
    );
  }
}
