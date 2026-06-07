import 'dart:io';
import 'package:flutter/material.dart';
import '../models/fake_message.dart';
import '../models/phone_status.dart';
import '../theme/app_theme.dart';
import 'wechat_status_bar.dart';
import 'chat_message_bubble.dart';

class PhoneMockup extends StatelessWidget {
  final PhoneStatus phoneStatus;
  final String contactName;
  final String contactAvatar;
  final int contactAvatarColor;
  final String? contactImagePath;
  final String myAvatar;
  final int myAvatarColor;
  final String? myImagePath;
  final List<FakeMessage> messages;
  final bool showInputBar;
  final GlobalKey repaintKey;

  const PhoneMockup({
    super.key,
    required this.phoneStatus,
    required this.contactName,
    this.contactAvatar = '😊',
    this.contactAvatarColor = 0,
    this.contactImagePath,
    this.myAvatar = '😄',
    this.myAvatarColor = 1,
    this.myImagePath,
    required this.messages,
    this.showInputBar = true,
    required this.repaintKey,
  });

  @override
  Widget build(BuildContext context) {
    const phoneWidth = 280.0;
    const phoneHeight = 560.0;
    const borderRadius = 36.0;

    return Center(
      child: Container(
        width: phoneWidth + 16,
        height: phoneHeight + 16,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(borderRadius + 8),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: RepaintBoundary(
            key: repaintKey,
            child: Container(
              width: phoneWidth,
              height: phoneHeight,
              color: AppTheme.chatBg,
              child: Column(
                children: [
                  IPhoneStatusBar(
                    time: phoneStatus.time,
                    signalStrength: phoneStatus.signalStrength,
                    wifiStrength: phoneStatus.wifiStrength,
                    batteryLevel: phoneStatus.batteryLevel,
                    isCharging: phoneStatus.isCharging,
                    carrier: phoneStatus.carrier,
                  ),
                  _buildNavBar(),
                  Expanded(child: _buildMessageList()),
                  if (showInputBar) _buildInputBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.headerBg,
        border: Border(bottom: BorderSide(color: AppTheme.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.arrow_back_ios, size: 16, color: AppTheme.headerText),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_left, size: 12, color: AppTheme.headerText),
          const Spacer(),
          Text(contactName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.headerText)),
          const Spacer(),
          Icon(Icons.more_horiz, size: 20, color: AppTheme.headerText),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (messages.isEmpty) {
      return Center(child: Text('暂无消息', style: TextStyle(fontSize: 14, color: AppTheme.textTertiary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final showAvatar = index == 0 || messages[index - 1].senderId != msg.senderId || messages[index - 1].type == FakeMessageType.system;
        return ChatMessageBubble(
          message: msg,
          senderAvatar: msg.isSelf ? myAvatar : contactAvatar,
          senderAvatarColor: msg.isSelf ? myAvatarColor : contactAvatarColor,
          senderImagePath: msg.isSelf ? myImagePath : contactImagePath,
          showAvatar: showAvatar && msg.type != FakeMessageType.system,
        );
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        border: Border(top: BorderSide(color: AppTheme.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.mic, size: 24, color: AppTheme.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppTheme.inputBorder, width: 0.5),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.emoji_emotions_outlined, size: 24, color: AppTheme.textSecondary),
          const SizedBox(width: 6),
          Icon(Icons.add_circle_outline, size: 24, color: AppTheme.textSecondary),
        ],
      ),
    );
  }
}

extension _FakeMessageSenderId on FakeMessage {
  String get senderId => isSelf ? 'me' : 'other';
}
