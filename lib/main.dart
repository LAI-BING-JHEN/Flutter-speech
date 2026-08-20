import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Speech Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SpeechDemo(),
    );
  }
}

class SpeechDemo extends StatefulWidget {
  const SpeechDemo({super.key});

  @override
  _SpeechDemoState createState() => _SpeechDemoState();
}

class _SpeechDemoState extends State<SpeechDemo> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = '按下按鈕開始說話...';
  List<String> history = [];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _listen() async {
    if (!_isListening) {
      setState(() {
        _text = '正在辨識中...';
      });

      bool available = await _speech.initialize(
        onStatus: (status) {
          setState(() {
            _isListening = status == 'listening';
          });
        },
      );

      if (available) {
        _speech.listen(
          onResult: (result) {
            setState(() {
              _text = result.recognizedWords;

              // 即時加入歷史，避免重複
              if (_text.isNotEmpty &&
                  (_text != '正在辨識中...' &&
                      (history.isEmpty || history.first != _text))) {
                history.insert(0, _text);
                if (history.length > 5) history.removeLast();
              }
            });
          },
        );

        // 自動 2 秒後停止辨識
        Future.delayed(const Duration(seconds: 2), () {
          if (_isListening) _speech.stop();
        });
      } else {
        setState(() {
          _text = '語音辨識不可用';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("roy 語音辨識 Demo")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              _text,
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const Divider(),
            const Text(
              '最近 5 筆辨識文字',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: history.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Text(
                      '${index + 1}. ${history[index]}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _listen,
        child: Icon(_isListening ? Icons.mic : Icons.mic_none),
      ),
    );
  }
}
