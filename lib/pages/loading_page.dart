import 'package:flutter/material.dart';

class LoadingPage extends StatelessWidget {
  const LoadingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (context, result) {
        // Handle the pop result if needed
        print('Pop invoked with result: $result');
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Load your questions')),
        body: Center(
          child: ElevatedButton(onPressed: () {}, child: Text('Press Me')),
        ),
      ),
    );
  }
}
