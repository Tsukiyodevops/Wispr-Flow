import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'device.dart';
import 'screens/home.dart';
import 'screens/setup.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Instrument Sans'], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks(['TinyASR'], await rootBundle.loadString('native/vendor/tinyasr/LICENSE'));
    yield const LicenseEntryWithLineBreaks(['Silero VAD'], 'MIT License\n\nCopyright (c) 2020-present Silero Team\n\n$_mit');
  });
  runApp(Keyless(device: Device()..start()));
}

const _mit =
    'Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated '
    'documentation files (the "Software"), to deal in the Software without restriction, including without limitation '
    'the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and '
    'to permit persons to whom the Software is furnished to do so, subject to the following conditions:\n\n'
    'The above copyright notice and this permission notice shall be included in all copies or substantial portions of '
    'the Software.\n\n'
    'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO '
    'THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE '
    'AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF '
    'CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS '
    'IN THE SOFTWARE.';

class Keyless extends StatefulWidget {
  const Keyless({super.key, required this.device});

  final Device device;

  @override
  State<Keyless> createState() => _KeylessState();
}

class _KeylessState extends State<Keyless> with WidgetsBindingObserver {
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.device.messages.listen((m) => _messenger.currentState?.showSnackBar(SnackBar(content: Text(m))));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.device.refresh();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Wispr Flow',
    debugShowCheckedModeBanner: false,
    scaffoldMessengerKey: _messenger,
    theme: keylessTheme(Brightness.light),
    darkTheme: keylessTheme(Brightness.dark),
    home: ListenableBuilder(
      listenable: widget.device,
      builder: (context, _) => switch (widget.device.prefs) {
        null => const Scaffold(),
        Prefs(setupDone: false) => SetupScreen(widget.device),
        _ => HomeScreen(widget.device),
      },
    ),
  );
}
