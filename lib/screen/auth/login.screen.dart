import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_idn/screen/auth/register.screen.dart';
import 'package:firebase_idn/screen/chat/chat.screen.dart';
import 'package:firebase_idn/utills/helper.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  String email = '';
  String password = '';
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: Hero(
                  tag: 'logo',
                  child: SizedBox(
                    height: 200.0,
                    child: Image(image: NetworkImage('https://user-images.githubusercontent.com/75456232/229485313-be244e82-15f8-43e5-834e-9f0ca32ab40f.png')),
                  ),
                ),
              ),
              const SizedBox(height: 48.0),
              TextField(
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.black),
                textAlign: TextAlign.center,
                onChanged: (newValue) {
                  email = newValue;
                },
                decoration: InputDecoration(
                  hintText: 'Enter your email..',
                  hintStyle: const TextStyle(color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 20.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.blueAccent,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(32.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.blueAccent,
                      width: 2.0,
                    ),
                    borderRadius: BorderRadius.circular(32.0),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              TextField(
                obscureText: true,
                style: const TextStyle(color: Colors.black),
                textAlign: TextAlign.center,
                onChanged: (newValue) {
                  password = newValue;
                },
                decoration: InputDecoration(
                  hintText: 'Enter your password..',
                  hintStyle: const TextStyle(color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 20.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.blueAccent,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(32.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.blueAccent,
                      width: 2.0,
                    ),
                    borderRadius: BorderRadius.circular(32.0),
                  ),
                ),
              ),
              const SizedBox(height: 24.0),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Material(
                  color: Colors.blueAccent,
                  borderRadius: BorderRadius.circular(30),
                  elevation: 5.0,
                  // child: isLoading ? Center(child: CircularProgressIndicator(color: Colors.red,),) : MaterialButton(
                  //   onPressed: () async {
                  //     actionRegister();
                  //   },
                  //   minWidth: 200.0,
                  //   height: 42.0,
                  //   child: const Text(
                  //     'Sign Up',
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.blue
                    ),
                    onPressed: () async {
                      actionLogin();
                    },
                    child: isLoading ? Center(child: CircularProgressIndicator(color: Colors.red,),) : Text('Login', style: TextStyle(color: Colors.white),)
                  ),
                ),
              ),
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Don\'t have an account?'),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                         MaterialPageRoute(builder: (context) => RegisterScreen())
                         ).then((value)
                         
                         {
                          if(value == null) return ;

                          if(value != null){
                            Helper.showSnackBar(context, value, color: Colors.green);
                          }
                         });  
                    },
                    child: const Text('Register'),
                  ),
                ],
              ),
            ],
          ),
      ),
    );
    
  }
  void actionLogin() async{
    if(email.trim().isEmpty || password.trim().isEmpty){
      Helper.showSnackBar(context, "Lengkapi yang ksoong");
    }
 String emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    RegExp emailRegExp = RegExp(emailPattern);

    if (!emailRegExp.hasMatch(email.trim())) {
      Helper.showSnackBar(context, 'email tidak valid');
      return;
    }

    setState(() {
      isLoading = true;
    });
try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email,
    password: password
  );

  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => ChatScreen(),), 
  (route) => false,
  );
} on FirebaseAuthException catch (e) {
  if (e.code == 'user-not-found') {
    Helper.showSnackBar(context, "user tidak ditemukan");
  } else if (e.code == 'invalid-credentials') {
    Helper.showSnackBar(context, "password salah");
  }
  else if (e.code == 'invalid-credentials') {
    Helper.showSnackBar(context, "password salah dan email salah");
  }
}finally{
  setState(() {
    isLoading = false;
  });
}

  }
}