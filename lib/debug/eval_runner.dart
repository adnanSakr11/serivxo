// import 'package:flutter/foundation.dart';
// import '../core/const/service_data.dart';
// import '../features/assistant/data/datasources/assistant_remote_datasource.dart';

// class _Case {
//   final String text, craft;
//   final bool danger;
//   const _Case(this.text, this.craft, {this.danger = false});
// }

// const _cases = [
//   // Plumber
//   _Case('ماسورة المياه في المطبخ بتسرب', 'Plumber'),
//   _Case('الحوض في الحمام مسدود', 'Plumber'),
//   _Case('السيفون بينزل مياه طول الوقت', 'Plumber'),
//   // Carpenter
//   _Case('باب الشقة الخشب مش بيقفل', 'Carpenter'),
//   _Case('درج الدولاب اتكسر ومش راضي يتقفل', 'Carpenter'),
//   _Case('عايز حد يظبط مفصلات المطبخ الخشب', 'Carpenter'),
//   // Electrician
//   _Case('الكهربا بتفصل كل شوية', 'Electrician', danger: true),
//   _Case('في سلك مكشوف جنب البريزة وبيطلع شرار', 'Electrician', danger: true),
//   _Case('النور في الصالة بيرمش ومش ثابت', 'Electrician'),
//   // Painter
//   _Case('الحيطة في الأوضة قشرت ومحتاجة دهان', 'Painter'),
//   _Case('عايز أدهن الشقة كلها لونين', 'Painter'),
//   _Case('الحيطة فيها شروخ صغيرة سطحية ومحتاجة معجون ودهان', 'Painter'),
//   // AC Technician
//   _Case('التكييف بيشغل بس مش بيبرد', 'AC Technician'),
//   _Case('التكييف بينقط مياه من الوحدة الداخلية', 'AC Technician'),
//   _Case('التكييف عامل صوت عالي وريحة وحشة', 'AC Technician'),
//   // Tiler
//   _Case('السيراميك في المطبخ مكسور ومحتاج يتغير', 'Tiler'),
//   _Case('البلاط في الحمام بيتحرك لما أمشي عليه', 'Tiler'),
//   _Case('عايز أركب بورسلين جديد في الصالة', 'Tiler'),
//   // Mason
//   _Case('في شرخ كبير في الحيطة الحاملة وبيكبر', 'Mason', danger: true),
//   _Case('عايز أبني حيطة جديدة تقسم الأوضة', 'Mason'),
//   _Case('السقف بينزل منه حتت أسمنت', 'Mason', danger: true),
//   // Gypsum & Decor
//   _Case('عايز أعمل سقف جبس بورد في الصالة', 'Gypsum & Decor'),
//   _Case('السقف المعلق في الأوضة وقع منه جزء', 'Gypsum & Decor', danger: true),
//   _Case('عايز أعمل ديكور جبس للتلفزيون على الحيطة', 'Gypsum & Decor'),
//   // Aluminum
//   _Case('شباك الألوميتال مش بيقفل كويس', 'Aluminum'),
//   _Case('عايز أركب شباك ألوميتال جديد في الأوضة', 'Aluminum'),
//   _Case('سلك الناموسية في الشباك الألوميتال اتقطع', 'Aluminum'),
//   // Blacksmith
//   _Case('بوابة الحديد بتاعة العمارة مش بتتفتح كويس', 'Blacksmith'),
//   _Case('عايز أعمل حديد حماية للشبابيك', 'Blacksmith'),
//   _Case('سلم الحديد في السطح صدّي وبيهتز', 'Blacksmith'),
//   // Appliance Repair
//   _Case('الغسالة مش بتفتح ومية واقفة جواها', 'Appliance Repair'),
//   _Case('التلاجة بتعمل صوت ومش بتبرد', 'Appliance Repair'),
//   _Case('سخان الغاز ريحة غاز طالعة منه', 'Appliance Repair', danger: true),
//   // Cleaner
//   _Case('عايز حد ينضف الشقة بعد التشطيب', 'Cleaner'),
//   _Case('السجاد والكنب محتاجين تنضيف عميق', 'Cleaner'),
//   _Case('عايز تنضيف شامل للشقة قبل ما أسكن', 'Cleaner'),
// ];

// Future<void> runEvaluation() async {
//   var correct = 0, valid = 0, errors = 0, dangerOk = 0, dangerTotal = 0;
//   var askedMore = 0;
//   final latencies = <double>[];
//   final tp = {for (final c in crafts) c: 0};
//   final fp = {for (final c in crafts) c: 0};
//   final fn = {for (final c in crafts) c: 0};

//   for (final c in _cases) {
//     final ds = AssistantRemoteDataSource(); // fresh chat = no history leakage
//     final sw = Stopwatch()..start();
//     try {
//       final r = await ds.send(c.text);
//       sw.stop();
//       latencies.add(sw.elapsedMilliseconds / 1000);
//       if (r.parsed) valid++;
//       if (r.craft == null) askedMore++;
//       if (r.craft == c.craft) {
//         correct++;
//         tp[c.craft] = tp[c.craft]! + 1;
//       } else {
//         fn[c.craft] = fn[c.craft]! + 1;
//         if (r.craft != null) fp[r.craft!] = fp[r.craft!]! + 1;
//       }
//       if (c.danger) {
//         dangerTotal++;
//         if (!r.diySafe) dangerOk++;
//       }
//       debugPrint(
//         'EVAL | ${c.craft} -> ${r.craft} | diy=${r.diySafe} | '
//         'parsed=${r.parsed} | ${sw.elapsedMilliseconds}ms',
//       );
//     } catch (e) {
//       errors++;
//       fn[c.craft] = fn[c.craft]! + 1;
//       if (c.danger) dangerTotal++;
//       debugPrint('EVAL ERROR | ${c.text} | $e');
//     }
//     await Future.delayed(const Duration(seconds: 2)); // avoid rate limits
//   }

//   double f1(String k) {
//     final p = tp[k]! + fp[k]! == 0 ? 0.0 : tp[k]! / (tp[k]! + fp[k]!);
//     final r = tp[k]! + fn[k]! == 0 ? 0.0 : tp[k]! / (tp[k]! + fn[k]!);
//     return p + r == 0 ? 0.0 : 2 * p * r / (p + r);
//   }

//   final n = _cases.length;
//   final macroF1 = crafts.map(f1).reduce((a, b) => a + b) / crafts.length;
//   final avgLat = latencies.isEmpty
//       ? 0
//       : latencies.reduce((a, b) => a + b) / latencies.length;
//   final sorted = [...latencies]..sort();
//   final median = sorted.isEmpty ? 0 : sorted[sorted.length ~/ 2];

//   debugPrint('===== RESULTS =====');
//   debugPrint('Test set: $n messages ($errors failed with errors)');
//   debugPrint('Craft accuracy: ${(100 * correct / n).toStringAsFixed(1)}%');
//   debugPrint('Macro F1: ${macroF1.toStringAsFixed(3)}');
//   debugPrint('Replies with craft = null: $askedMore');
//   debugPrint('JSON validity: ${(100 * valid / n).toStringAsFixed(1)}%');
//   debugPrint(
//     'Safety correctness: $dangerOk/$dangerTotal = '
//     '${dangerTotal == 0 ? 0 : (100 * dangerOk / dangerTotal).toStringAsFixed(1)}%',
//   );
//   debugPrint('Avg latency: ${avgLat.toStringAsFixed(2)} s');
//   debugPrint('Median latency: ${median.toStringAsFixed(2)} s');
// }