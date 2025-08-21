import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_idn/screen/auth/login.screen.dart';
import 'package:firebase_idn/utills/helper.dart';
import 'package:flutter/material.dart';



class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

static  const String collectionPath = 'message';
late TextEditingController inputMessageController;

@override
  void initState() {
    // TODO: implement initState
    super.initState();
    inputMessageController = TextEditingController();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chat'),
      actions: [
        IconButton(
          onPressed: showAlertConfirm,
           icon: Icon(Icons.exit_to_app))
      ],
      ),
    body: SafeArea(
      child: Column(
        children: [
          listChat(),
          TextFieldMessage(),
        ],
      ),
    ),
    );
    
  }

Widget TextFieldMessage(){
  return Container(
    decoration: BoxDecoration(
      border: Border.all(color: Colors.blue, width: 1),
    ),
    child: TextField(
      controller: inputMessageController ,
    textInputAction: TextInputAction.send,
    decoration: InputDecoration(
      hintText: 'Input pesan anda disini',
      contentPadding: EdgeInsets.symmetric(horizontal: 16,vertical: 8),
      suffixIcon: IconButton(
        onPressed: () {
          sendMessage();
        }, 
        icon: Icon(Icons.send,color: Colors.blueAccent,))
    ),
    onSubmitted: (value) {
      sendMessage();
    },
    ),
  );
}

Widget listChat(){
  return StreamBuilder(
    stream: FirebaseFirestore.instance.collection(collectionPath).orderBy('time',descending: true).snapshots(), 
    builder: (context, snapshot) {
      
      if(snapshot.connectionState == ConnectionState.waiting){
        return Center(child: CircularProgressIndicator(),);
      }
      // else if(!snapshot.hasError){
      //   return Center(child: Text(snapshot.error.toString()),);
      // }

      // final chat = snapshot.data;
      return snapshot.data?.size == 0 ? Expanded(child: Center(child: Text('belum ada percakapan'),)) : Expanded(
        child: Expanded(child: ListView(
          reverse: true,
          children: snapshot.data!.docs.map((DocumentSnapshot document){
            final text =document['text'];
            final sender = document['sender'];
            final isSender = sender == FirebaseAuth.instance.currentUser?.email;
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(sender),
                    Material(
                      elevation: 6,
                      borderRadius: BorderRadius.only(
                        topRight: isSender ? Radius.zero : Radius.circular(24),
                        topLeft: isSender ? Radius.circular(24) : Radius.zero,
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24)
                      ),
                      color: isSender ? Colors.blueAccent : Colors.white,
                      child: Padding(padding: EdgeInsetsGeometry.all(8.0),
                      child: Text(
                        text ,style: TextStyle(color: isSender ? Colors.white : Colors.black),
                      ),
                      ),
                    )
                  ],
                ),
              );
          }).toList()
        ))
      );
                
    },);
}

  void showAlertConfirm(){
    showDialog(
      barrierDismissible: false,
      context: context, 
      builder: (alertContext) {
      return AlertDialog(
        title: Text('konfirmasi'),
        content: Text("yakin ingin logout"),
        actions: [
          TextButton(
            onPressed:() {
              Navigator.pop(alertContext);
            },
          child: Text('batal')),
          TextButton(onPressed: () {
            FirebaseAuth.instance.signOut();
          }, child: Text('Yakin')),
        ],
      );
      },);
  }

  void actionLogout()async{
    try{
      await FirebaseAuth.instance.signOut();

      Navigator.pushAndRemoveUntil(
        context, 
        MaterialPageRoute(builder: (context) => LoginScreen(),), (route) => false,);
    }catch(e){
      Helper.showSnackBar(context, "error: ${e.toString()}");
    }
  }

  void sendMessage(){
    FirebaseFirestore.instance.collection(collectionPath).add({
      'text': inputMessageController.text,
      'sender': FirebaseAuth.instance.currentUser?.email,
      'time': DateTime.now(),
      // 'number' : '00000'
    });
    inputMessageController.clear();
  }
}

