import 'package:flutter/material.dart';

  /// Go to a new page (keeps back stack)
void goTo(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  /// Go to a new page and replace current one
void goToAndReplace(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  /// Go to a new page and clear all previous routes (useful after login/register)
 void goToAndRemoveAll(BuildContext context, Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => page),
      (route) => false,
    );
  }

  /// Go back to previous page
  void goBack(BuildContext context) {
    Navigator.pop(context);
  }

