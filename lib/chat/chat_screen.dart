import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:partners/Widgets/custom_snackbar.dart';
import 'package:partners/controller/privateChatProvider.dart';
import 'package:partners/model/message_model.dart';
import 'package:partners/service/chatService.dart';
import 'package:partners/service/imageService.dart';
import 'package:partners/service/recordAnex.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';

import '../Widgets/loading_view.dart';
import '../service/api_calls.dart';
import '../theme/palette.dart';

class PrivateChatPage extends StatefulWidget {
  final String peerId;
  final Uint8List peerAvatar;
  final String peerNickname;
  final Map<String, dynamic> agent;
  final String token;

  PrivateChatPage({
    Key? key,
    required this.peerId,
    required this.peerAvatar,
    required this.peerNickname,
    required this.agent,
    required this.token,
  }) : super(key: key);

  @override
  State createState() => privateChatPageState(
    peerId: this.peerId,
    peerAvatar: this.peerAvatar,
    peerNickname: this.peerNickname,
    agent: this.agent,
    token: token,
  );
}

class privateChatPageState extends State<PrivateChatPage> {
  privateChatPageState({
    Key? key,
    required this.peerId,
    required this.peerAvatar,
    required this.peerNickname,
    required this.agent,
    required this.token,
  });
  final Map<String, dynamic> agent;
  String peerId;
  Uint8List peerAvatar;
  String peerNickname;
  late String currentUserId;
  final String token;
  bool _isPlaying = false;
  bool peerIsTyping = false;
  Timer? _typingTimer;
  final Duration _typingDelay = Duration(seconds: 2);

  List<QueryDocumentSnapshot> listMessage = [];
  int _limit = 20;
  int _limitIncrement = 20;
  String groupChatId = "";

  File? imageFile;
  bool isLoading = false;
  bool isShowSticker = false;
  String imageUrl = "";
  String my_name = "";
  String my_photo = "";
  String my_token = "";

  final TextEditingController textEditingController = TextEditingController();
  final ScrollController listScrollController = ScrollController();
  final FocusNode focusNode = FocusNode();
  call_api callCenter = call_api();

  late privateChatProvider chatProvider;
  FirebaseAuth auth = FirebaseAuth.instance;
  bool _isLoading = true;
  List<dynamic> messageData = [];
  final player = AudioPlayer();
  late ChatService chatService;
  bool isRecording = false;
  String recordDuration = "00:00";
  Timer? _timer;
  String baseurlaas = "https://aflaosi.com/api";

  @override
  void initState() {
    super.initState();
    chatService = ChatService(agent['agentId']);
    chatService.connect();
    // Listen for new messages (handle typing events separately)
    chatService.messages.listen((data) {
      final msg = jsonDecode(data);
      try {
        if (msg is Map<String, dynamic> &&
            msg['type'] == 'typing' &&
            msg['sender'] == peerId) {
          final isTyping = msg['isTyping'] == true || msg['isTyping'] == 'true';
          setState(() => peerIsTyping = isTyping);
          return;
        }
      } catch (_) {}

      setState(() {
        messageData.insert(0, msg); // Add new message to top
      });
    });
    loadAllData();
    setState(() {
      currentUserId = "${agent['agentId']}";
    });
    // focusNode.addListener(onFocusChange);
    //listScrollController.addListener(_scrollListener);
    //readLocal();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);

    try {
      await Future.wait<void>([getMM()]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getMM() async {
    Map<String, dynamic> value = await callCenter.getMessages(
      agent['agentId'],
      peerId,
      agent['agentAuthorization'],
    );
    setState(() {
      messageData = value['data'];
    });
  }

  _scrollListener() {
    if (listScrollController.offset >=
            listScrollController.position.maxScrollExtent &&
        !listScrollController.position.outOfRange &&
        _limit <= listMessage.length) {
      setState(() {
        _limit += _limitIncrement;
      });
    }
  }

  void onFocusChange() {
    if (focusNode.hasFocus) {
      // Hide sticker when keyboard appear
      setState(() {
        isShowSticker = false;
      });
    }
  }

  void onSendMessage(String content, String type) {
    if (content.trim().isNotEmpty) {
      Uint8List avarta = callCenter.convertBufferToUint8List(
        agent['agentPicture'],
      );
      textEditingController.clear();
      chatService.sendMessage(
        agent['agentId'],
        peerId,
        content,
        agent['fName'],
        avarta,
        DateTime.now(),
        agent['agentAuthorization'],
        agent['agentId'],
        "text",
        token,
      );
      //chatProvider.sendMessage(agent,content,type,agent['agentId'],peerId,agent['fName'],avarta,agent['AgentToken']);
      listScrollController.animateTo(
        0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      // notify peer typing stopped
      try {
        chatService.channel.sink.add(
          jsonEncode({
            'type': 'typing',
            'sender': agent['agentId'],
            'receiver': peerId,
            'isTyping': false,
          }),
        );
      } catch (_) {}
    } else {
      customSnackBar("Error sending ", "Nothing to send", Palette.error);
    }
  }

  void _onUserTyping() {
    try {
      chatService.channel.sink.add(
        jsonEncode({
          'type': 'typing',
          'sender': agent['agentId'],
          'receiver': peerId,
          'isTyping': true,
        }),
      );
    } catch (_) {}

    _typingTimer?.cancel();
    _typingTimer = Timer(_typingDelay, () {
      try {
        chatService.channel.sink.add(
          jsonEncode({
            'type': 'typing',
            'sender': agent['agentId'],
            'receiver': peerId,
            'isTyping': false,
          }),
        );
      } catch (_) {}
    });
  }

  Widget buildItem(int index, Map<String, dynamic>? document) {
    if (document == null) return SizedBox.shrink();

    final messageChat = message_chat.fromMap(document);
    final bool isMe = messageChat.who == agent['agentId'];

    Widget avatarWidget() {
      try {
        if (messageChat.image.isNotEmpty) {
          final bytes = base64Decode(messageChat.image);
          return CircleAvatar(backgroundImage: MemoryImage(bytes), radius: 18);
        }
      } catch (_) {}
      return CircleAvatar(
        radius: 18,
        backgroundColor: Colors.deepPurple.shade50,
        child: Icon(Icons.account_circle, color: Colors.deepPurple, size: 24),
      );
    }

    String timeLabel() {
      try {
        final dt = DateTime.parse(messageChat.timestamp.toString());
        return DateFormat('hh:mm a').format(dt);
      } catch (_) {
        return messageChat.timestamp.toString();
      }
    }

    Widget bubbleContent() {
      if (messageChat.type == 'text') {
        return Text(
          messageChat.message,
          style: TextStyle(
            color: isMe ? Colors.white : Colors.black87,
            fontSize: 14,
          ),
        );
      }

      if (messageChat.type == 'image' && messageChat.fileUrl.isNotEmpty) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            '${baseurlaas}${messageChat.fileUrl}',
            width: 200,
            height: 140,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) =>
                Icon(Icons.broken_image, color: Colors.red),
          ),
        );
      }

      if (messageChat.fileUrl.isNotEmpty) {
        return IconButton(
          icon: Icon(
            _isPlaying ? Icons.pause_circle : Icons.play_circle,
            color: Colors.white,
            size: 30,
          ),
          onPressed: () async {
            try {
              await player.setUrl('${baseurlaas}${messageChat.fileUrl}');
              if (_isPlaying) {
                setState(() => _isPlaying = false);
                await player.pause();
              } else {
                setState(() => _isPlaying = true);
                await player.play();
                setState(() => _isPlaying = false);
              }
            } catch (e) {
              print('Error playing audio: $e');
            }
          },
        );
      }

      return SizedBox.shrink();
    }

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.65,
      ),
      child: Container(
        padding: messageChat.type == 'text'
            ? EdgeInsets.symmetric(vertical: 10, horizontal: 14)
            : EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isMe ? Colors.deepPurple : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
            bottomLeft: Radius.circular(isMe ? 12 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bubbleContent(),
            SizedBox(height: 6),
            Text(
              timeLabel(),
              style: TextStyle(
                color: isMe ? Colors.white70 : Colors.grey[600],
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: isMe
            ? [Flexible(child: bubble), SizedBox(width: 8), avatarWidget()]
            : [avatarWidget(), SizedBox(width: 8), Flexible(child: bubble)],
      ),
    );
  }

  Future<bool> onBackPress() {
    if (isShowSticker) {
      setState(() {
        isShowSticker = false;
      });
    } else {
      Get.back();
    }

    return Future.value(false);
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        leading: Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                Get.back();
              },
            ),
          ],
        ),
        title: Row(
          children: [
            Material(
              child: peerAvatar.isNotEmpty
                  ? Image.memory(
                      peerAvatar,
                      width: 35,
                      height: 35,
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.account_circle,
                      size: 35,
                      color: Colors.deepPurple,
                    ),
              borderRadius: BorderRadius.all(Radius.circular(18)),
              clipBehavior: Clip.hardEdge,
            ),
            SizedBox(width: 20),
            Text(this.peerNickname, style: TextStyle(color: Colors.white)),
          ],
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: Container(
          width: kIsWeb ? size.width * 0.8 : size.width,
          child: WillPopScope(
            child: Stack(
              children: <Widget>[
                Column(
                  children: <Widget>[
                    // Typing indicator
                    if (peerIsTyping)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6.0,
                          horizontal: 12,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.deepPurple.shade100,
                              child: Icon(
                                Icons.more_horiz,
                                size: 12,
                                color: Colors.deepPurple,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              '${peerNickname} is typing...',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    // List of messages
                    buildListMessage(),
                  ],
                ),
                // Loading
                buildLoading(),
              ],
            ),
            onWillPop: onBackPress,
          ),
        ),
      ),
      bottomNavigationBar: buildInput(),
    );
  }

  Widget buildLoading() {
    return Positioned(child: isLoading ? LoadingView() : SizedBox.shrink());
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    try {
      player.dispose();
    } catch (_) {}
    try {
      chatService.disconnect();
    } catch (_) {}
    super.dispose();
  }

  Widget buildInput() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: Colors.white,
        child: Row(
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.add_circle_outline, color: Colors.deepPurple),
            ),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (_) => _onUserTyping(),
                        onSubmitted: (_) =>
                            onSendMessage(textEditingController.text, 'text'),
                        controller: textEditingController,
                        focusNode: focusNode,
                        style: TextStyle(fontSize: 15, color: Colors.black87),
                        decoration: InputDecoration(
                          hintText: 'Type a message',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          onSendMessage(textEditingController.text, 'text'),
                      icon: Icon(Icons.send, color: Colors.deepPurple),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 8),
            Container(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ImagePickerWidget(
                    onSend: (file) async {
                      Uint8List avarta = callCenter.convertBufferToUint8List(
                        agent['agentPicture'],
                      );
                      await chatService.sendImage(
                        agent['agentId'],
                        peerId,
                        "",
                        agent['fName'],
                        avarta,
                        DateTime.now(),
                        agent['agentAuthorization'],
                        agent['agentId'],
                        "image",
                        token,
                        file,
                      );
                    },
                  ),
                  SizedBox(height: 6),
                  AudioRecorderWidget(
                    onSend: (file) async {
                      Uint8List avarta = callCenter.convertBufferToUint8List(
                        agent['agentPicture'],
                      );
                      await chatService.stopRecording(
                        agent['agentId'],
                        peerId,
                        "",
                        agent['fName'],
                        avarta,
                        DateTime.now(),
                        agent['agentAuthorization'],
                        agent['agentId'],
                        "voice",
                        token,
                        file,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildListMessage() {
    return Flexible(
      child: !_isLoading
          ? (messageData.isNotEmpty
                ? Container(
                    color: Colors.white70,
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 6,
                      ),
                      itemBuilder: (context, index) =>
                          buildItem(index, messageData[index]),
                      itemCount: messageData.length,
                      reverse: true,
                      controller: listScrollController,
                    ),
                  )
                : Center(
                    child: Text(
                      'No messages yet',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ))
          : Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
    );
  }
}
