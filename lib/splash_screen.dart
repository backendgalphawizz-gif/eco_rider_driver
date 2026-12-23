// import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:pristine_andaman_driver/Auth/Login/UI/LoginScreen.dart';
//
// class SplashScreen extends StatelessWidget {
//   const SplashScreen();
//
//   @override
//   Widget build(BuildContext context) {
//     return FlutterSplashScreen(
//       backgroundColor: Colors.white,
//       duration: Duration(seconds: 5),
//       onInit: () {
//         debugPrint("On Init");
//       },
//       onEnd: () {
//         debugPrint("On End");
//       },
//       splashScreenBody: Center(
//         child: Container(
//           height: MediaQuery.of(context).size.width,
//           width: MediaQuery.of(context).size.width,
//           decoration: BoxDecoration(
//               image: DecorationImage(
//                   image: AssetImage('assets/images/Splashscreen.png'))),
//           child: Center(
//             child: Container(
//               height: 250,
//               width: 250,
//               decoration: BoxDecoration(
//                   image: DecorationImage(
//                 image: AssetImage('assets/images/splash logo.png'),
//               )),
//             ),
//           ),
//         ),
//       ),
//       nextScreen: LoginScreen(),
//     );
//
//     //   Container(
//     //   height: MediaQuery.of(context).size.height,
//     //   width: MediaQuery.of(context).size.width,
//     //   color: AppTheme.primaryColor,
//     //   child: Center(child: Image.asset('assets/splashlogo.png')),
//     // );
//   }
// }
import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:pristine_andaman_driver/Auth/Login/UI/LoginScreen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen();

  @override
  Widget build(BuildContext context) {
    return FlutterSplashScreen(
      backgroundColor: Colors.white,
      duration: Duration(seconds: 5),
      onInit: () {
        debugPrint("On Init");
      },
      onEnd: () {
        debugPrint("On End");
      },
      splashScreenBody: Center(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: Image.asset(
            "assets/splashlogo.png",
            fit: BoxFit.fill,
          ),
        ),
      ),
      nextScreen: LoginScreen(),
    );

    //   Container(
    //   height: MediaQuery.of(context).size.height,
    //   width: MediaQuery.of(context).size.width,
    //   color: AppTheme.primaryColor,
    //   child: Center(child: Image.asset('assets/splashlogo.png')),
    // );
  }
}
