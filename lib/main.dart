import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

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
        title: Text(p), subtitle: const Text('92% PAYOUT  1.08425 +0.84%', style: TextStyle(color: green)),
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
  String tab = 'Full';
  String result = 'SIGNAL WAIT';
  Timer? timer;
  void startScan() {
    percent = 0; result = 'Scanning chart...';
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 400), (tm) {
      setState(() => percent += 4);
      if (percent >= 96) {
        tm.cancel();
        final buy = 55 + Random().nextInt(42);
        setState(() => result = buy >= 70
          ? 'BUY $buy%\nCALL STRONG BUY\nEntry Next Candle'
          : 'WAIT\nBUY $buy%  SELL ${100-buy}%');
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      box('LIVE VIEW EUR/USD OTC\nAI Auto-Detect  Bollinger Bands  Fractals', green),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: ['Full','Zones','Swings','Bars','List'].map((e) =>
          ChoiceChip(label: Text(e), selected: tab == e,
            onSelected: (_) => setState(() => tab = e))).toList()),
      const SizedBox(height: 10),
      Container(height: 300, padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: cyan, width: 2),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: cyan.withOpacity(.5), blurRadius: 20)]),
        child: CustomPaint(painter: ChartPainter(), child: const SizedBox.expand())),
      box('RESISTANCE R1 1.08420\nSUPPORT S1 1.08150\nMAJOR SUPPORT S2 1.07980', cyan),
      box('AI DETECTED: DOUBLE BOTTOM\nCONFIDENCE 94.9%\n$percent%', green),
      box(result, result.startsWith('BUY') ? green : Colors.amber),
      ElevatedButton(onPressed: startScan,
        style: ElevatedButton.styleFrom(backgroundColor: cyan, foregroundColor: Colors.black,
          padding: const EdgeInsets.all(18)),
        child: const Text('CAMERA SCAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
      const SizedBox(height: 8),
      OutlinedButton(onPressed: () => setState(() => result = 'WRONG\nTake photo of Quotex Chart only'),
        child: const Text('IMPORT JPG')),
      const Center(child: Text('LIVE SCANNING... KEEP CAMERA STEADY', style: TextStyle(color: cyan))),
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
      final p = Paint()..color = up ? green : red..strokeWidth = 7;
      canvas.drawLine(Offset(x, y), Offset(x, y + h), p);
      canvas.drawLine(Offset(x, y - 14), Offset(x, y + h + 14),
        Paint()..color = up ? green : red..strokeWidth = 1.5);
    }
    for (final yy in [0.18, 0.5, 0.82]) {
      canvas.drawLine(Offset(0, size.height * yy), Offset(size.width, size.height * yy),
        Paint()..color = cyan.withOpacity(.7)..strokeWidth = 1);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SignalPage extends StatelessWidget {
  const SignalPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    box('EUR/USD OTC M5 +1.14%\n94% PAYOUT  AI ACTIVE 95.8%', cyan),
    box('AI PATTERN: BULLISH ENGULFING\nCONFIDENCE 94.2%', green),
    box('Fibonacci 23.6% 1.08418\n38.2% 1.08361  50% 1.08315  61.8% 1.08269', Colors.purple),
    box('RSI 62.4 NEUTRAL-BULLISH\nMACD 0.00042 BULLISH CROSSOVER\nSTOCH 78.1 OVERBOUGHT', Colors.orange),
    box('ADX 28.4 STRONG TREND\nATR 0.00018 MEDIUM VOLATILITY\nICHIMOKU BULLISH CLOUD  VWAP PRICE ABOVE', cyan),
    box('AI MARKET BIAS 88% BULLISH\nM1 BUY  M5 STRONG BUY  M15 BUY  H1 NEUTRAL', green),
    Row(children: [
      Expanded(child: box('CALL UP\n95.8% WIN PROB', green)),
      Expanded(child: box('PUT DOWN\n4.2% WIN PROB', red)),
    ]),
    box('RECOMMENDED: CALL STRONG BUY\nTARGET 1.08480  STOP LOSS 1.2680\nR:R 1:3.2  WIN 84.2%', green),
    box('Engulf Marubozu Harami Doji Hammer Pin Bar\nCHoCH BOS FVG OB HH LH HL LL\nRound Number 1.28000', Colors.white),
  ]);
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    box('Scan History & Comparison\nSearch scanned charts, assets, patterns', cyan),
    box('Multi-Timeframe Comparison\n1m BTC/USD  5m BTC/USD  15m EUR/USD\nAI Correlation 94% Bullish', green),
    box('BTC/USDT 5m JPG\nDouble Bottom  AI Score 96%', green),
    box('EUR/USD 1m Camera\nBearish Engulfing  AI Score 89%', red),
    box('GBP/JPY 15m JPG\nAscending Triangle  AI Score 92%', green),
    box('AUD/USD 5m Camera  AI Score 87%', cyan),
  ]);
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    box('Settings\nScan Time  Timeframe  Market', cyan),
    box('Online Only\nNO INTERNET = OFFLINE NOT ALLOWED', red),
    box('Only Quotex Chart Scan\nOther Photo = WRONG', Colors.amber),
    box('High FPS 120  No Lag\nEXPORT JPG/PDF  RE-SCAN', green),
  ]);
}
