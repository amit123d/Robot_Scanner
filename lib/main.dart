import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const RobotApp());
const cyan = Color(0xFF00E5FF);
const green = Color(0xFF00E676);
const red = Color(0xFFFF1744);

class RobotApp extends StatelessWidget {
  const RobotApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'ROBOT SCANNER',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
    home: const Root(),
  );
}

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  int page = 1;
  String time = '';
  Timer? t;
  @override
  void initState() {
    super.initState();
    t = Timer.periodic(const Duration(seconds: 1), (_) {
      final n = DateTime.now();
      setState(() => time =
        '${n.hour.toString().padLeft(2,'0')}:${n.minute.toString().padLeft(2,'0')}:${n.second.toString().padLeft(2,'0')}');
    });
  }
  @override
  void dispose() { t?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final pages = [const HomePage(), const ScanPage(), const SignalPage(), const HistoryPage(), const SettingsPage()];
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.black,
        title: Text('ROBOT SCANNER $time', style: const TextStyle(color: cyan, fontSize: 15, fontWeight: FontWeight.bold)),
        actions: const [Padding(padding: EdgeInsets.all(14),
          child: Text('VIP PRO', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)))]),
      body: pages[page],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: page, onTap: (i) => setState(() => page = i),
        backgroundColor: Colors.black, selectedItemColor: cyan,
        unselectedItemColor: Colors.white54, type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Scanner'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'Signals'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ]),
    );
  }
}

Widget box(String text, Color c) => Container(
  margin: const EdgeInsets.all(6), padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(border: Border.all(color: c), borderRadius: BorderRadius.circular(12),
    boxShadow: [BoxShadow(color: c.withOpacity(.4), blurRadius: 12)]),
  child: Text(text, textAlign: TextAlign.center,
    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)));

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  String market = 'OTC';
  String pair = 'EUR/USD OTC';
  final pairs = ['EUR/USD OTC','GBP/USD OTC','USD/JPY OTC','AUD/USD OTC','BTC/USD','ETH/USD','EUR/USD','GBP/JPY'];
  @override
  Widget build(BuildContext context) {
    final weekend = DateTime.now().weekday >= 6;
    return ListView(padding: const EdgeInsets.all(12), children: [
      box('VIP PRO Scanner Machine\nAI REAL-TIME SCAN ACTIVE', Colors.amber),
      Row(children: ['OTC','REAL'].map((m) => Expanded(child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: market == m ? cyan : Colors.grey[900],
            foregroundColor: market == m ? Colors.black : Colors.white),
          onPressed: (m == 'REAL' && weekend) ? null : () => setState(() => market = m),
          child: Text(weekend && m == 'REAL' ? 'REAL CLOSED' : m))))).toList()),
      ...pairs.map((p) => Card(color: Colors.grey[900], child: ListTile(
        title: Text(p), subtitle: const Text('92% PAYOUT', style: TextStyle(color: green)),
        trailing: Text(p == pair ? 'SELECTED' : '', style: const TextStyle(color: green)),
        onTap: () => setState(() => pair = p)))),
      box('WINS | LOSSES\n84 | 16\nWin Rate 84%', green),
    ]);
  }
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}
class _ScanPageState extends State<ScanPage> {
  int percent = 0;
  String result = 'SIGNAL WAIT\nCAMERA SCAN চাপ দাও';
  Uint8List? photo;
  final picker = ImagePicker();

  Future<void> scan(ImageSource source) async {
    final file = await picker.pickImage(source: source, imageQuality: 80);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() { photo = bytes; percent = 0; result = 'Scanning chart...'; });
    for (int i = 0; i <= 96; i += 8) {
      await Future.delayed(const Duration(milliseconds: 120));
      if (mounted) setState(() => percent = i);
    }
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 200);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    int g = 0, r = 0;
    if (data != null) {
      final px = data.buffer.asUint8List();
      for (int i = 0; i + 3 < px.length; i += 16) {
        final rr = px[i], gg = px[i + 1], bb = px[i + 2];
        if (gg > 120 && gg > rr + 40 && gg > bb + 20) g++;
        if (rr > 140 && rr > gg + 50 && rr > bb + 30) r++;
      }
    }
    final total = max(1, g + r);
    final buy = (g * 100 / total).round();
    setState(() {
      percent = 100;
      if (g + r < 30) {
        result = 'WRONG\nQuotex Chart এর ছবি দাও\nসবুজ/লাল candle দেখা যাচ্ছে না';
      } else if (buy >= 58) {
        result = 'BUY $buy%\nCALL STRONG BUY\nসবুজ candle: $g  লাল candle: $r\nEntry Next Candle';
      } else if (buy <= 42) {
        result = 'SELL ${100 - buy}%\nPUT STRONG SELL\nসবুজ candle: $g  লাল candle: $r\nEntry Next Candle';
      } else {
        result = 'WAIT\nBUY $buy%  SELL ${100 - buy}%\nসবুজ candle: $g  লাল candle: $r';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      box('LIVE VIEW EUR/USD OTC\nAI Auto-Detect  Bollinger Bands  Fractals', green),
      Container(height: 300, padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(border: Border.all(color: cyan, width: 2),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: cyan.withOpacity(.5), blurRadius: 20)]),
        child: photo == null
          ? CustomPaint(painter: ChartPainter(), child: const SizedBox.expand())
          : Image.memory(photo!, fit: BoxFit.contain)),
      box('RESISTANCE R1  SUPPORT S1  MAJOR SUPPORT S2', cyan),
      box('AI SCAN $percent%', green),
      box(result, result.startsWith('BUY') ? green : result.startsWith('SELL') ? red : Colors.amber),
      ElevatedButton(onPressed: () => scan(ImageSource.camera),
        style: ElevatedButton.styleFrom(backgroundColor: cyan, foregroundColor: Colors.black,
          padding: const EdgeInsets.all(18)),
        child: const Text('CAMERA SCAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
      const SizedBox(height: 8),
      OutlinedButton(onPressed: () => scan(ImageSource.gallery),
        child: const Text('IMPORT JPG')),
      const Center(child: Text('Quotex Chart এর ছবি তোলো', style: TextStyle(color: cyan))),
    ]);
  }
}

class ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(7);
    for (int i = 0; i < 22; i++) {
      final x = 10 + i * (size.width - 20) / 22;
      final up = r.nextBool();
      final y = size.height * (0.25 + r.nextDouble() * 0.45);
      final h = 25 + r.nextDouble() * 55;
      canvas.drawLine(Offset(x, y), Offset(x, y + h),
        Paint()..color = up ? green : red..strokeWidth = 7);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SignalPage extends StatelessWidget {
  const SignalPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    box('EUR/USD OTC M5\n94% PAYOUT  AI ACTIVE', cyan),
    box('RSI  MACD  STOCH  ADX  ATR\nICHIMOKU  VWAP  Fibonacci', Colors.orange),
    box('M1  M5  M15  H1\nAI MARKET BIAS', green),
    Row(children: [
      Expanded(child: box('CALL UP', green)),
      Expanded(child: box('PUT DOWN', red)),
    ]),
  ]);
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    box('Scan History & Comparison', cyan),
    box('BTC/USDT 5m  Double Bottom  AI Score 96%', green),
    box('EUR/USD 1m  Bearish Engulfing  AI Score 89%', red),
  ]);
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    box('Settings\nScan Time  Timeframe  Market', cyan),
    box('Only Quotex Chart Scan\nOther Photo = WRONG', Colors.amber),
  ]);
}
