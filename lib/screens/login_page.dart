import 'package:flutter/material.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;
  bool rememberCheck = false;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
  //  rememberCheck = getBoolAsync(REMEMBER_ME, defaultValue: false);
  //   if (rememberCheck) {
  //     usernameController.text = getStringAsync(USER_NAME);
  //     passwordController.text = getStringAsync(USER_PASSWORD);
  //   }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty ) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the username')),
      );
      return;
    }

    if (password.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the password')),
      );
      return;
    }

    try {
      Map<String, String> request = {
      'username': username,
      'password': password,
    };
      // await logInApi(request).then((value) async {
      //   if (value.status == 'Success') {
      //     await appStore.setLogin(true);
      //     HomeScreen().launch(context, isNewTask: true);
      //   } else {
      //     ScaffoldMessenger.of(context).showSnackBar(
      //       const SnackBar(content: Text('Login failed')),
      //     );
      //   }
      // });
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('LoginScreen: Error during login: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid username or password')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
           SizedBox(
              height: 150,
              width: 150,
              child: Image.asset('lib/assets/images/logo.jpg'),
            ),

           const Text("Login to Street 82",
            style:  TextStyle(color: Colors.black,fontSize: 20,fontWeight: FontWeight.bold),),
           const SizedBox(height: 16),
            TextField(
              controller: usernameController,
              decoration: InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
            ),
                        const SizedBox(height: 16),
            TextField(
            controller: passwordController,
            keyboardType: TextInputType.visiblePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              ),
            ),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
            obscureText: _obscureText,
          ),
            const SizedBox(height: 20),
            // _isLoading
                // ? const AppLoader()
                 ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all<Color>(Colors.black),
                    padding: WidgetStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(horizontal: 42, vertical: 15),
                    ),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                    onPressed: () {
                       setState(() {
                          _isLoading = true;
                        });
                       _login();
                    } ,
                    child: const Text('Login'),
                  ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        child:const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
             Text('v1.0.0', style: TextStyle(color: Colors.grey),),
          ],
        ),
      ),
    );
  }
}