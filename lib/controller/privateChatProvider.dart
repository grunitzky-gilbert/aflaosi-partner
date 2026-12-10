import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:partners/model/user_model.dart';
import 'package:partners/service/api_calls.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;

class privateChatProvider {
  // final FirebaseFirestore firebaseFirestore;
  // final FirebaseStorage firebaseStorage;

  privateChatProvider();

  String? getPref(String key) {
    //return prefs.getString(key);
  }

  //Future<void> updateDataFirestore(String collectionPath, String docPath, Map<String, dynamic> dataNeedUpdate, ) {return firebaseFirestore.collection(collectionPath).doc(docPath).update(dataNeedUpdate);}

  StreamController getChatStream(
    Map<String, dynamic> agent,
    String sender,
    String receiver,
    int limit,
  ) {
    StreamController? controller = new StreamController();
    call_api call_center = new call_api();
    call_center.getMessages(sender, receiver, agent['agentAuthorization']).then(
      (value) {
        controller.add(value);
      },
    );

    return controller!;
  }

  Future<void> sendMessage(
    Map<String, dynamic> agent,
    String content,
    int type,
    String currentUserId,
    String peerId,
    String name,
    Uint8List avatar,
    String r_token,
  ) async {
    call_api call_center = new call_api();

    call_center
        .sendMessage(
          peerId,
          agent['agentId'],
          content,
          agent['fName'],
          avatar,
          DateTime.now(),
          agent['agentAuthorization'],
          agent['agentId'],
          type,
        )
        .then((value) {
          if (value['message'] == "message sent successful") {
            call_center.addToInbox(
              currentUserId,
              name,
              content,
              DateTime.now(),
              "not_opened",
              agent['agentAuthorization'],
            );
            call_center.getNotification(
              "New message from ${name}",
              content,
              agent['AgentToken'],
              DateTime.now(),
              agent['agentAuthorization'],
            );
          }
        });
  }
}

class TypeMessage {
  static const text = 0;
  static const image = 1;
  static const sticker = 2;
}
