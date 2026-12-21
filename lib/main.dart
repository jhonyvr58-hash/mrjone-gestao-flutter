import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

typedef JsonMap = Map<String, dynamic>;
typedef IntMap = Map<String, int>;

const String kFirebaseDbUrl =
    'https://barbeariamrjone-f3e8a-default-rtdb.firebaseio.com';
const Duration kHttpTimeout = Duration(seconds: 12);

const String kDefaultAdminPass = '1234';
const String kPrefAdminPass = 'mrjone_admin_pass';
const String kPrefLoggedIn = 'mrjone_logged_in';
const String kPrefKnownBookingKeys = 'mrjone_known_booking_keys';
const String kPrefSentExpiryReminders = 'mrjone_sent_expiry_reminders_v1';
const String kPrefExpediente = 'mrjone_expediente_v1';
const String kPrefPauses = 'mrjone_pauses_v1';
const String kPrefGridServiceDuration = 'mrjone_grid_service_duration_v2';
const String kPrefBarbersSeeded = 'mrjone_barbers_seeded_v1';

final Map<String, JsonMap> kDefaultExpediente = {
  '1': {
    'name': 'Segunda',
    'ativo': true,
    't1Inicio': '09:00',
    't1Fim': '12:00',
    't2Ativo': true,
    't2Inicio': '14:00',
    't2Fim': '19:00',
  },
  '2': {
    'name': 'Terça',
    'ativo': true,
    't1Inicio': '09:00',
    't1Fim': '12:00',
    't2Ativo': true,
    't2Inicio': '14:00',
    't2Fim': '19:00',
  },
  '3': {
    'name': 'Quarta',
    'ativo': true,
    't1Inicio': '09:00',
    't1Fim': '12:00',
    't2Ativo': true,
    't2Inicio': '14:00',
    't2Fim': '19:00',
  },
  '4': {
    'name': 'Quinta',
    'ativo': true,
    't1Inicio': '09:00',
    't1Fim': '12:00',
    't2Ativo': true,
    't2Inicio': '14:00',
    't2Fim': '19:00',
  },
  '5': {
    'name': 'Sexta',
    'ativo': true,
    't1Inicio': '08:00',
    't1Fim': '12:00',
    't2Ativo': true,
    't2Inicio': '14:00',
    't2Fim': '20:00',
  },
  '6': {
    'name': 'Sábado',
    'ativo': true,
    't1Inicio': '08:00',
    't1Fim': '12:00',
    't2Ativo': true,
    't2Inicio': '14:00',
    't2Fim': '20:00',
  },
  '0': {
    'name': 'Domingo',
    'ativo': true,
    't1Inicio': '08:00',
    't1Fim': '14:00',
    't2Ativo': false,
    't2Inicio': '14:00',
    't2Fim': '18:00',
  },
};

final List<JsonMap> kDefaultServices = [
  {
    'id': 'def_srv_1',
    'name': 'Cabelo e Barba',
    'category': 'Combos',
    'price': 65.0,
    'duration': 50,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
  {
    'id': 'def_srv_2',
    'name': 'Cabelo Disfarçado / Degradê',
    'category': 'Cortes',
    'price': 40.0,
    'duration': 40,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
  {
    'id': 'def_srv_3',
    'name': 'Máquina (Pente Só)',
    'category': 'Cortes',
    'price': 35.0,
    'duration': 30,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
  {
    'id': 'def_srv_4',
    'name': 'Barba',
    'category': 'Barba & Acabamentos',
    'price': 30.0,
    'duration': 20,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
  {
    'id': 'def_srv_5',
    'name': 'Sobrancelha',
    'category': 'Barba & Acabamentos',
    'price': 8.0,
    'duration': 10,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
  {
    'id': 'def_srv_6',
    'name': 'Pé de Cabelo',
    'category': 'Barba & Acabamentos',
    'price': 10.0,
    'duration': 15,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
        'id': 'def_srv_7',
    'name': 'Pigmentação',
    'category': 'Barba & Acabamentos',
    'price': 15.0,
    'duration': 15,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
  {
    'id': 'def_srv_8',
    'name': 'Platinado ou Luzes + Corte',
    'category': 'Química',
    'price': 100.0,
    'duration': 60,
    'isPlan': false,
    'sessionsPerMonth': 1,
    'active': true,
  },
];

final List<JsonMap> kDefaultPlans = [
  {
    'id': 'def_pln_1',
    'name': 'Plano Mensal: Cabelo e Barba',
    'category': 'Planos Mensais',
    'price': 150.0,
    'duration': 50,
    'isPlan': true,
    'sessionsPerMonth': 4,
    'active': true,
  },
  {
    'id': 'def_pln_2',
    'name': 'Plano Mensal: Cabelo',
    'category': 'Planos Mensais',
    'price': 110.0,
    'duration': 40,
    'isPlan': true,
    'sessionsPerMonth': 4,
    'active': true,
  },
  {
    'id': 'def_pln_3',
    'name': 'Plano Mensal: Barba',
    'category': 'Planos Mensais',
    'price': 75.0,
    'duration': 20,
    'isPlan': true,
    'sessionsPerMonth': 4,
    'active': true,
  },
];

final List<JsonMap> kDefaultBarbers = [
  {
    'id': 'def_brb_jhonny',
    'name': 'Jhonny',
    'role': 'Proprietário / Barbeiro',
    'commission': 100.0,
    'active': true,
  },
  {
    'id': 'def_brb_marcelo',
    'name': 'Marcelo',
    'role': 'Barbeiro',
    'commission': 50.0,
    'active': true,
  },
];

final FlutterLocalNotificationsPlugin kNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<http.Response> _rtdbGet(String path) async {
  try {
    return await http
        .get(Uri.parse('$kFirebaseDbUrl$path'))
        .timeout(kHttpTimeout);
  } catch (_) {
    return http.Response('null', 500);
  }
}

Future<void> _rtdbPut(String path, Object body) async {
  try {
    await http
        .put(
          Uri.parse('$kFirebaseDbUrl$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(kHttpTimeout);
  } catch (_) {}
}

Future<void> _rtdbPatch(String path, JsonMap body) async {
  try {
    await http
        .patch(
          Uri.parse('$kFirebaseDbUrl$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(kHttpTimeout);
  } catch (_) {}
}

Future<void> _rtdbDelete(String path) async {
  try {
    await http.delete(Uri.parse('$kFirebaseDbUrl$path')).timeout(kHttpTimeout);
  } catch (_) {}
}

double _parseMoneyValueShared(dynamic raw) {
  if (raw == null) return 0.0;
  if (raw is num) return raw.toDouble();
  final clean = raw
      .toString()
      .replaceAll('R\$', '')
      .replaceAll('r\$', '')
      .replaceAll(' ', '')
      .replaceAll(',', '.')
      .replaceAll(RegExp(r'[^0-9\.\-]'), '');
  return double.tryParse(clean) ?? 0.0;
}

String _normalizePhoneShared(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length >= 10 && !digits.startsWith('55')) {
    return '55$digits';
  }
  return digits;
}

String _normalizeNameShared(String raw) {
  return raw
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[áàâãä]'), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[íìîï]'), 'i')
      .replaceAll(RegExp(r'[óòôõö]'), 'o')
      .replaceAll(RegExp(r'[úùûü]'), 'u')
      .replaceAll(RegExp(r'[ç]'), 'c')
      .replaceAll(RegExp(r'\s+'), ' ');
}

String _canonicalBarberKeyShared(String raw) {
  final n = _normalizeNameShared(raw).replaceAll('.', '').trim();
  if (n.isEmpty ||
      n == 'jone' ||
      n == 'mr jone' ||
      n == 'mrjone' ||
      n == 'jhonny' ||
            n == 'jony' ||
      n == 'jonny' ||
      n == 'sem preferencia' ||
      n == 'qualquer' ||
      n == 'barbearia mr jone') {
    return 'jhonny';
  }
  return n;
}

String _extractBookingDateRaw(Map b) {
  for (final k in [
    'dateLabel',
    'date',
    'data',
    'dia',
    'bookingDate',
    'selectedDate',
    'dataAgendamento',
    'day',
  ]) {
    final val = b[k];
    if (val == null) continue;
    if (val is int) {
      final dt = DateTime.fromMillisecondsSinceEpoch(
        val < 100000000000 ? val * 1000 : val,
      );
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }
    final v = val.toString().trim();
    if (v.isNotEmpty) return v;
  }
  final parentHint = (b['_parentDateHint'] ?? '').toString().trim();
  if (parentHint.isNotEmpty) return parentHint;

  final created = (b['createdAt'] ?? b['timestamp'] ?? '').toString().trim();
  if (created.isNotEmpty) {
    final dt = DateTime.tryParse(created);
    if (dt != null) {
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }
  }
  return '';
}

String _extractBookingTimeRaw(Map b) {
  for (final k in [
    'time',
    'hora',
    'horario',
    'slot',
    'startTime',
    'horaInicio',
    'selectedTime',
    'timeSlot',
  ]) {
    final v = (b[k] ?? '').toString().trim();
    if (v.isNotEmpty) {
      final match = RegExp(r'(\d{1,2}[:hH]\d{2})').firstMatch(v);
      if (match != null) {
        return match.group(1)!.replaceAll(RegExp(r'[hH]'), ':');
      }
      return v;
    }
  }
  return '';
}

String _extractBookingClientName(Map b) {
  for (final k in [
    'clientName',
    'name',
    'cliente',
    'nome',
    'customerName',
    'userName',
    'nomeCliente',
  ]) {
    final v = (b[k] ?? '').toString().trim();
    if (v.isNotEmpty) return v;
  }
  if (b['client'] is Map) {
    final nested = (b['client']['name'] ?? b['client']['nome'] ?? '')
        .toString()
        .trim();
    if (nested.isNotEmpty) return nested;
  }
  return 'Cliente Site';
}

String _extractBookingClientPhone(Map b) {
  for (final k in [
    'clientPhone',
    'phone',
    'telefone',
    'whatsapp',
    'fone',
    'celular',
    'tel',
    'contact',
  ]) {
    final v = (b[k] ?? '').toString().trim();
    if (v.isNotEmpty) return v;
  }
  if (b['client'] is Map) {
    final nested = (b['client']['phone'] ?? b['client']['whatsapp'] ?? '')
        .toString()
        .trim();
    if (nested.isNotEmpty) return nested;
  }
  return '';
}

String _extractBookingBarberRaw(Map b) {
  for (final k in [
    'barberName',
    'barber',
    'barbeiro',
    'profissional',
    'professional',
    'staff',
  ]) {
    final v = (b[k] ?? '').toString().trim();
    if (v.isNotEmpty) return v;
  }
  return 'Jhonny';
}

String _normalizeTimeShared(String raw) {
  final cleanInput = raw.trim().replaceAll(RegExp(r'[hH]'), ':');
  final match = RegExp(r'(\d{1,2}:\d{2})').firstMatch(cleanInput);
  final clean = match != null ? match.group(1)! : cleanInput;
  final parts = clean.split(':');
  if (parts.length >= 2) {
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h != null && m != null) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }
  }
  return clean.toLowerCase();
}

String _normalizeDateShared(String raw) {
  final parsed = _parseDateShared(raw);
  if (parsed != null) {
    return _formatDateBRShared(parsed);
  }
  return raw.trim().toLowerCase();
}

DateTime? _parseDateShared(String raw) {
  final clean = raw.trim();
  if (clean.isEmpty) return null;
      final brMatch = RegExp(r'(\d{1,2})[/\-\.](\d{1,2})[/\-\.](\d{2,4})')
      .firstMatch(clean);
  if (brMatch != null) {
    final p1 = int.tryParse(brMatch.group(1)!);
    final p2 = int.tryParse(brMatch.group(2)!);
    int? p3 = int.tryParse(brMatch.group(3)!);
    if (p1 != null && p2 != null && p3 != null) {
      if (brMatch.group(1)!.length == 4) {
        return DateTime(p1, p2, p3);
      }
      if (p3 < 100) p3 += 2000;
      return DateTime(p3, p2, p1);
    }
  }

  final shortBr = RegExp(r'(\d{1,2})/(\d{1,2})').firstMatch(clean);
  if (shortBr != null) {
    final d = int.tryParse(shortBr.group(1)!);
    final m = int.tryParse(shortBr.group(2)!);
    if (d != null && m != null) {
      return DateTime(DateTime.now().year, m, d);
    }
  }

  final iso = DateTime.tryParse(clean);
  if (iso != null) {
    return DateTime(iso.year, iso.month, iso.day);
  }
  return null;
}

String _formatDateBRShared(DateTime dt) {
  final dd = dt.day.toString().padLeft(2, '0');
  final mm = dt.month.toString().padLeft(2, '0');
  return '$dd/$mm/${dt.year}';
}

bool _looksLikeBookingLeaf(Map m) {
  final hasTime = _extractBookingTimeRaw(m).isNotEmpty;
  final hasClientOrDate = m.containsKey('clientName') ||
      m.containsKey('name') ||
      m.containsKey('cliente') ||
      m.containsKey('nome') ||
      m.containsKey('date') ||
      m.containsKey('dateLabel') ||
      m.containsKey('data') ||
      m.containsKey('serviceName') ||
      m.containsKey('service');
  return hasTime && hasClientOrDate;
}

void _collectBookingLeavesRecursive(
  dynamic node,
  List<JsonMap> out, {
  String pathPrefix = '',
  String parentDateHint = '',
  String sourceNode = 'bookings',
}) {
  if (node is Map) {
    if (_looksLikeBookingLeaf(node)) {
      final item = JsonMap.from(node);
      final keyId = pathPrefix.isNotEmpty
          ? pathPrefix
          : (item['id'] ??
                  item['bookingId'] ??
                  'site_${DateTime.now().millisecondsSinceEpoch}')
              .toString();
      item['firebaseKey'] = keyId;
      item['_sourceNode'] = sourceNode;
      if (parentDateHint.isNotEmpty &&
          (item['_parentDateHint'] ?? '').toString().isEmpty) {
        item['_parentDateHint'] = parentDateHint;
      }
      out.add(item);
      return;
    }

    node.forEach((k, v) {
      final kStr = k.toString();
      final nextDateHint = _parseDateShared(kStr) != null
          ? _formatDateBRShared(_parseDateShared(kStr)!)
          : parentDateHint;
      final nextPath = pathPrefix.isEmpty ? kStr : '$pathPrefix/$kStr';
      _collectBookingLeavesRecursive(
        v,
        out,
        pathPrefix: nextPath,
        parentDateHint: nextDateHint,
        sourceNode: sourceNode,
      );
    });
  } else if (node is List) {
    for (int i = 0; i < node.length; i++) {
      final nextPath = pathPrefix.isEmpty ? '$i' : '$pathPrefix/$i';
      _collectBookingLeavesRecursive(
        node[i],
        out,
        pathPrefix: nextPath,
        parentDateHint: parentDateHint,
        sourceNode: sourceNode,
      );
    }
  }
}

int _sharedTimeToMin(String raw) {
  final norm = _normalizeTimeShared(raw);
  final parts = norm.split(':');
  if (parts.length < 2) return -1;
  final h = int.tryParse(parts[0]) ?? -1;
  final m = int.tryParse(parts[1]) ?? -1;
  if (h < 0 || m < 0) return -1;
  return h * 60 + m;
}

String _bookingDedupeKey(Map b, String firebaseKey) {
  final date = _normalizeDateShared(_extractBookingDateRaw(b));
  final time = _normalizeTimeShared(_extractBookingTimeRaw(b));
  final barber = _canonicalBarberKeyShared(_extractBookingBarberRaw(b));

  if (date.isNotEmpty && time.isNotEmpty) {
    return 'slot:$date|$time|$barber';
  }

  final explicitId = (b['bookingId'] ?? b['clientBookingId'] ?? b['uid'] ?? '')
      .toString()
      .trim();
  if (explicitId.isNotEmpty) {
    return 'id:${explicitId.toLowerCase()}';
  }

  return 'fb:$firebaseKey';
}

int _bookingStatusPriority(Map b) {
  final st = (b['status'] ?? 'confirmado').toString().trim().toLowerCase();
  int score = 0;
  if (st == 'concluído' || st == 'concluido') score += 40;
  if (st == 'confirmado') score += 30;
  if (st == 'não concluído' || st == 'nao concluido') score += 20;
  if (st == 'cancelado' || st == 'cancelada') score += 10;

  final val = _parseMoneyValueShared(b['price'] ?? b['total'] ?? 0);
  if (val > 0) score += 5;
  if (b['items'] is List && (b['items'] as List).isNotEmpty) score += 5;
  if (_extractBookingClientPhone(b).isNotEmpty) score += 3;
  return score;
}

List<JsonMap> _deduplicateBookingsList(List<JsonMap> rawItems) {
  final Map<String, JsonMap> byDedupe = {};
    ```dart
          existing['phone'] = _extractBookingClientPhone(item);
        }
        existing['_mergedFirebaseKeys'] = mergedKeys;
      }
    }
  }

  final sorted = byDedupe.values.toList();
  sorted.sort((a, b) {
    final da = _parseDateShared(_extractBookingDateRaw(a)) ?? DateTime(1970);
    final db = _parseDateShared(_extractBookingDateRaw(b)) ?? DateTime(1970);
    if (da != db) return db.compareTo(da);
    final ta = _sharedTimeToMin(_extractBookingTimeRaw(a));
    final tb = _sharedTimeToMin(_extractBookingTimeRaw(b));
    if (ta != tb) return ta.compareTo(tb);
    return _bookingStatusPriority(b).compareTo(_bookingStatusPriority(a));
  });

  final List<JsonMap> nonOverlapping = [];
  for (final candidate in sorted) {
    final st =
        (candidate['status'] ?? 'confirmado').toString().trim().toLowerCase();
    if (st == 'cancelado' || st == 'cancelada') {
      nonOverlapping.add(candidate);
      continue;
    }

    final cDate = _normalizeDateShared(_extractBookingDateRaw(candidate));
    final cBarber =
        _canonicalBarberKeyShared(_extractBookingBarberRaw(candidate));
    final cStart = _sharedTimeToMin(_extractBookingTimeRaw(candidate));
    final cDur = int.tryParse('${candidate['duration'] ?? 40}') ?? 40;
    final cEnd = cStart + (cDur > 0 ? cDur : 40);

    if (cDate.isEmpty || cStart < 0) {
      nonOverlapping.add(candidate);
      continue;
    }

    final conflictIdx = nonOverlapping.indexWhere((kept) {
      final kSt =
          (kept['status'] ?? 'confirmado').toString().trim().toLowerCase();
      if (kSt == 'cancelado' || kSt == 'cancelada') return false;
      final kDate = _normalizeDateShared(_extractBookingDateRaw(kept));
      final kBarber =
          _canonicalBarberKeyShared(_extractBookingBarberRaw(kept));
      if (kDate != cDate || kBarber != cBarber) return false;
      final kStart = _sharedTimeToMin(_extractBookingTimeRaw(kept));
      final kDur = int.tryParse('${kept['duration'] ?? 40}') ?? 40;
      final kEnd = kStart + (kDur > 0 ? kDur : 40);
      return cStart < kEnd && cEnd > kStart;
    });

    if (conflictIdx == -1) {
      nonOverlapping.add(candidate);
    } else {
      final kept = nonOverlapping[conflictIdx];
      final keptKeys = (kept['_mergedFirebaseKeys'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [];
      final candKeys = (candidate['_mergedFirebaseKeys'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [];
      kept['_mergedFirebaseKeys'] = {...keptKeys, ...candKeys}.toList();
    }
  }

  return nonOverlapping;
}

Future<List<JsonMap>> _fetchAllBookingsFromRemote() async {
  final List<JsonMap> rawCollected = [];
  final ts = DateTime.now().millisecondsSinceEpoch;

  final endpoints = [
    {'node': 'bookings', 'path': '/bookings.json?t=$ts'},
    {'node': 'site_bookings', 'path': '/site_bookings.json?t=$ts'},
    {'node': 'agendamentos', 'path': '/agendamentos.json?t=$ts'},
  ];

  final responses = await Future.wait(
    endpoints.map((e) => _rtdbGet(e['path']!)),
  );

  for (int i = 0; i < responses.length; i++) {
    final res = responses[i];
    final nodeName = endpoints[i]['node']!;
    if (res.statusCode == 200 && res.body != 'null' && res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(res.body);
        _collectBookingLeavesRecursive(
          decoded,
          rawCollected,
          sourceNode: nodeName,
        );
      } catch (_) {}
    }
  }

  final deduped = _deduplicateBookingsList(rawCollected);

  for (final item in deduped) {
    if (item['_sourceNode'] != 'bookings') {
      final normDate = _normalizeDateShared(_extractBookingDateRaw(item));
      final normTime = _normalizeTimeShared(_extractBookingTimeRaw(item));
      final clientName = _extractBookingClientName(item);
      final normPhone = _normalizePhoneShared(_extractBookingClientPhone(item));
      final barberRaw = _extractBookingBarberRaw(item);

      final mirrorId =
          'site_${normDate.replaceAll('/', '')}_${normTime.replaceAll(':', '')}_${_canonicalBarberKeyShared(barberRaw)}';

      final mirrorPayload = {
        ...item,
        'firebaseKey': mirrorId,
        'clientName': clientName,
        'clientPhone': normPhone,
        'phone': normPhone,
                  'dateLabel': normDate,
        'date': normDate,
        'time': normTime,
        'barberName': barberRaw,
        'status': (item['status'] ?? 'confirmado').toString(),
        'source': 'site_sync',
      };
      mirrorPayload.remove('_sourceNode');
      mirrorPayload.remove('_mergedFirebaseKeys');

      unawaited(_rtdbPut('/bookings/$mirrorId.json', mirrorPayload));
      item['firebaseKey'] = mirrorId;
    }
  }

  return deduped;
}

Future<void> _initNotifications() async {
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings =
      InitializationSettings(android: androidSettings);

  await kNotificationsPlugin.initialize(initSettings);

  final androidImpl = kNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  const AndroidNotificationChannel bgChannel = AndroidNotificationChannel(
    'mrjone_bg_monitor',
    'Monitoramento Mr Jone',
    description: 'Mantém a monitorização ativa mesmo com o app fechado',
    importance: Importance.low,
    playSound: false,
    enableVibration: false,
  );

  const AndroidNotificationChannel bookingsChannel = AndroidNotificationChannel(
    'mrjone_bookings_channel',
    'Novos Agendamentos e Planos',
    description: 'Avisos de novos agendamentos e vencimentos de planos',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  await androidImpl?.createNotificationChannel(bgChannel);
  await androidImpl?.createNotificationChannel(bookingsChannel);
  await androidImpl?.requestNotificationsPermission();
}

Future<void> _showBookingNotification(
  String title,
  String body,
  int id, {
  bool ongoing = false,
}) async {
  final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    ongoing ? 'mrjone_bg_monitor' : 'mrjone_bookings_channel',
    ongoing ? 'Monitoramento Mr Jone' : 'Novos Agendamentos e Planos',
    channelDescription: ongoing
        ? 'Mantém a monitorização ativa mesmo com o app fechado'
        : 'Avisos de novos agendamentos e vencimentos de planos',
    importance: ongoing ? Importance.low : Importance.max,
    priority: ongoing ? Priority.low : Priority.high,
    playSound: !ongoing,
    enableVibration: !ongoing,
    ongoing: ongoing,
  );

  final NotificationDetails details =
      NotificationDetails(android: androidDetails);

  await kNotificationsPlugin.show(id, title, body, details);
}

Future<void> _upsertClientRemote({
  required String name,
  required String phone,
  String? bookingDate,
  String? bookingTime,
  bool incrementCount = false,
}) async {
  final cleanName = name.trim();
  final normPhone = _normalizePhoneShared(phone);
  if (cleanName.isEmpty && normPhone.isEmpty) return;

  try {
    final cliRes = await _rtdbGet('/clients.json');
    String? existingKey;
    Map existingData = {};

    if (cliRes.statusCode == 200 && cliRes.body != 'null') {
      final d = jsonDecode(cliRes.body);
      if (d is Map) {
        for (final entry in d.entries) {
          if (entry.value is! Map) continue;
          final c = entry.value as Map;
          final cPhone = _normalizePhoneShared((c['phone'] ?? '').toString());
          final cName = _normalizeNameShared((c['name'] ?? '').toString());
          if ((normPhone.isNotEmpty && cPhone == normPhone) ||
              (cleanName.isNotEmpty &&
                  cName == _normalizeNameShared(cleanName))) {
            existingKey = entry.key.toString();
            existingData = Map.from(c);
            break;
          }
        }
      }
    }

    final int prevBookings =
        int.tryParse('${existingData['totalBookings'] ?? 0}') ?? 0;

    final finalName = cleanName.isNotEmpty
        ? cleanName
        : (existingData['name'] ?? 'Cliente').toString();
    final finalPhone = normPhone.isNotEmpty
        ? normPhone
        : (existingData['phone'] ?? phone).toString();

    final JsonMap payload = {
      'name': finalName,
      'phone': finalPhone,
      'lastBookingDate': (bookingDate != null && bookingDate.isNotEmpty)
          ? bookingDate
          : (existingData['lastBookingDate'] ?? '').toString(),
      'lastBookingTime': (bookingTime != null && bookingTime.isNotEmpty)
          ? bookingTime
          : (existingData['lastBookingTime'] ?? '').toString(),
      'totalBookings': incrementCount ? prevBookings + 1 : prevBookings,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (existingKey != null && existingKey.isNotEmpty) {
      await _rtdbPatch('/clients/$existingKey.json', payload);
    } else {
      payload['createdAt'] = DateTime.now().toIso8601String();
      payload['totalBookings'] = incrementCount ? 1 : 0;
      await _rtdbPut(
        '/clients/cli_${DateTime.now().millisecondsSinceEpoch}.json',
        payload,
      );
    }

    if (finalPhone.isNotEmpty) {
      await _rtdbPut(
        '/site_clients_lookup/byPhone/$finalPhone.json',
        {
          'name': finalName,
          'phone': finalPhone,
          'updatedAt': DateTime.now().toIso8601String(),
                    },
      );
    }
    final nameKey = _normalizeNameShared(finalName).replaceAll(' ', '_');
    if (nameKey.isNotEmpty && finalPhone.isNotEmpty) {
      await _rtdbPut(
        '/site_clients_lookup/byName/$nameKey.json',
        {
          'name': finalName,
          'phone': finalPhone,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
    }
  } catch (_) {}
}

Future<void> _syncPlanRulesToSiteRemote() async {
  try {
    final memRes = await _rtdbGet('/plan_members.json');
    if (memRes.statusCode != 200 || memRes.body == 'null') return;

    final decoded = jsonDecode(memRes.body);
    if (decoded is! Map) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final JsonMap siteIndexByPhone = {};
    final JsonMap siteIndexByName = {};

    for (final entry in decoded.entries) {
      if (entry.value is! Map) continue;
      final key = entry.key.toString();
      final m = JsonMap.from(entry.value as Map);
      final expDt = _parseDateShared((m['expiresAt'] ?? '').toString());
      final bool isExpired = expDt != null && expDt.isBefore(today);
      final bool isActive = (m['active'] != false) && !isExpired;

      final String allowedMode = isActive ? 'plan_only' : 'avulso_only';
      final bool blockAvulso = isActive;

      await _rtdbPatch('/plan_members/$key.json', {
        'isExpired': isExpired,
        'isValidNow': isActive,
        'blockAvulsoOnSite': blockAvulso,
        'allowedModeOnSite': allowedMode,
        'lastCheckedAt': DateTime.now().toIso8601String(),
      });

      final normPhone = _normalizePhoneShared((m['phone'] ?? '').toString());
      final normName = _normalizeNameShared((m['clientName'] ?? '').toString());
      final ruleObj = {
        'memberId': key,
        'clientName': (m['clientName'] ?? '').toString(),
        'phone': normPhone,
        'planId': (m['planId'] ?? '').toString(),
        'planName': (m['planName'] ?? '').toString(),
        'planPrice': m['planPrice'] ?? 0,
        'expiresAt': (m['expiresAt'] ?? '').toString(),
        'isValidNow': isActive,
        'blockAvulso': blockAvulso,
        'allowedMode': allowedMode,
      };
      if (normPhone.isNotEmpty) siteIndexByPhone[normPhone] = ruleObj;
      if (normName.isNotEmpty) siteIndexByName[normName] = ruleObj;
    }

    await _rtdbPut('/site_plan_rules.json', {
      'byPhone': siteIndexByPhone,
      'byName': siteIndexByName,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  } catch (_) {}
}

Future<void> _publishOccupiedSlotsFromBookings(List<JsonMap> bookings) async {
  try {
    final Map<String, List<JsonMap>> byDate = {};
    final Map<String, Map<String, List<JsonMap>>> byBarberAndDate = {};
    final Map<String, JsonMap> activeSiteBookings = {};

    for (final b in bookings) {
      final st = (b['status'] ?? 'confirmado').toString().trim().toLowerCase();
      if (st == 'cancelado' || st == 'cancelada') continue;

      final rawDate = _extractBookingDateRaw(b);
      final normDate = _normalizeDateShared(rawDate);
      final dateKey = normDate.replaceAll('/', '-');
      final startTime = _normalizeTimeShared(_extractBookingTimeRaw(b));
      if (dateKey.isEmpty || startTime.isEmpty) continue;

      int dur = int.tryParse('${b['duration'] ?? 40}') ?? 40;
      if (b['items'] is List && (b['items'] as List).isNotEmpty) {
        int sumDur = 0;
        for (final it in (b['items'] as List).whereType<Map>()) {
          sumDur += int.tryParse('${it['duration'] ?? 40}') ?? 40;
        }
        if (sumDur > 0) dur = sumDur;
      }

      final parts = startTime.split(':');
      int startMin = 0;
      if (parts.length >= 2) {
        startMin = (int.tryParse(parts[0]) ?? 0) * 60 +
            (int.tryParse(parts[1]) ?? 0);
      }
      final endMin = startMin + dur;
      final endH = (endMin ~/ 60).toString().padLeft(2, '0');
      final endM = (endMin % 60).toString().padLeft(2, '0');
      final endTimeStr = '$endH:$endM';

      final barberRaw = _extractBookingBarberRaw(b);
      final barberCanonical = _canonicalBarberKeyShared(barberRaw);
      final clientName = _extractBookingClientName(b);
      final fKey = (b['firebaseKey'] ?? '').toString().replaceAll('/', '_');

      final slotObj = {
        'id': fKey,
        'date': normDate,
        'startTime': startTime,
        'endTime': endTimeStr,
        'startMin': startMin,
        'endMin': endMin,
        'duration': dur,
        'barberName': barberRaw,
        'barberCanonical': barberCanonical,
        'clientName': clientName,
        'status': st,
        'active': true,
        'available': false,
      };

      byDate.putIfAbsent(dateKey, () => []).add(slotObj);
      byBarberAndDate
          .putIfAbsent(barberCanonical, () => {})
          .putIfAbsent(dateKey, () => [])
          .add(slotObj);

      if (fKey.isNotEmpty) {
        activeSiteBookings[fKey] = {
          'id': fKey,
          'date': normDate,
          'dateLabel': normDate,
          'time': startTime,
          'endTime': endTimeStr,
          'duration': dur,
          'barberName': barberRaw,
          'barberCanonical': barberCanonical,
          'clientName': clientName,
          'status': st,
          'active': true,
        };
      }
    }
          await Future.wait([
      _rtdbPut('/occupied_slots.json', {
        'byDate': byDate,
        'byBarberAndDate': byBarberAndDate,
        'slotMode': 'service_duration',
        'preventDoubleBooking': true,
        'updatedAt': DateTime.now().toIso8601String(),
      }),
      _rtdbPut('/site_bookings.json', activeSiteBookings),
    ]);
  } catch (_) {}
}

bool _bgChecking = false;

Future<void> _checkPlanExpiryRemindersBg(SharedPreferences prefs) async {
  try {
    final memRes = await _rtdbGet('/plan_members.json');
    if (memRes.statusCode != 200 || memRes.body == 'null') return;

    final decoded = jsonDecode(memRes.body);
    if (decoded is! Map) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = _formatDateBRShared(today);

    final sentList = prefs.getStringList(kPrefSentExpiryReminders) ?? [];
    final sentSet = sentList.toSet();
    int notifId = 900;

    for (final entry in decoded.entries) {
      if (entry.value is! Map) continue;
      final key = entry.key.toString();
      final m = JsonMap.from(entry.value as Map);
      if (m['active'] == false) continue;

      final expDt = _parseDateShared((m['expiresAt'] ?? '').toString());
      if (expDt == null) continue;
      final expiry = DateTime(expDt.year, expDt.month, expDt.day);
      final int daysLeft = expiry.difference(today).inDays;

      if (daysLeft == 3 || daysLeft == 1 || daysLeft == 0) {
        final dedupeReminderKey = '$key|$todayStr|d$daysLeft';
        if (sentSet.contains(dedupeReminderKey)) continue;

        final clientName = (m['clientName'] ?? 'Cliente').toString();
        final planName = (m['planName'] ?? 'Plano Mensal').toString();
        final expStr = _formatDateBRShared(expiry);
        final phone = _normalizePhoneShared((m['phone'] ?? '').toString());

        final String msgText = daysLeft == 0
            ? 'Olá $clientName! Seu *$planName* na *Barbearia Mr Jone* vence *HOJE ($expStr)*. Renove agora!'
            : 'Olá $clientName! Lembrete automático da *Barbearia Mr Jone*: seu *$planName* vence em *$daysLeft dia(s)* ($expStr).';

        await _rtdbPut(
          '/auto_reminders_queue/rem_${DateTime.now().millisecondsSinceEpoch}_$notifId.json',
          {
            'memberId': key,
            'clientName': clientName,
            'phone': phone,
            'planName': planName,
            'expiresAt': expStr,
            'daysLeft': daysLeft,
            'message': msgText,
            'status': 'disparado_automatico',
            'createdAt': DateTime.now().toIso8601String(),
          },
        );

        await _showBookingNotification(
          'Vencimento de Plano • $clientName',
          daysLeft == 0
              ? '$planName vence HOJE ($expStr)!'
              : '$planName vence em $daysLeft dia(s) ($expStr).',
          notifId++,
        );

        sentSet.add(dedupeReminderKey);
      }
    }

    await prefs.setStringList(kPrefSentExpiryReminders, sentSet.toList());
  } catch (_) {}
}

@pragma('vm:entry-point')
void _onStartBackground(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  await _initNotifications();

  Future<void> checkNewBookingsBg() async {
    if (_bgChecking) return;
    _bgChecking = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList(kPrefKnownBookingKeys) ?? [];
      final knownSet = savedList.toSet();

      final deduped = await _fetchAllBookingsFromRemote();
      await _publishOccupiedSlotsFromBookings(deduped);

      final List<String> currentSignatures = [];
      final List<JsonMap> brandNew = [];

      for (final item in deduped) {
        final fKey = (item['firebaseKey'] ?? '').toString();
        final sig = _bookingDedupeKey(item, fKey);
        currentSignatures.add(sig);
        currentSignatures.add('fb:$fKey');

        final alreadyKnown =
            knownSet.contains(sig) || knownSet.contains('fb:$fKey');
        if (savedList.isNotEmpty && !alreadyKnown) {
          brandNew.add(item);
        }
      }

      int notifId = 500;
      for (final novo in brandNew) {
        final client = _extractBookingClientName(novo);
        final phone = _extractBookingClientPhone(novo);
        final dateLbl = _extractBookingDateRaw(novo);
        final timeLbl = _extractBookingTimeRaw(novo);
        final barber = _extractBookingBarberRaw(novo);

        await _upsertClientRemote(
          name: client,
          phone: phone,
          bookingDate: dateLbl,
          bookingTime: timeLbl,
          incrementCount: true,
        );

        await _showBookingNotification(
          'Novo agendamento • $client',
          '$dateLbl às $timeLbl ($barber)',
          notifId++,
        );
      }

      await prefs.setStringList(
        kPrefKnownBookingKeys,
        currentSignatures.toSet().toList(),
      );

      await _syncPlanRulesToSiteRemote();
      await _checkPlanExpiryRemindersBg(prefs);
    } catch (_) {
    } finally {
      _bgChecking = false;
    }
  }
    ### PARTE 13/28
```dart
      for (final novo in brandNew) {
        final client = _extractBookingClientName(novo);
        final phone = _extractBookingClientPhone(novo);
        final dateLbl = _extractBookingDateRaw(novo);
        final timeLbl = _extractBookingTimeRaw(novo);
        final barber = _extractBookingBarberRaw(novo);

        await _upsertClientRemote(
          name: client,
          phone: phone,
          bookingDate: dateLbl,
          bookingTime: timeLbl,
          incrementCount: true,
        );

        _newAlerts.insert(0, {
          ...novo,
          '_alertTitle': 'Novo agendamento',
          '_alertBody': '$dateLbl às $timeLbl • $barber',
        });

        await _showBookingNotification(
          'Novo agendamento • $client',
          '$dateLbl às $timeLbl ($barber)',
          DateTime.now().millisecondsSinceEpoch % 100000,
        );
      }

      await prefs.setStringList(kPrefKnownBookingKeys, allSignatures.toList());

      if (mounted) {
        setState(() {
          _bookings = _deduplicateBookingsList(loaded);
          _fetchingBookings = false;
          _firstLoadDone = true;
          if (!silent) {
            _loading = false;
            _statusMsg = '${_bookings.length} marcação(ões) carregadas';
          }
        });
      } else {
        _fetchingBookings = false;
      }

      await _publishOccupiedSlotsFromBookings(_bookings);
      await _syncPlanRulesToSiteRemote();
    } catch (e) {
      _fetchingBookings = false;
      if (mounted && !silent) {
        setState(() {
          _loading = false;
          _statusMsg = 'Erro ao carregar marcações';
        });
      }
    }
  }

  Future<void> _fetchCatalog() async {
    try {
      final sRes = await _rtdbGet('/services.json');
      final pRes = await _rtdbGet('/plans.json');

      if (sRes.statusCode == 200 && sRes.body != 'null') {
        final d = jsonDecode(sRes.body);
        if (d is Map) {
          final list = d.entries
              .where((e) => e.value is Map)
              .map((e) {
                final item = JsonMap.from(e.value as Map);
                item['id'] ??= e.key.toString();
                return item;
              })
              .toList();
          if (list.isNotEmpty && mounted) setState(() => _services = list);
        }
      }

      if (pRes.statusCode == 200 && pRes.body != 'null') {
        final d = jsonDecode(pRes.body);
        if (d is Map) {
          final list = d.entries
              .where((e) => e.value is Map)
              .map((e) {
                final item = JsonMap.from(e.value as Map);
                item['id'] ??= e.key.toString();
                return item;
              })
              .toList();
          if (list.isNotEmpty && mounted) setState(() => _plans = list);
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchBarbers() async {
    try {
      final res = await _rtdbGet('/barbers.json');
      if (res.statusCode == 200 && res.body != 'null') {
        final d = jsonDecode(res.body);
        if (d is Map) {
          final list = d.entries
              .where((e) => e.value is Map)
              .map((e) {
                final item = JsonMap.from(e.value as Map);
                item['id'] ??= e.key.toString();
                return item;
              })
              .toList();
          if (list.isNotEmpty && mounted) {
            setState(() => _barbers = list);
          }
        }
      }
    } catch (_) {}
  }

  List<JsonMap> _filteredBookings() {
    final q = _clientSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return _bookings;
    return _bookings.where((b) {
      final client = _extractBookingClientName(b).toLowerCase();
      final phone = _extractBookingClientPhone(b).toLowerCase();
      final barber = _extractBookingBarberRaw(b).toLowerCase();
      return client.contains(q) || phone.contains(q) || barber.contains(q);
    }).toList();
  }

  Future<void> _changeBookingStatus(
    Map booking,
    String newStatus,
  ) async {
    final keys = _allKeysForBooking(booking);
    for (final key in keys) {
      if (key.isEmpty) continue;
      await _rtdbPatch('/bookings/$key.json', {'status': newStatus});
      await _rtdbPatch('/site_bookings/$key.json', {'status': newStatus});
      await _rtdbPatch('/agendamentos/$key.json', {'status': newStatus});
    }
    await _fetchBookings(silent: true);
  }

  Future<void> _deleteClient(String id) async {
    await _rtdbDelete('/clients/$id.json');
    await _fetchClientsAndPlanMembers();
  }

  Future<void> _deletePlanMember(String id) async {
    await _rtdbDelete('/plan_members/$id.json');
    await _fetchClientsAndPlanMembers();
    await _syncPlanRulesToSiteRemote();
  }

  Future<void> _savePlanMember(JsonMap member) async {
    final id = (member['id'] ?? '').toString();
    final payload = Map<String, dynamic>.from(member)..remove('id');
    if (id.isNotEmpty) {
      await _rtdbPut('/plan_members/$id.json', payload);
    } else {
      await _rtdbPut(
        '/plan_members/mem_${DateTime.now().millisecondsSinceEpoch}.json',
        payload,
      );
    }
    await _fetchClientsAndPlanMembers();
    await _syncPlanRulesToSiteRemote();
  }

  Future<void> _saveBarber(JsonMap barber) async {
    if (_savingBarber) return;
    _savingBarber = true;
    final id = (barber['id'] ?? '').toString().trim();
    final payload = Map<String, dynamic>.from(barber)..remove('id');
    if (id.isEmpty) {
      final newId = 'barber_${DateTime.now().millisecondsSinceEpoch}';
      await _rtdbPut('/barbers/$newId.json', payload);
    } else {
      await _rtdbPut('/barbers/$id.json', payload);
    }
    await _fetchBarbers();
    await _publishAllConfigToSite();
    _savingBarber = false;
  }

  Future<void> _deleteBarber(String id) async {
    await _rtdbDelete('/barbers/$id.json');
    await _fetchBarbers();
    await _publishAllConfigToSite();
  }
         if (t2Ini != null && t2Ini.isNotEmpty) {
        _expediente[d]!['t2Inicio'] = _normalizeTimeShared(t2Ini);
      }
      if (t2Fim != null && t2Fim.isNotEmpty) {
        _expediente[d]!['t2Fim'] = _normalizeTimeShared(t2Fim);
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _passController.dispose();
    _newPassController.dispose();
    for (final c in _expControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _startActiveSession() {
    _syncAll();
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 6),
      (_) async {
        await _fetchBookings(silent: true);
        if (!_savingBarber) {
          await _fetchBarbers();
        }
        await _fetchCatalog();
        await _fetchClientsAndPlanMembers();
        await _fetchRemoteSettings(silent: true);
      },
    );
  }

  Future<void> _loadSavedSessionAndPass() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPass = prefs.getString(kPrefAdminPass);
    final wasLoggedIn = prefs.getBool(kPrefLoggedIn) ?? false;
    final savedDur = prefs.getInt(kPrefGridServiceDuration) ?? 0;
    final savedExpRaw = prefs.getString(kPrefExpediente);
    final savedPausesRaw = prefs.getString(kPrefPauses);

    Map<String, JsonMap> loadedExp = _cloneDefaultExpediente();
    if (savedExpRaw != null && savedExpRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedExpRaw);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            if (v is Map && loadedExp.containsKey(k.toString())) {
              loadedExp[k.toString()] = {
                ...loadedExp[k.toString()]!,
                ...JsonMap.from(v),
              };
            }
          });
        }
      } catch (_) {}
    }

    List<JsonMap> loadedPauses = [];
    if (savedPausesRaw != null && savedPausesRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedPausesRaw);
        if (decoded is List) {
          loadedPauses = decoded
              .whereType<Map>()
              .map((e) => JsonMap.from(e))
              .toList();
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      if (savedPass != null && savedPass.trim().isNotEmpty) {
        _adminPass = savedPass.trim();
      }
      _newPassController.text = _adminPass;
      _gridServiceDurationMinutes = savedDur > 0 ? savedDur : 0;
      _gridSelectedServiceId = savedDur > 0 ? _gridSelectedServiceId : 'all';
      _expediente = loadedExp;
      _pauses = loadedPauses;
      _unlocked = wasLoggedIn;
    });
    _rebuildExpedienteControllers();

    if (wasLoggedIn) {
      _startActiveSession();
    }
  }

  Map<String, JsonMap> _listToIdMap(List<JsonMap> items) {
    final Map<String, JsonMap> out = {};
    for (final item in items) {
      final id = (item['id'] ?? '').toString().trim();
      if (id.isNotEmpty) {
        out[id] = item;
      }
    }
    return out;
  }

  Future<void> _publishAllConfigToSite({bool showFeedback = false}) async {
    if (_publishingConfig) return;
    _publishingConfig = true;
    _syncExpedienteFromControllers();

    try {
      final activeServices =
          _services.where((s) => s['active'] != false).toList();
      final activePlans = _plans.where((p) => p['active'] != false).toList();
      final activeBarbers =
          _barbers.where((b) => b['active'] != false).toList();

      await Future.wait([
        _rtdbPut('/expediente.json', _expediente),
        _rtdbPut('/slotMode.json', 'service_duration'),
        _rtdbPut('/slotStepMinutes.json', _gridServiceDurationMinutes),
        _rtdbPut('/pauses.json', _pauses),
        _rtdbPut('/services.json', _listToIdMap(_services)),
        _rtdbPut('/plans.json', _listToIdMap(_plans)),
        _rtdbPut('/barbers.json', _listToIdMap(_barbers)),
        _rtdbPut('/site_config.json', {
          'expediente': _expediente,
          'pauses': _pauses,
          'slotMode': 'service_duration',
          'useServiceDurationSlots': true,
          'defaultServiceDuration': _gridServiceDurationMinutes,
          'services': activeServices,
          'plans': activePlans,
          'barbers': activeBarbers,
          'enforcePlanRules': true,
          'blockOccupiedSlots': true,
          'preventDoubleBooking': true,
          'releaseDeletedSlotsImmediately': true,
          'updatedAt': DateTime.now().toIso8601String(),
        }),
      ]);

      await _publishOccupiedSlotsFromBookings(_bookings);
      await _syncPlanRulesToSiteRemote();

      if (mounted) {
        final now = DateTime.now();
        setState(() {
          _statusMsg =
              'Sincronizado • ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
        });
        if (showFeedback) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                           content: Text('Salvo! Grade e equipe sincronizadas com o Site.'),
            ),
          );
        }
      }
    } catch (_) {
      if (mounted && showFeedback) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Falha ao sincronizar com o Site.'),
          ),
        );
      }
    } finally {
      _publishingConfig = false;
    }
  }

  Future<void> _saveExpedienteAndSync() async {
    _syncExpedienteFromControllers();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kPrefExpediente, jsonEncode(_expediente));
    await prefs.setInt(kPrefGridServiceDuration, _gridServiceDurationMinutes);
    await _publishAllConfigToSite(showFeedback: true);
  }

  Future<void> _savePausesAndSync() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kPrefPauses, jsonEncode(_pauses));
    await _publishAllConfigToSite(showFeedback: true);
  }

  Future<void> _fetchRemoteSettings({bool silent = false}) async {
    if (_publishingConfig) return;
    try {
      final expRes = await _rtdbGet('/expediente.json');
      if (expRes.statusCode == 200 && expRes.body != 'null') {
        final decoded = jsonDecode(expRes.body);
        if (decoded is Map) {
          final merged = _cloneDefaultExpediente();
          decoded.forEach((k, v) {
            if (v is Map && merged.containsKey(k.toString())) {
              merged[k.toString()] = {
                ...merged[k.toString()]!,
                ...JsonMap.from(v),
              };
            }
          });
          if (mounted) {
            setState(() => _expediente = merged);
            if (!silent) {
              _rebuildExpedienteControllers();
            }
          }
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(kPrefExpediente, jsonEncode(merged));
        }
      }

      final pausesRes = await _rtdbGet('/pauses.json');
      if (pausesRes.statusCode == 200 && pausesRes.body != 'null') {
        final decoded = jsonDecode(pausesRes.body);
        if (decoded is List) {
          final listP = decoded
              .whereType<Map>()
              .map((e) => JsonMap.from(e))
              .toList();
          if (mounted) setState(() => _pauses = listP);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(kPrefPauses, jsonEncode(listP));
        }
      }
    } catch (_) {}
  }

  Future<void> _saveNewAdminPass(String newPass) async {
    final clean = newPass.trim();
    if (clean.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduza uma palavra-passe válida.')),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kPrefAdminPass, clean);
    if (!mounted) return;
    setState(() {
      _adminPass = clean;
      _newPassController.text = clean;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nova palavra-passe guardada com sucesso!')),
    );
  }

  Future<void> _checkPass() async {
    if (_passController.text.trim() == _adminPass) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kPrefLoggedIn, true);
      if (!mounted) return;
      setState(() => _unlocked = true);
      _startActiveSession();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Palavra-passe incorreta.')),
      );
    }
  }

  Future<void> _logoutAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kPrefLoggedIn, false);
    _pollTimer?.cancel();
    _passController.clear();
    if (!mounted) return;
    setState(() {
      _unlocked = false;
      _tabIndex = 0;
    });
  }

  String _normalizePhone(String raw) => _normalizePhoneShared(raw);

  Future<void> _upsertClientFromBooking({
    required String name,
    required String phone,
    String? bookingDate,
    String? bookingTime,
    bool incrementCount = false,
  }) async {
    await _upsertClientRemote(
      name: name,
      phone: phone,
      bookingDate: bookingDate,
      bookingTime: bookingTime,
      incrementCount: incrementCount,
    );
    await _fetchClientsAndPlanMembers();
  }

  Future<void> _deleteBookingAndFreeSiteSlot(Map b) async {
    final keys = _allKeysForBooking(b);
    for (final String k in keys) {
      if (k.isNotEmpty) {
        await _rtdbDelete('/bookings/$k.json');
        await _rtdbDelete('/site_bookings/$k.json');
        await _rtdbDelete('/agendamentos/$k.json');
      }
    }

    final remaining = _bookings.where((item) {
      final itemKeys = _allKeysForBooking(item);
      return !itemKeys.any((k) => keys.contains(k));
    }).toList();
      
    if (mounted) {
      setState(() {
        _bookings = remaining;
      });
    }

    await _publishOccupiedSlotsFromBookings(remaining);
    await _publishAllConfigToSite(showFeedback: true);
    await _fetchBookings(silent: true);
  }

  Future<void> _fetchClientsAndPlanMembers() async {
    try {
      final cliRes = await _rtdbGet('/clients.json');
      final memRes = await _rtdbGet('/plan_members.json');

      final Map<String, JsonMap> uniqueClients = {};
      final List<JsonMap> memList = [];

      if (cliRes.statusCode == 200 && cliRes.body != 'null') {
        final d = jsonDecode(cliRes.body);
        if (d is Map) {
          d.forEach((k, v) {
            if (v is Map) {
              final item = JsonMap.from(v);
              item['id'] = k.toString();
              final pNorm = _normalizePhone((item['phone'] ?? '').toString());
              final nNorm = _normalizeNameShared((item['name'] ?? '').toString());
              final cKey = pNorm.isNotEmpty ? 'ph:$pNorm' : 'nm:$nNorm';
              if (!uniqueClients.containsKey(cKey)) {
                uniqueClients[cKey] = item;
              } else {
                final prevCount = int.tryParse(
                        '${uniqueClients[cKey]!['totalBookings'] ?? 0}') ??
                    0;
                final currCount =
                    int.tryParse('${item['totalBookings'] ?? 0}') ?? 0;
                if (currCount > prevCount) {
                  uniqueClients[cKey] = {
                    ...uniqueClients[cKey]!,
                    ...item,
                    'totalBookings': currCount,
                  };
                }
              }
            }
          });
        }
      }

      if (memRes.statusCode == 200 && memRes.body != 'null') {
        final d = jsonDecode(memRes.body);
        if (d is Map) {
          d.forEach((k, v) {
            if (v is Map) {
              final item = JsonMap.from(v);
              item['id'] = k.toString();
              memList.add(item);
            }
          });
        }
      }

      final cliList = uniqueClients.values.toList();
      cliList.sort((a, b) => (a['name'] ?? '')
          .toString()
          .toLowerCase()
          .compareTo((b['name'] ?? '').toString().toLowerCase()));

      memList.sort((a, b) => (a['clientName'] ?? '')
          .toString()
          .toLowerCase()
          .compareTo((b['clientName'] ?? '').toString().toLowerCase()));

      if (!mounted) return;
      setState(() {
        _clients = cliList;
        _planMembers = memList;
      });
    } catch (_) {}
  }

  Future<void> _syncAll() async {
    setState(() {
      _loading = true;
      _statusMsg = 'A puxar marcações do site e sincronizar...';
    });
    await Future.wait([
      _fetchBookings(silent: true),
      _fetchCatalog(),
      _fetchBarbers(),
      _fetchClientsAndPlanMembers(),
      _fetchRemoteSettings(silent: false),
    ]);
    await _publishAllConfigToSite();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _statusMsg =
          'Sincronizado • ${_bookings.length} marcação(ões) • ${_barbers.length} barbeiro(s)';
    });
  }

  Future<void> _fetchBookings({bool silent = false}) async {
    if (_fetchingBookings) return;
    _fetchingBookings = true;

    if (!silent) {
      setState(() {
        _loading = true;
        _statusMsg = 'A puxar marcações do site...';
      });
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedKeys = prefs.getStringList(kPrefKnownBookingKeys) ?? [];
      _knownSignatures.addAll(savedKeys);

      final deduped = await _fetchAllBookingsFromRemote();
      final List<JsonMap> loaded = [];
      final List<JsonMap> brandNew = [];
      final Set<String> allSignatures = {};

      for (final item in deduped) {
        final mergedKeys = (item['_mergedFirebaseKeys'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [];
        if (mergedKeys.length > 1) {
          for (final extraKey in mergedKeys.skip(1)) {
            unawaited(_rtdbDelete('/bookings/$extraKey.json'));
            unawaited(_rtdbDelete('/site_bookings/$extraKey.json'));
          }
          item['_mergedFirebaseKeys'] = [mergedKeys.first];
        }

        final fKey = (item['firebaseKey'] ?? '').toString();
        final sig = _bookingDedupeKey(item, fKey);
        allSignatures.add(sig);
        allSignatures.add('fb:$fKey');

        final alreadyKnown = _knownSignatures.contains(sig) ||
            _knownSignatures.contains('fb:$fKey');

        if (_firstLoadDone && !alreadyKnown) {
          brandNew.add(item);
        }

        _knownSignatures.add(sig);
        _knownSignatures.add('fb:$fKey');
        loaded.add(item);
      }
              await _publishOccupiedSlotsFromBookings(loaded);

      await prefs.setStringList(
        kPrefKnownBookingKeys,
        allSignatures.toList(),
      );
      _firstLoadDone = true;

      int notifId = 100;
      for (final novo in brandNew) {
        final client = _extractBookingClientName(novo);
        final phone = _extractBookingClientPhone(novo);
        final dateLbl = _extractBookingDateRaw(novo);
        final timeLbl = _extractBookingTimeRaw(novo);
        final barber = _extractBookingBarberRaw(novo);

        await _upsertClientFromBooking(
          name: client,
          phone: phone,
          bookingDate: dateLbl,
          bookingTime: timeLbl,
          incrementCount: true,
        );

        await _showBookingNotification(
          'Nova marcação no Site • $client',
          '$dateLbl às $timeLbl ($barber)',
          notifId++,
        );
      }

      if (!mounted) return;
      setState(() {
        _bookings = loaded;
        if (brandNew.isNotEmpty) {
          _newAlerts = [...brandNew, ..._newAlerts];
        }
        _statusMsg = 'Online • ${loaded.length} marcação(ões)';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Falha de rede ao ler Firebase');
    } finally {
      _fetchingBookings = false;
      if (mounted && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _fetchCatalog() async {
    if (_publishingConfig) return;
    try {
      final srvRes = await _rtdbGet('/services.json');
      final plnRes = await _rtdbGet('/plans.json');

      final List<JsonMap> srvList = [];
      final List<JsonMap> plnList = [];

      if (srvRes.statusCode == 200 && srvRes.body != 'null') {
        final d = jsonDecode(srvRes.body);
        if (d is Map) {
          d.forEach((k, v) {
            if (v is Map) {
              final item = JsonMap.from(v);
              item['id'] = k.toString();
              srvList.add(item);
            }
          });
        }
      }

      if (plnRes.statusCode == 200 && plnRes.body != 'null') {
        final d = jsonDecode(plnRes.body);
        if (d is Map) {
          d.forEach((k, v) {
            if (v is Map) {
              final item = JsonMap.from(v);
              item['id'] = k.toString();
              plnList.add(item);
            }
          });
        }
      }

      if (!mounted) return;
      setState(() {
        _services = srvList.isNotEmpty
            ? srvList
            : kDefaultServices.map((e) => JsonMap.from(e)).toList();
        _plans = plnList.isNotEmpty
            ? plnList
            : kDefaultPlans.map((e) => JsonMap.from(e)).toList();
      });
    } catch (_) {}
  }

  Future<void> _fetchBarbers() async {
    if (_publishingConfig || _savingBarber) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool alreadySeeded = prefs.getBool(kPrefBarbersSeeded) ?? false;

      final res = await _rtdbGet('/barbers.json');
      final Map<String, JsonMap> byCanonical = {};
      bool remoteHasData = false;

      if (res.statusCode == 200 && res.body != 'null') {
        final d = jsonDecode(res.body);
        if (d is Map && d.isNotEmpty) {
          remoteHasData = true;
          d.forEach((k, v) {
            if (v is Map) {
              final item = JsonMap.from(v);
              item['id'] = (item['id'] ?? k).toString();
              if (item['active'] == false) return;
              final name = (item['name'] ?? '').toString().trim();
              if (name.isEmpty) return;
              final parsedComm = _parseMoneyValueShared(item['commission'] ?? 50.0);
              item['commission'] =
                  (parsedComm <= 0 ? 50.0 : parsedComm).clamp(0.0, 100.0);
              byCanonical[_canonicalBarberKeyShared(name)] = item;
            }
          });
        }
      }

      final List<JsonMap> list = byCanonical.values.toList();

      if (!remoteHasData && !alreadySeeded) {
        list.addAll(kDefaultBarbers.map((e) => JsonMap.from(e)));
        await prefs.setBool(kPrefBarbersSeeded, true);
      } else if (remoteHasData && !alreadySeeded) {
        await prefs.setBool(kPrefBarbersSeeded, true);
      }

      if (list.isEmpty) {
        list.add(JsonMap.from(kDefaultBarbers.first));
      }

      final currentActiveName = (_barbers.isNotEmpty &&
              _selectedBarberTabIdx >= 0 &&
              _selectedBarberTabIdx < _barbers.length)
          ? (_barbers[_selectedBarberTabIdx]['name'] ?? '').toString()
          : '';

      if (!mounted) return;
      setState(() {
        _barbers = list;
        final preservedIdx = 
    _barbers.indexWhere((b) =>
    _canonicalBarberKeyShared((b['name'] ?? 
    '').toString()) ==
    _canonicalBarberKeyShared(currentActiveName));
             _selectedBarberTabIdx =
                 preservedIdx >= 0 ? 
   preservedIdx : 0;
           });
         } catch (e) {
           debugPrint('Erro ao carregar barbeiros: $e');
``.      Future<void> _saveService(JsonMap service) async {
    final id = (service['id'] ?? '').toString().trim();
    final payload = Map<String, dynamic>.from(service)..remove('id');
    if (id.isEmpty) {
      final newId = 'srv_${DateTime.now().millisecondsSinceEpoch}';
      await _rtdbPut('/services/$newId.json', payload);
    } else {
      await _rtdbPut('/services/$id.json', payload);
    }
    await _fetchCatalog();
    await _publishAllConfigToSite();
  }

  Future<void> _deleteService(String id) async {
    await _rtdbDelete('/services/$id.json');
    await _fetchCatalog();
    await _publishAllConfigToSite();
  }

  Future<void> _savePlan(JsonMap plan) async {
    final id = (plan['id'] ?? '').toString().trim();
    final payload = Map<String, dynamic>.from(plan)..remove('id');
    if (id.isEmpty) {
      final newId = 'plan_${DateTime.now().millisecondsSinceEpoch}';
      await _rtdbPut('/plans/$newId.json', payload);
    } else {
      await _rtdbPut('/plans/$id.json', payload);
    }
    await _fetchCatalog();
    await _publishAllConfigToSite();
  }

  Future<void> _deletePlan(String id) async {
    await _rtdbDelete('/plans/$id.json');
    await _fetchCatalog();
    await _publishAllConfigToSite();
  }

  Future<void> _savePause(JsonMap pause) async {
    final id = (pause['id'] ?? '').toString();
    final payload = Map<String, dynamic>.from(pause)..remove('id');
    final list = List<JsonMap>.from(_pauses);
    final idx = list.indexWhere((p) => (p['id'] ?? '').toString() == id);
    if (idx >= 0) {
      list[idx] = {'id': id, ...payload};
    } else {
      list.add({
        'id': 'pause_${DateTime.now().millisecondsSinceEpoch}',
        ...payload,
      });
    }
    setState(() => _pauses = list);
    await _savePausesAndSync();
  }

  Future<void> _deletePause(String id) async {
    setState(() {
      _pauses.removeWhere((p) => (p['id'] ?? '').toString() == id);
    });
    await _savePausesAndSync();
  }

  Future<void> _saveAllBarbers(List<JsonMap> barbers) async {
    for (final b in barbers) {
      await _saveBarber(b);
    }
  }

  String _formatMoney(num value) => 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';

  double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(
          value.toString().replaceAll('R\$', '').replaceAll(',', '.').trim(),
        ) ??
        0;
  }

  int _asInt(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? fallback;
  }

  DateTime? _bookingDate(Map b) =>
      _parseDateShared(_extractBookingDateRaw(b));

  String _bookingTime(Map b) =>
      _normalizeTimeShared(_extractBookingTimeRaw(b));

  int _bookingDuration(Map b) {
    int dur = _asInt(b['duration'], 40);
    if (b['items'] is List && (b['items'] as List).isNotEmpty) {
      int sum = 0;
      for (final it in (b['items'] as List).whereType<Map>()) {
        sum += _asInt(it['duration'], 40);
      }
      if (sum > 0) dur = sum;
    }
    return dur > 0 ? dur : 40;
  }

  int _bookingStartMin(Map b) {
    final t = _bookingTime(b);
    final parts = t.split(':');
    if (parts.length < 2) return -1;
    return (_asInt(parts[0]) * 60) + _asInt(parts[1]);
  }

  int _bookingEndMin(Map b) =>
      _bookingStartMin(b) + _bookingDuration(b);

  String _bookingStatus(Map b) =>
      (b['status'] ?? 'confirmado').toString().trim().toLowerCase();

  bool _isCanceled(Map b) {
    final st = _bookingStatus(b);
    return st == 'cancelado' || st == 'cancelada';
  }

  bool _isCompleted(Map b) {
    final st = _bookingStatus(b);
    return st == 'concluido' ||
        st == 'concluído' ||
        st == 'finalizado' ||
        st == 'atendido';
  }

  bool _isActiveBooking(Map b) => !_isCanceled(b);

  String _bookingBarber(Map b) =>
      _extractBookingBarberRaw(b).trim();

  String _bookingClient(Map b) =>
      _extractBookingClientName(b).trim();

  String _bookingPhone(Map b) =>
      _extractBookingClientPhone(b).trim();

  double _bookingValue(Map b) {
    if (b['total'] != null) return _asDouble(b['total']);
    if (b['price'] != null) return _asDouble(b['price']);
    if (b['value'] != null) return _asDouble(b['value']);
    if (b['items'] is List) {
      double sum = 0;
      for (final it in (b['items'] as List).whereType<Map>()) {
        sum += _asDouble(it['price'] ?? it['value'] ?? 0);
      }
      return sum;
    }
    return 0;
  }

  List<JsonMap> _bookingsForDate(DateTime date) {
    return _bookings.where((b) {
      final d = _bookingDate(b);
      if (d == null) return false;
      return d.year == date.year &&
          d.month == date.month &&
          d.day == date.day;
    }).toList();
  }

  List<JsonMap> _activeBookingsForDate(DateTime date) {
    return _bookingsForDate(date).where(_isActiveBooking).toList();
  }

  List<JsonMap> _completedBookingsForDate(DateTime date) {
    return _bookingsForDate(date).where(_isCompleted).toList();
  }
          List<JsonMap> _bookingsForBarberAndDate(
    String barber,
    DateTime date,
  ) {
    final key = _canonicalBarberKeyShared(barber);
    return _activeBookingsForDate(date).where((b) {
      return _canonicalBarberKeyShared(_bookingBarber(b)) == key;
    }).toList();
  }

  List<JsonMap> _completedBookingsForBarberAndDate(
    String barber,
    DateTime date,
  ) {
    final key = _canonicalBarberKeyShared(barber);
    return _completedBookingsForDate(date).where((b) {
      return _canonicalBarberKeyShared(_bookingBarber(b)) == key;
    }).toList();
  }

  List<JsonMap> _bookingsForBarber(String barber) {
    final key = _canonicalBarberKeyShared(barber);
    return _bookings.where((b) {
      return _canonicalBarberKeyShared(_bookingBarber(b)) == key;
    }).toList();
  }

  List<JsonMap> _bookingsForClient(String client) {
    final key = _normalizeNameShared(client);
    return _bookings.where((b) {
      return _normalizeNameShared(_bookingClient(b)) == key;
    }).toList();
  }

  List<JsonMap> _plansForClient(String client, String phone) {
    final p = _normalizePhone(phone);
    final n = _normalizeNameShared(client);
    return _planMembers.where((m) {
      final mp = _normalizePhone((m['phone'] ?? '').toString());
      final mn = _normalizeNameShared((m['clientName'] ?? '').toString());
      return (p.isNotEmpty && p == mp) || (n.isNotEmpty && n == mn);
    }).toList();
  }

  bool _isPlanActive(Map m) {
    if (m['active'] == false) return false;
    final exp = _parseDateShared((m['expiresAt'] ?? '').toString());
    if (exp == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !exp.isBefore(today);
  }

  int _daysUntilExpiry(Map m) {
    final exp = _parseDateShared((m['expiresAt'] ?? '').toString());
    if (exp == null) return 9999;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(exp.year, exp.month, exp.day);
    return expiry.difference(today).inDays;
  }

  double _sumBookings(List<JsonMap> list) {
    return list.fold<double>(0, (sum, b) => sum + _bookingValue(b));
  }

  double _sumCompletedBookings(List<JsonMap> list) {
    return _sumBookings(list.where(_isCompleted).toList());
  }

  Map<String, double> _revenueByBarber(List<JsonMap> list) {
    final Map<String, double> result = {};
    for (final b in list.where(_isCompleted)) {
      final barber = _bookingBarber(b);
      result[barber] = (result[barber] ?? 0) + _bookingValue(b);
    }
    return result;
  }

  Map<String, int> _countByBarber(List<JsonMap> list) {
    final Map<String, int> result = {};
    for (final b in list) {
      final barber = _bookingBarber(b);
      result[barber] = (result[barber] ?? 0) + 1;
    }
    return result;
  }

  DateTime _startOfWeek(DateTime d) {
    return DateTime(d.year, d.month, d.day)
        .subtract(Duration(days: d.weekday - 1));
  }

  DateTime _startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

  DateTime _endOfMonth(DateTime d) => DateTime(d.year, d.month + 1, 0);

  List<DateTime> _daysInRange(DateTime start, DateTime end) {
    final List<DateTime> days = [];
    for (DateTime d = start;
        !d.isAfter(end);
        d = d.add(const Duration(days: 1))) {
      days.add(d);
    }
    return days;
  }

  List<JsonMap> _bookingsInRange(DateTime start, DateTime end) {
    return _bookings.where((b) {
      final d = _bookingDate(b);
      if (d == null) return false;
      final day = DateTime(d.year, d.month, d.day);
      return !day.isBefore(start) && !day.isAfter(end);
    }).toList();
  }

  List<JsonMap> _completedInRange(DateTime start, DateTime end) {
    return _bookingsInRange(start, end).where(_isCompleted).toList();
  }

  DateTime _accountingStartDate() {
    final now = DateTime.now();
    switch (_accountingPeriodFilter) {
      case 'semanal':
        return _startOfWeek(now);
      case 'mensal':
        return _startOfMonth(now);
      case 'anual':
        return DateTime(now.year, 1, 1);
      default:
        return DateTime(now.year, now.month, now.day);
    }
  }

  DateTime _accountingEndDate() {
    final now = DateTime.now();
    switch (_accountingPeriodFilter) {
      case 'semanal':
        return _startOfWeek(now).add(const Duration(days: 6));
      case 'mensal':
        return _endOfMonth(now);
      case 'anual':
        return DateTime(now.year, 12, 31);
      default:
        return DateTime(now.year, now.month, now.day);
    }
  }

  List<JsonMap> _accountingBookings() {
    final list = _bookingsInRange(
      _accountingStartDate(),
      _accountingEndDate(),
    );
    return _onlyCompletedInAccounting
        ? list.where(_isCompleted).toList()
        : list;
  }
        Map<String, double> _accountingByBarber() {
    return _revenueByBarber(_accountingBookings());
  }

  double _accountingTotal() => _sumBookings(_accountingBookings());

  double _accountingCompletedTotal() =>
      _sumCompletedBookings(_accountingBookings());

  List<JsonMap> _barberReportBookings(String barber) {
    final now = DateTime.now();
    DateTime start;
    DateTime end;
    switch (_barberReportPeriod) {
      case 'semanal':
        start = _startOfWeek(now);
        end = start.add(const Duration(days: 6));
        break;
      case 'anual':
        start = DateTime(now.year, 1, 1);
        end = DateTime(now.year, 12, 31);
        break;
      default:
        start = _startOfMonth(now);
        end = _endOfMonth(now);
    }
    return _bookingsInRange(start, end)
        .where((b) =>
            _canonicalBarberKeyShared(_bookingBarber(b)) ==
            _canonicalBarberKeyShared(barber))
        .toList();
  }

  double _barberReportRevenue(String barber) {
    return _sumCompletedBookings(_barberReportBookings(barber));
  }

  int _barberReportCount(String barber) {
    return _barberReportBookings(barber).length;
  }

  double _barberCommissionPercent(Map barber) {
    return _asDouble(
      barber['commission'] ?? barber['commissionPercent'] ?? 50,
    );
  }

  double _barberCommissionValue(String barberName) {
    final barber = _barbers.firstWhere(
      (b) =>
          _canonicalBarberKeyShared((b['name'] ?? '').toString()) ==
          _canonicalBarberKeyShared(barberName),
      orElse: () => {},
    );
    final percent = _barberCommissionPercent(barber);
    return _barberReportRevenue(barberName) * percent / 100;
  }

  double _barberShopValue(String barberName) {
    return _barberReportRevenue(barberName) -
        _barberCommissionValue(barberName);
  }

  String _formatDate(DateTime d) => _formatDateBRShared(d);

  String _formatDateLong(DateTime d) {
    const months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return '${d.day} de ${months[d.month - 1]} de ${d.year}';
  }

  String _weekdayName(int weekday) {
    const names = [
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado',
      'Domingo',
    ];
    return names[weekday - 1];
  }

  String _formatTimeFromMin(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool _isWithinExpediente(DateTime date, int startMin, int endMin) {
    final d = date.weekday.toString() == '7' ? '0' : date.weekday.toString();
    final info = _expediente[d] ?? {};
    if (info['active'] == false) return false;

    final ranges = [
      [
        _sharedTimeToMin(info['t1Inicio'] ?? '09:00'),
        _sharedTimeToMin(info['t1Fim'] ?? '12:00'),
      ],
      [
        _sharedTimeToMin(info['t2Inicio'] ?? '14:00'),
        _sharedTimeToMin(info['t2Fim'] ?? '19:00'),
      ],
    ];

    return ranges.any((r) => startMin >= r[0] && endMin <= r[1]);
  }

  bool _overlapsPause(DateTime date, int startMin, int endMin) {
    for (final p in _pauses) {
      if (p['active'] == false) continue;
      final pDate = (p['date'] ?? '').toString();
      final pDateNorm = _normalizeDateShared(pDate);
      if (pDateNorm != _formatDate(date)) continue;
      final pStart = _sharedTimeToMin(p['startTime'] ?? '');
      final pEnd = _sharedTimeToMin(p['endTime'] ?? '');
      if (pStart < 0 || pEnd < 0) continue;
      if (startMin < pEnd && endMin > pStart) return true;
    }
    return false;
  }
          bool _hasBookingConflict(
    String barber,
    DateTime date,
    int startMin,
    int endMin, {
    String? ignoreBookingKey,
  }) {
    final key = _canonicalBarberKeyShared(barber);
    for (final b in _activeBookingsForDate(date)) {
      if (_canonicalBarberKeyShared(_bookingBarber(b)) != key) continue;
      final bKey = (b['firebaseKey'] ?? '').toString();
      if (ignoreBookingKey != null && bKey == ignoreBookingKey) continue;
      final bStart = _bookingStartMin(b);
      final bEnd = _bookingEndMin(b);
      if (bStart < endMin && bEnd > startMin) return true;
    }
    return false;
  }

  List<int> _availableStartMinutes(
    String barber,
    DateTime date,
    int duration,
  ) {
    final List<int> result = [];
    final d = date.weekday == 7 ? '0' : date.weekday.toString();
    final info = _expediente[d] ?? {};
    if (info['active'] == false) return result;

    final ranges = [
      [
        _sharedTimeToMin(info['t1Inicio'] ?? '09:00'),
        _sharedTimeToMin(info['t1Fim'] ?? '12:00'),
      ],
      [
        _sharedTimeToMin(info['t2Inicio'] ?? '14:00'),
        _sharedTimeToMin(info['t2Fim'] ?? '19:00'),
      ],
    ];

    for (final range in ranges) {
      final start = range[0];
      final end = range[1];
      if (start < 0 || end <= start) continue;

      for (int minute = start; minute + duration <= end; minute += 5) {
        final slotEnd = minute + duration;
        if (_overlapsPause(date, minute, slotEnd)) continue;
        if (_hasBookingConflict(barber, date, minute, slotEnd)) continue;
        result.add(minute);
      }
    }
    return result;
  }

  Future<void> _showBookingDetails(Map booking) async {
    final client = _bookingClient(booking);
    final phone = _bookingPhone(booking);
    final date = _bookingDate(booking);
    final time = _bookingTime(booking);
    final barber = _bookingBarber(booking);
    final duration = _bookingDuration(booking);
    final value = _bookingValue(booking);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF171719),
        title: const Text(
          'Detalhes do agendamento',
          style: TextStyle(color: Color(0xFFD4AF37)),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailLine('Cliente', client),
              _detailLine('Telefone', phone),
              _detailLine('Data', date == null ? '—' : _formatDate(date)),
              _detailLine('Horário', time),
              _detailLine('Barbeiro', barber),
              _detailLine('Duração', '$duration minutos'),
              _detailLine('Valor', _formatMoney(value)),
              _detailLine('Status', _bookingStatus(booking)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteBookingAndFreeSiteSlot(booking);
            },
            child: const Text(
              'Excluir agendamento',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.white60,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goldButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFD4AF37),
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
       Widget _sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFD4AF37),
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF343438)),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: const Color(0xFFD4AF37), size: 25),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF151517),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF303034)),
      ),
      child: child,
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white54),
        ),
      ),
    );
  }

  Widget _loginScreen() {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _panel(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.content_cut,
                    size: 55,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'BARBEARIA MR JONE',
                    style: TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Painel de Gestão',
                    style: TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _passController,
                    obscureText: true,
                    onSubmitted: (_) => _checkPass(),
                    decoration: const InputDecoration(
                      labelText: 'Palavra-passe',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: _goldButton(
                      label: 'Entrar',
                      icon: Icons.login,
                      onPressed: _checkPass,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dashboardTab() {
    final today = DateTime.now();
    final todayBookings = _activeBookingsForDate(today);
    final completed = _completedBookingsForDate(today);
    final revenue = _sumCompletedBookings(completed);
    final pending = todayBookings.where((b) => !_isCompleted(b)).length;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle(
          'Visão geral',
          subtitle: _formatDateLong(today),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            _statCard(
              'Agendamentos hoje',
              '${todayBookings.length}',
              icon: Icons.calendar_month,
            ),
            _statCard(
              'Concluídos',
              '${completed.length}',
              icon: Icons.check_circle_outline,
            ),
            _statCard(
              'Pendentes',
              '$pending',
              icon: Icons.schedule,
            ),
            _statCard(
              'Faturamento',
              _formatMoney(revenue),
              icon: Icons.payments_outlined,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Atalhos',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _goldButton(
                    label: 'Atualizar dados',
                    icon: Icons.refresh,
                    onPressed: _syncAll,
                  ),
                  _goldButton(
                    label: 'Ver agenda',
                    icon: Icons.calendar_today,
                    onPressed: () => setState(() => _tabIndex = 1),
                  ),
                  _goldButton(
                    label: 'Clientes',
                    icon: Icons.people,
                    onPressed: () => setState(() => _tabIndex = 3),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
        
     Widget _bookingCard(JsonMap booking) {
    final client = _bookingClient(booking);
    final date = _bookingDate(booking);
    final time = _bookingTime(booking);
    final barber = _bookingBarber(booking);
    final duration = _bookingDuration(booking);
    final value = _bookingValue(booking);
    final status = _bookingStatus(booking);
    final completed = _isCompleted(booking);

    return Card(
      color: const Color(0xFF19191C),
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: completed
              ? Colors.green.withOpacity(0.4)
              : const Color(0xFF343438),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    client.isEmpty ? 'Cliente' : client,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: completed
                        ? Colors.green.withOpacity(0.2)
                        : const Color(0xFFD4AF37).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: completed
                          ? Colors.greenAccent
                          : const Color(0xFFD4AF37),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _smallInfo(Icons.calendar_today,
                    date == null ? '—' : _formatDate(date)),
                _smallInfo(Icons.access_time, time),
                _smallInfo(Icons.person_outline, barber),
                _smallInfo(Icons.timelapse, '$duration min'),
                _smallInfo(Icons.payments_outlined, _formatMoney(value)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showBookingDetails(booking),
                    child: const Text('Detalhes'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PopupMenuButton<String>(
                    onSelected: (v) => _changeBookingStatus(booking, v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'confirmado',
                        child: Text('Confirmado'),
                      ),
                      PopupMenuItem(
                        value: 'concluido',
                        child: Text('Concluído'),
                      ),
                      PopupMenuItem(
                        value: 'cancelado',
                        child: Text('Cancelado'),
                      ),
                    ],
                    child: OutlinedButton(
                      onPressed: null,
                      child: const Text('Alterar status'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallInfo(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFFD4AF37)),
        const SizedBox(width: 4),
        Text(
          text.isEmpty ? '—' : text,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _agendaTab() {
    final filtered = _filteredBookings();
    filtered.sort((a, b) {
      final da = _bookingDate(a) ?? DateTime(1970);
      final db = _bookingDate(b) ?? DateTime(1970);
      if (da != db) return db.compareTo(da);
      return _bookingStartMin(a).compareTo(_bookingStartMin(b));
    });

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (v) => setState(() => _clientSearchQuery = v),
            decoration: InputDecoration(
              hintText: 'Buscar cliente, telefone ou barbeiro...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _clientSearchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () =>
                          setState(() => _clientSearchQuery = ''),
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? _emptyState('Nenhum agendamento encontrado.')
              : RefreshIndicator(
                  onRefresh: () => _fetchBookings(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _bookingCard(filtered[i]),
                  ),
                ),
        ),
      ],
    );
  }
      Widget _clientsTab() {
    final clients = _clients;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle(
          'Clientes',
          subtitle: '${clients.length} cliente(s) cadastrados',
        ),
        TextField(
          onChanged: (v) => setState(() => _clientSearchQuery = v),
          decoration: const InputDecoration(
            hintText: 'Buscar cliente...',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        ...clients
            .where((c) {
              final q = _clientSearchQuery.toLowerCase();
              if (q.isEmpty) return true;
              return (c['name'] ?? '').toString().toLowerCase().contains(q) ||
                  (c['phone'] ?? '').toString().contains(q);
            })
            .map(
              (c) => _panel(
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFD4AF37),
                      child: Icon(Icons.person, color: Colors.black),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (c['name'] ?? 'Cliente').toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            (c['phone'] ?? '').toString(),
                            style: const TextStyle(color: Colors.white60),
                          ),
                          Text(
                            'Agendamentos: ${c['totalBookings'] ?? 0}',
                            style: const TextStyle(
                              color: Color(0xFFD4AF37),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Excluir cliente',
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent),
                      onPressed: () => _deleteClient((c['id'] ?? '').toString()),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
      }
          Widget _plansTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle(
          'Planos e mensalistas',
          subtitle: '${_planMembers.length} membro(s) cadastrados',
        ),
        _goldButton(
          label: 'Adicionar mensalista',
          icon: Icons.add,
          onPressed: () => _showPlanMemberEditor(),
        ),
        const SizedBox(height: 12),
        ..._planMembers.map((m) {
          final active = _isPlanActive(m);
          final days = _daysUntilExpiry(m);
          return _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        (m['clientName'] ?? 'Cliente').toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      active ? 'ATIVO' : 'VENCIDO',
                      style: TextStyle(
                        color: active ? Colors.greenAccent : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  (m['planName'] ?? 'Plano').toString(),
                  style: const TextStyle(color: Color(0xFFD4AF37)),
                ),
                Text('Telefone: ${(m['phone'] ?? '').toString()}'),
                Text('Vencimento: ${(m['expiresAt'] ?? '').toString()}'),
                Text(
                  active
                      ? 'Restam $days dia(s)'
                      : 'Plano vencido ou inativo',
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => _showPlanMemberEditor(member: m),
                      child: const Text('Editar'),
                    ),
                    TextButton(
                      onPressed: () =>
                          _deletePlanMember((m['id'] ?? '').toString()),
                      child: const Text(
                        'Excluir',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Future<void> _showPlanMemberEditor({JsonMap? member}) async {
    final nameCtrl = TextEditingController(
      text: (member?['clientName'] ?? '').toString(),
    );
    final phoneCtrl = TextEditingController(
      text: (member?['phone'] ?? '').toString(),
    );
    final planCtrl = TextEditingController(
      text: (member?['planName'] ?? '').toString(),
    );
    final priceCtrl = TextEditingController(
      text: (member?['planPrice'] ?? '').toString(),
    );
    final expCtrl = TextEditingController(
      text: (member?['expiresAt'] ?? '').toString(),
    );
    String planId = (member?['planId'] ?? '').toString();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF19191C),
        title: Text(
          member == null ? 'Novo mensalista' : 'Editar mensalista',
          style: const TextStyle(color: Color(0xFFD4AF37)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Telefone'),
              ),
              TextField(
                controller: planCtrl,
                decoration: const InputDecoration(labelText: 'Nome do plano'),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Valor'),
              ),
              TextField(
                controller: expCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vencimento (dd/mm/aaaa)',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _plans.any((p) => p['id'] == planId) ? planId : null,
                decoration: const InputDecoration(labelText: 'Plano cadastrado'),
                items: _plans
                    .map(
                      (p) => DropdownMenuItem<String>(
                        value: (p['id'] ?? '').toString(),
                        child: Text((p['name'] ?? '').toString()),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  planId = v ?? '';
                  final selected = _plans.firstWhere(
                    (p) => p['id'] == planId,
                    orElse: () => {},
                  );
                  if (selected.isNotEmpty) {
                    planCtrl.text = (selected['name'] ?? '').toString();
                    priceCtrl.text = (selected['price'] ?? '').toString();
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final payload = JsonMap.from(member ?? {});
              payload['id'] = member?['id'] ?? '';
              payload['clientName'] = nameCtrl.text.trim();
              payload['phone'] = _normalizePhone(phoneCtrl.text);
              payload['planName'] = planCtrl.text.trim();
              payload['planId'] = planId;
              payload['planPrice'] = _asDouble(priceCtrl.text);
              payload['expiresAt'] = _normalizeDateShared(expCtrl.text);
              payload['active'] = true;
              await _savePlanMember(payload);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
    planCtrl.dispose();
    priceCtrl.dispose();
    expCtrl.dispose();
  }
      Widget _accountingTab() {
    final list = _accountingBookings();
    final total = _accountingTotal();
    final completedTotal = _accountingCompletedTotal();
    final byBarber = _accountingByBarber();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle('Financeiro', subtitle: 'Resumo do faturamento'),
        DropdownButtonFormField<String>(
          value: _accountingPeriodFilter,
          decoration: const InputDecoration(labelText: 'Período'),
          items: const [
            DropdownMenuItem(value: 'diario', child: Text('Hoje')),
            DropdownMenuItem(value: 'semanal', child: Text('Esta semana')),
            DropdownMenuItem(value: 'mensal', child: Text('Este mês')),
            DropdownMenuItem(value: 'anual', child: Text('Este ano')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _accountingPeriodFilter = v);
          },
        ),
        SwitchListTile(
          title: const Text('Considerar apenas serviços concluídos'),
          value: _onlyCompletedInAccounting,
          activeColor: const Color(0xFFD4AF37),
          onChanged: (v) => setState(() => _onlyCompletedInAccounting = v),
        ),
        const SizedBox(height: 10),
        _statCard('Total do período', _formatMoney(total),
            icon: Icons.account_balance_wallet),
        _statCard('Concluído', _formatMoney(completedTotal),
            icon: Icons.check_circle_outline),
        _statCard('Agendamentos', '${list.length}',
            icon: Icons.calendar_month),
        _sectionTitle('Faturamento por barbeiro'),
        if (byBarber.isEmpty)
          _emptyState('Ainda não há faturamento registrado.')
        else
          ...byBarber.entries.map(
            (e) => _panel(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      e.key,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  Text(
                    _formatMoney(e.value),
                    style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _barberReportsTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle('Relatórios dos barbeiros'),
        DropdownButtonFormField<String>(
          value: _barberReportPeriod,
          decoration: const InputDecoration(labelText: 'Período'),
          items: const [
            DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
            DropdownMenuItem(value: 'mensal', child: Text('Mensal')),
            DropdownMenuItem(value: 'anual', child: Text('Anual')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _barberReportPeriod = v);
          },
        ),
        const SizedBox(height: 12),
        ..._barbers.map((barber) {
          final name = (barber['name'] ?? 'Barbeiro').toString();
          final revenue = _barberReportRevenue(name);
          final count = _barberReportCount(name);
          final commission = _barberCommissionValue(name);
          final shopValue = _barberShopValue(name);
          final percent = _barberCommissionPercent(barber);

          return _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFFD4AF37),
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 8),
                _detailLine('Serviços', '$count'),
                _detailLine('Faturamento', _formatMoney(revenue)),
                _detailLine('Comissão', '${percent.toStringAsFixed(0)}%'),
                _detailLine('Valor barbeiro', _formatMoney(commission)),
                _detailLine('Valor loja', _formatMoney(shopValue)),
              ],
            ),
          );
        }),
      ],
    );
  }
     Widget _barbersTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle('Equipe de barbeiros'),
        _goldButton(
          label: 'Adicionar barbeiro',
          icon: Icons.person_add,
          onPressed: () => _showBarberEditor(),
        ),
        const SizedBox(height: 12),
        ..._barbers.map(
          (b) => _panel(
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFD4AF37),
                  child: Icon(Icons.content_cut, color: Colors.black),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (b['name'] ?? '').toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Comissão: ${_barberCommissionPercent(b).toStringAsFixed(0)}%',
                        style: const TextStyle(color: Colors.white60),
                      ),
                      Text(
                        b['active'] == false ? 'Inativo' : 'Ativo',
                        style: TextStyle(
                          color: b['active'] == false
                              ? Colors.redAccent
                              : Colors.greenAccent,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFFD4AF37)),
                  onPressed: () => _showBarberEditor(barber: b),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent),
                  onPressed: () => _deleteBarber((b['id'] ?? '').toString()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showBarberEditor({JsonMap? barber}) async {
    final nameCtrl = TextEditingController(
      text: (barber?['name'] ?? '').toString(),
    );
    final commissionCtrl = TextEditingController(
      text: (barber?['commission'] ?? 50).toString(),
    );
    bool active = barber?['active'] != false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF19191C),
          title: Text(
            barber == null ? 'Novo barbeiro' : 'Editar barbeiro',
            style: const TextStyle(color: Color(0xFFD4AF37)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              TextField(
                controller: commissionCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Comissão (%)',
                ),
              ),
              SwitchListTile(
                title: const Text('Ativo'),
                value: active,
                onChanged: (v) => setLocal(() => active = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final payload = JsonMap.from(barber ?? {});
                payload['id'] = barber?['id'] ?? '';
                payload['name'] = nameCtrl.text.trim();
                payload['commission'] = _asDouble(commissionCtrl.text);
                payload['active'] = active;
                await _saveBarber(payload);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    commissionCtrl.dispose();
  }
     Widget _catalogTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle('Serviços e preços'),
        _goldButton(
          label: 'Adicionar serviço',
          icon: Icons.add,
          onPressed: () => _showServiceEditor(),
        ),
        const SizedBox(height: 12),
        ..._services.map(
          (s) => _panel(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (s['name'] ?? '').toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_formatMoney(_asDouble(s['price']))} • ${s['duration'] ?? 40} min',
                        style: const TextStyle(color: Colors.white60),
                      ),
                      Text(
                        s['active'] == false ? 'Inativo' : 'Ativo',
                        style: const TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFFD4AF37)),
                  onPressed: () => _showServiceEditor(service: s),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent),
                  onPressed: () => _deleteService((s['id'] ?? '').toString()),
                ),
              ],
            ),
          ),
        ),
        const Divider(color: Colors.white24, height: 30),
        _sectionTitle('Planos disponíveis'),
        _goldButton(
          label: 'Adicionar plano',
          icon: Icons.add,
          onPressed: () => _showPlanEditor(),
        ),
        const SizedBox(height: 10),
        ..._plans.map(
          (p) => _panel(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (p['name'] ?? '').toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _formatMoney(_asDouble(p['price'])),
                        style: const TextStyle(color: Color(0xFFD4AF37)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFFD4AF37)),
                  onPressed: () => _showPlanEditor(plan: p),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent),
                  onPressed: () => _deletePlan((p['id'] ?? '').toString()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
     }
          Future<void> _showServiceEditor({JsonMap? service}) async {
    final nameCtrl = TextEditingController(
      text: (service?['name'] ?? '').toString(),
    );
    final categoryCtrl = TextEditingController(
      text: (service?['category'] ?? '').toString(),
    );
    final priceCtrl = TextEditingController(
      text: (service?['price'] ?? '').toString(),
    );
    final durationCtrl = TextEditingController(
      text: (service?['duration'] ?? 40).toString(),
    );
    bool active = service?['active'] != false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF19191C),
          title: Text(
            service == null ? 'Novo serviço' : 'Editar serviço',
            style: const TextStyle(color: Color(0xFFD4AF37)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                TextField(
                  controller: categoryCtrl,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Preço'),
                ),
                TextField(
                  controller: durationCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duração em minutos',
                  ),
                ),
                SwitchListTile(
                  title: const Text('Ativo'),
                  value: active,
                  onChanged: (v) => setLocal(() => active = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final payload = JsonMap.from(service ?? {});
                payload['id'] = service?['id'] ?? '';
                payload['name'] = nameCtrl.text.trim();
                payload['category'] = categoryCtrl.text.trim();
                payload['price'] = _asDouble(priceCtrl.text);
                payload['duration'] = _asInt(durationCtrl.text, 40);
                payload['active'] = active;
                await _saveService(payload);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    categoryCtrl.dispose();
    priceCtrl.dispose();
    durationCtrl.dispose();
  }

  Future<void> _showPlanEditor({JsonMap? plan}) async {
    final nameCtrl = TextEditingController(
      text: (plan?['name'] ?? '').toString(),
    );
    final priceCtrl = TextEditingController(
      text: (plan?['price'] ?? '').toString(),
    );
    final sessionsCtrl = TextEditingController(
      text: (plan?['sessionsPerMonth'] ?? 4).toString(),
    );
    bool active = plan?['active'] != false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF19191C),
          title: Text(
            plan == null ? 'Novo plano' : 'Editar plano',
            style: const TextStyle(color: Color(0xFFD4AF37)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome do plano'),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Preço mensal'),
              ),
              TextField(
                controller: sessionsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Sessões por mês',
                ),
              ),
              SwitchListTile(
                title: const Text('Ativo'),
                value: active,
                onChanged: (v) => setLocal(() => active = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final payload = JsonMap.from(plan ?? {});
                payload['id'] = plan?['id'] ?? '';
                payload['name'] = nameCtrl.text.trim();
                payload['price'] = _asDouble(priceCtrl.text);
                payload['sessionsPerMonth'] =
                    _asInt(sessionsCtrl.text, 4);
                payload['active'] = active;
                await _savePlan(payload);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    priceCtrl.dispose();
    sessionsCtrl.dispose();
  }
     Widget _pausesTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle(
          'Bloqueios e pausas',
          subtitle: 'Horários indisponíveis para agendamento',
        ),
        _goldButton(
          label: 'Adicionar bloqueio',
          icon: Icons.add,
          onPressed: () => _showPauseEditor(),
        ),
        const SizedBox(height: 12),
        if (_pauses.isEmpty)
          _emptyState('Nenhum bloqueio cadastrado.')
        else
          ..._pauses.map(
            (p) => _panel(
              child: Row(
                children: [
                  const Icon(
                    Icons.block,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (p['date'] ?? '').toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${p['startTime'] ?? ''} até ${p['endTime'] ?? ''}',
                          style: const TextStyle(color: Colors.white60),
                        ),
                        Text(
                          (p['reason'] ?? 'Pausa').toString(),
                          style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => _deletePause((p['id'] ?? '').toString()),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showPauseEditor() async {
    final dateCtrl = TextEditingController(
      text: _formatDate(DateTime.now()),
    );
    final startCtrl = TextEditingController(text: '12:00');
    final endCtrl = TextEditingController(text: '13:00');
    final reasonCtrl = TextEditingController(text: 'Pausa');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF19191C),
        title: const Text(
          'Novo bloqueio',
          style: TextStyle(color: Color(0xFFD4AF37)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Data (dd/mm/aaaa)',
                ),
              ),
              TextField(
                controller: startCtrl,
                decoration: const InputDecoration(
                  labelText: 'Horário inicial',
                ),
              ),
              TextField(
                controller: endCtrl,
                decoration: const InputDecoration(
                  labelText: 'Horário final',
                ),
              ),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: 'Motivo'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _savePause({
                'date': _normalizeDateShared(dateCtrl.text),
                'startTime': _normalizeTimeShared(startCtrl.text),
                'endTime': _normalizeTimeShared(endCtrl.text),
                'reason': reasonCtrl.text.trim(),
                'active': true,
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    dateCtrl.dispose();
    startCtrl.dispose();
    endCtrl.dispose();
    reasonCtrl.dispose();
  }

  Widget _expedienteTab() {
    const days = {
      '1': 'Segunda-feira',
      '2': 'Terça-feira',
      '3': 'Quarta-feira',
      '4': 'Quinta-feira',
      '5': 'Sexta-feira',
      '6': 'Sábado',
      '0': 'Domingo',
    };

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle(
          'Horário de funcionamento',
          subtitle: 'Configure os períodos de atendimento',
        ),
        ...days.entries.map((entry) {
          final d = entry.key;
          final info = _expediente[d] ?? {};
          return _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    entry.value,
                    style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  value: info['active'] != false,
                  onChanged: (v) {
                    setState(() => _expediente[d]!['active'] = v);
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _expControllers['${d}_t1Ini'],
                        decoration: const InputDecoration(
                          labelText: 'Início manhã',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _expControllers['${d}_t1Fim'],
                        decoration: const InputDecoration(
                          labelText: 'Fim manhã',
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _expControllers['${d}_t2Ini'],
                        decoration: const InputDecoration(
                          labelText: 'Início tarde',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _expControllers['${d}_t2Fim'],
                        decoration: const InputDecoration(
                          labelText: 'Fim tarde',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        _goldButton(
          label: 'Salvar horário de funcionamento',
          icon: Icons.save,
          onPressed: _saveExpedienteAndSync,
        ),
      ],
    );
  }
     Widget _settingsTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _sectionTitle('Configurações'),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Duração padrão da grade',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: _gridServiceDurationMinutes,
                decoration: const InputDecoration(
                  labelText: 'Duração padrão (minutos)',
                ),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Usar duração do serviço')),
                  DropdownMenuItem(value: 15, child: Text('15 minutos')),
                  DropdownMenuItem(value: 20, child: Text('20 minutos')),
                  DropdownMenuItem(value: 30, child: Text('30 minutos')),
                  DropdownMenuItem(value: 40, child: Text('40 minutos')),
                  DropdownMenuItem(value: 45, child: Text('45 minutos')),
                  DropdownMenuItem(value: 60, child: Text('60 minutos')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _gridServiceDurationMinutes = v);
                  }
                },
              ),
              const SizedBox(height: 10),
              _goldButton(
                label: 'Salvar configuração da grade',
                icon: Icons.save,
                onPressed: _saveExpedienteAndSync,
              ),
            ],
          ),
        ),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Alterar palavra-passe',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _newPassController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nova palavra-passe',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              _goldButton(
                label: 'Guardar palavra-passe',
                icon: Icons.lock,
                onPressed: () => _saveNewAdminPass(_newPassController.text),
              ),
            ],
          ),
        ),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sincronização',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _statusMsg,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 10),
              _goldButton(
                label: 'Sincronizar agora',
                icon: Icons.sync,
                onPressed: _syncAll,
              ),
            ],
          ),
        ),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sessão',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _goldButton(
                label: 'Sair da conta',
                icon: Icons.logout,
                onPressed: _logoutAccount,
              ),
            ],
          ),
        ),
      ],
    );
     }
        @override
  Widget build(BuildContext context) {
    if (!_unlocked) return _loginScreen();

    final tabs = [
      _dashboardTab(),
      _agendaTab(),
      _accountingTab(),
      _clientsTab(),
      _plansTab(),
      _barberReportsTab(),
      _barbersTab(),
      _catalogTab(),
      _pausesTab(),
      _expedienteTab(),
      _settingsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111113),
        title: const Text(
          'MR JONE • GESTÃO',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: _syncAll,
            icon: const Icon(Icons.refresh, color: Color(0xFFD4AF37)),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: _logoutAccount,
            icon: const Icon(Icons.logout, color: Colors.white70),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF18181B),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.circle,
                  color: Colors.greenAccent,
                  size: 9,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _statusMsg,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ),
                if (_loading)
                  const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: tabs[_tabIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111113),
        indicatorColor: const Color(0xFFD4AF37).withOpacity(0.2),
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) {
          setState(() => _tabIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Agenda',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Financeiro',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_membership_outlined),
            selectedIcon: Icon(Icons.card_membership),
            label: 'Planos',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Relatórios',
          ),
          NavigationDestination(
            icon: Icon(Icons.content_cut_outlined),
            selectedIcon: Icon(Icons.content_cut),
            label: 'Equipe',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Serviços',
          ),
          NavigationDestination(
            icon: Icon(Icons.block_outlined),
            selectedIcon: Icon(Icons.block),
            label: 'Bloqueios',
          ),
          NavigationDestination(
            icon: Icon(Icons.access_time_outlined),
            selectedIcon: Icon(Icons.access_time),
            label: 'Horários',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Config.',
          ),
        ],
      ),
    );
  }
} 
      
