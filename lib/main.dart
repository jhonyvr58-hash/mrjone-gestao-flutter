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
    'https://mrjone-agenda-v2-default-rtdb.firebaseio.com/';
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
  {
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

void _ensureFirebaseSuccess(http.Response response, String operation) {
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw http.ClientException(
      'Firebase recusou a operação ($operation): HTTP${response.statusCode}.',
      response.request?.url,
    );
  }
}

Future<void> _rtdbPut(String path, Object body) async {
  final response = await http
      .put(
        Uri.parse('$kFirebaseDbUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
      .timeout(kHttpTimeout);
  _ensureFirebaseSuccess(response, 'PUT $path');
}

Future<void> _rtdbPatch(String path, JsonMap body) async {
  final response = await http
      .patch(
        Uri.parse('$kFirebaseDbUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
      .timeout(kHttpTimeout);
  _ensureFirebaseSuccess(response, 'PATCH $path');
}

Future<void> _rtdbDelete(String path) async {
  final response = await http
      .delete(Uri.parse('$kFirebaseDbUrl$path'))
      .timeout(kHttpTimeout);
  _ensureFirebaseSuccess(response, 'DELETE $path');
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
  final explicitId = (b['bookingId'] ?? b['clientBookingId'] ?? b['uid'] ?? '')
      .toString()
      .trim();
  if (explicitId.isNotEmpty) {
    return 'id:${explicitId.toLowerCase()}';
  }

  final sourceNode = (b['_sourceNode'] ?? '').toString().trim();
  final date = _normalizeDateShared(_extractBookingDateRaw(b));
  final time = _normalizeTimeShared(_extractBookingTimeRaw(b));
  final barber = _canonicalBarberKeyShared(_extractBookingBarberRaw(b));
  final client = _normalizeNameShared(_extractBookingClientName(b));

  if (date.isNotEmpty && time.isNotEmpty) {
    return 'slot:$date\vert{}$time|$barber\vert{}$client|$sourceNode\vert{}$firebaseKey';
  }

  return 'fb:$sourceNode:$firebaseKey';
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

  for (final item in rawItems) {
    final k = (item['firebaseKey'] ?? '').toString();
    final dKey = _bookingDedupeKey(item, k);
    final existing = byDedupe[dKey];

    if (existing == null) {
      item['_mergedFirebaseKeys'] = <String>[if (k.isNotEmpty) k];
      byDedupe[dKey] = item;
    } else {
      final prevPrio = _bookingStatusPriority(existing);
      final currPrio = _bookingStatusPriority(item);
      final prevUpdated =
          (existing['updatedAt'] ?? existing['createdAt'] ?? '').toString();
      final currUpdated =
          (item['updatedAt'] ?? item['createdAt'] ?? '').toString();

      final bool currentIsBetter = currPrio > prevPrio ||
          (currPrio == prevPrio && currUpdated.compareTo(prevUpdated) >= 0);

      final mergedKeys = <String>{
        ...((existing['_mergedFirebaseKeys'] as List?)
                ?.map((e) => e.toString()) ??
            [(existing['firebaseKey'] ?? '').toString()]),
        if (k.isNotEmpty) k,
      }.where((e) => e.isNotEmpty).toList();

      if (currentIsBetter) {
        if (_extractBookingClientPhone(item).isEmpty &&
            _extractBookingClientPhone(existing).isNotEmpty) {
          item['clientPhone'] = _extractBookingClientPhone(existing);
          item['phone'] = _extractBookingClientPhone(existing);
        }
        item['_mergedFirebaseKeys'] = mergedKeys;
        byDedupe[dKey] = item;
      } else {
        if (_extractBookingClientPhone(existing).isEmpty &&
            _extractBookingClientPhone(item).isNotEmpty) {
          existing['clientPhone'] = _extractBookingClientPhone(item);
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

  return sorted;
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

      unawaited(
        _rtdbPatch('/bookings/$mirrorId.json', mirrorPayload)
            .catchError((Object error) {
          debugPrint('Falha ao espelhar agendamento no Firebase: $error');
        }),
      );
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

Future<void> _publishOccupiedSlotsFromBookings(
  List<JsonMap> bookings, {
  bool allowWipeEmpty = false,
}) async {
  try {
    if (bookings.isEmpty && !allowWipeEmpty) return;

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
        for (final it in (b['items'] as List).whereType()) {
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
      _rtdbPatch('/occupied_slots.json', {
        'byDate': byDate,
        'byBarberAndDate': byBarberAndDate,
        'slotMode': 'service_duration',
        'preventDoubleBooking': true,
        'updatedAt': DateTime.now().toIso8601String(),
      }),
      if (activeSiteBookings.isNotEmpty)
        _rtdbPatch('/site_bookings.json', activeSiteBookings),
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
        if (sig.isNotEmpty) currentSignatures.add(sig);
        if (fKey.isNotEmpty) currentSignatures.add('fb:$fKey');

        final alreadyKnown = (sig.isNotEmpty && knownSet.contains(sig)) ||
            (fKey.isNotEmpty && knownSet.contains('fb:$fKey'));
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
  await checkNewBookingsBg();

  Timer.periodic(const Duration(seconds: 10), (_) async {
    await checkNewBookingsBg();
  });
}

Future<void> _initBackgroundService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: _onStartBackground,
      autoStart: true,
      isForegroundMode: true,
      notificationChannelId: 'mrjone_bg_monitor',
      initialNotificationTitle: 'Barbearia Mr Jone • Gestão Ativa',
      initialNotificationContent:
          'Sincronizando horários por duração dos serviços',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: _onStartBackground,
    ),
  );
  await service.startService();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initNotifications();
  await _initBackgroundService();
  runApp(const MrJoneGestaoApp());
}

class MrJoneGestaoApp extends StatelessWidget {
  const MrJoneGestaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barbearia Mr Jone • Gestão Completa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0C),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFFF3D97E),
          surface: Color(0xFF141417),
        ),
      ),
      home: const GestaoHomePage(),
    );
  }
}

class GestaoHomePage extends StatefulWidget {
  const GestaoHomePage({super.key});

  @override
  State<GestaoHomePage> createState() => _GestaoHomePageState();
}

class _GestaoHomePageState extends State<GestaoHomePage> {
  bool _unlocked = false;
  bool _loading = false;
  bool _fetchingBookings = false;
  bool _publishingConfig = false;
  bool _savingBarber = false;
  int _tabIndex = 0;
  int _selectedBarberTabIdx = 0;

  bool _onlyCompletedInAccounting = true;
  String _accountingPeriodFilter = 'diario';
  String _barberReportPeriod = 'mensal';

  DateTime _gridSelectedDate = DateTime.now();
  String _clientSearchQuery = '';

  String _statusMsg = 'A aguardar ligação ao Firebase';
  String _adminPass = kDefaultAdminPass;

  int _gridServiceDurationMinutes = 0;
  String _gridSelectedServiceId = 'all';

  final TextEditingController _passController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final Map<String, TextEditingController> _expControllers = {};

  Map<String, JsonMap> _expediente = {};
  List<JsonMap> _pauses = [];
  List<JsonMap> _bookings = [];
  List<JsonMap> _newAlerts = [];
  List<JsonMap> _services = [];
  List<JsonMap> _plans = [];
  List<JsonMap> _barbers = [];
  List<JsonMap> _clients = [];
  List<JsonMap> _planMembers = [];

  final Set<String> _knownSignatures = {};
  bool _firstLoadDone = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _services = kDefaultServices.map((e) => JsonMap.from(e)).toList();
    _plans = kDefaultPlans.map((e) => JsonMap.from(e)).toList();
    _barbers = kDefaultBarbers.map((e) => JsonMap.from(e)).toList();
    _expediente = _cloneDefaultExpediente();
    _rebuildExpedienteControllers();
    _loadSavedSessionAndPass();
  }

  Map<String, JsonMap> _cloneDefaultExpediente() {
    final Map<String, JsonMap> copy = {};
    kDefaultExpediente.forEach((k, v) {
      copy[k] = JsonMap.from(v);
    });
    return copy;
  }

  void _rebuildExpedienteControllers() {
    for (final c in _expControllers.values) {
      c.dispose();
    }
    _expControllers.clear();

    for (final d in ['1', '2', '3', '4', '5', '6', '0']) {
      final info = _expediente[d] ?? {};
      _expControllers['${d}_t1Ini'] =
          TextEditingController(text: (info['t1Inicio'] ?? '09:00').toString());
      _expControllers['${d}_t1Fim'] =
          TextEditingController(text: (info['t1Fim'] ?? '12:00').toString());
      _expControllers['${d}_t2Ini'] =
          TextEditingController(text: (info['t2Inicio'] ?? '14:00').toString());
      _expControllers['${d}_t2Fim'] =
          TextEditingController(text: (info['t2Fim'] ?? '19:00').toString());
    }
  }

  void _syncExpedienteFromControllers() {
    for (final d in ['1', '2', '3', '4', '5', '6', '0']) {
      if (_expediente[d] == null) continue;
      final t1Ini = _expControllers['${d}_t1Ini']?.text.trim();
      final t1Fim = _expControllers['${d}_t1Fim']?.text.trim();
      final t2Ini = _expControllers['${d}_t2Ini']?.text.trim();
      final t2Fim = _expControllers['${d}_t2Fim']?.text.trim();
      if (t1Ini != null && t1Ini.isNotEmpty) {
        _expediente[d]!['t1Inicio'] = _normalizeTimeShared(t1Ini);
      }
      if (t1Fim != null && t1Fim.isNotEmpty) {
        _expediente[d]!['t1Fim'] = _normalizeTimeShared(t1Fim);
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
              .whereType()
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
              .whereType()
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
      if (!mounted) return;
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
      if (!mounted) return;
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
        try {
          await _rtdbDelete('/bookings/$k.json');
          await _rtdbDelete('/site_bookings/$k.json');
          await _rtdbDelete('/agendamentos/$k.json');
        } catch (_) {}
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

    await _publishOccupiedSlotsFromBookings(remaining, allowWipeEmpty: true);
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
        final fKey = (item['firebaseKey'] ?? '').toString();
        final sig = _bookingDedupeKey(item, fKey);
        if (sig.isNotEmpty) allSignatures.add(sig);
        if (fKey.isNotEmpty) allSignatures.add('fb:$fKey');

        final alreadyKnown = (sig.isNotEmpty && _knownSignatures.contains(sig)) ||
            (fKey.isNotEmpty && _knownSignatures.contains('fb:$fKey'));

        if (_firstLoadDone && !alreadyKnown) {
          brandNew.add(item);
        }

        if (sig.isNotEmpty) _knownSignatures.add(sig);
        if (fKey.isNotEmpty) _knownSignatures.add('fb:$fKey');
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
              final parsedComm =
                  _parseMoneyValueShared(item['commission'] ?? 50.0);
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
        final preservedIdx = _barbers.indexWhere((b) =>
            _canonicalBarberKeyShared((b['name'] ?? '').toString()) ==
            _canonicalBarberKeyShared(currentActiveName));
        _selectedBarberTabIdx = preservedIdx >= 0 ? preservedIdx : 0;
      });
    } catch (_) {}
  }

  Future<void> _saveBarber({
    JsonMap? existing,
    required String name,
    required String role,
    required double commission,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;
    _savingBarber = true;
    try {
      final cleanRole = role.trim().isEmpty ? 'Barbeiro' : role.trim();
      final cleanComm = commission.clamp(0.0, 100.0);

      final id = (existing?['id'] ??
              'brb_${_normalizeNameShared(cleanName).replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}')
          .toString();

      final payload = {
        'id': id,
        'name': cleanName,
        'role': cleanRole,
        'commission': cleanComm,
        'active': true,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      await _rtdbPut('/barbers/$id.json', payload);

      if (!mounted) return;
      setState(() {
        final idx = _barbers.indexWhere((e) =>
            (e['id'] ?? '').toString() == id ||
            _canonicalBarberKeyShared((e['name'] ?? '').toString()) ==
                _canonicalBarberKeyShared(cleanName));
        if (idx >= 0) {
          _barbers[idx] = payload;
        } else {
          _barbers.add(payload);
        }
      });

      await _publishAllConfigToSite(showFeedback: true);
    } finally {
      _savingBarber = false;
    }
  }
  Future<void> _deleteBarber(JsonMap barber) async {
    final id = (barber['id'] ?? '').toString().trim();
    final bName = (barber['name'] ?? 'Barbeiro').toString();
    _savingBarber = true;
    try {
      if (id.isNotEmpty) {
        await _rtdbDelete('/barbers/$id.json');
      }

      if (!mounted) return;
      setState(() {
        _barbers.removeWhere((item) {
          final sameId =
              id.isNotEmpty && (item['id'] ?? '').toString().trim() == id;
          final sameName =
              _canonicalBarberKeyShared((item['name'] ?? '').toString()) ==
                  _canonicalBarberKeyShared(bName);
          return sameId || sameName;
        });
        if (_barbers.isEmpty) {
          _barbers.add(JsonMap.from(kDefaultBarbers.first));
        }
        if (_selectedBarberTabIdx >= _barbers.length) {
          _selectedBarberTabIdx = 0;
        }
      });

      await _publishAllConfigToSite(showFeedback: true);
    } finally {
      _savingBarber = false;
    }
  }

  DateTime? _parseDateString(String raw) => _parseDateShared(raw);

  String _formatDateBR(DateTime dt) => _formatDateBRShared(dt);

  String _weekdayFullName(DateTime dt) {
    final key = _expedienteKeyForDate(dt);
    final name = (_expediente[key]?['name'] ?? '').toString();
    if (name.isNotEmpty) return name;
    const names = [
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado',
      'Domingo',
    ];
    return names[(dt.weekday - 1).clamp(0, 6)];
  }

  JsonMap? _findPlanMember({
    String? clientName,
    String? clientPhone,
  }) {
    final normPhone = _normalizePhone(clientPhone ?? '');
    final cleanName = _normalizeNameShared(clientName ?? '');

    for (final m in _planMembers) {
      final mPhone = _normalizePhone((m['phone'] ?? '').toString());
      final mName = _normalizeNameShared((m['clientName'] ?? '').toString());

      if (normPhone.isNotEmpty && mPhone.isNotEmpty && normPhone == mPhone) {
        return m;
      }
      if (cleanName.isNotEmpty && mName.isNotEmpty && cleanName == mName) {
        return m;
      }
    }
    return null;
  }

  bool _isPlanMemberValid(Map member) {
    if (member['active'] == false) return false;
    final expDt = _parseDateString((member['expiresAt'] ?? '').toString());
    if (expDt == null) return true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expDt.year, expDt.month, expDt.day);
    return !expiry.isBefore(today);
  }

  List<JsonMap> _allowedCatalogOptions({
    String? clientName,
    String? clientPhone,
  }) {
    final member = _findPlanMember(
      clientName: clientName,
      clientPhone: clientPhone,
    );

    if (member != null) {
      if (_isPlanMemberValid(member)) {
        final assignedPlanName =
            _normalizeNameShared((member['planName'] ?? '').toString());
        final List<JsonMap> planOnly = [];

        for (final p in _plans) {
          if (p['active'] == false) continue;
          final pName = (p['name'] ?? '').toString();
          final pNorm = _normalizeNameShared(pName);
          if (assignedPlanName.isEmpty ||
              pNorm == assignedPlanName ||
              pNorm.contains(assignedPlanName) ||
              assignedPlanName.contains(pNorm)) {
            planOnly.add({
              'id': (p['id'] ?? '').toString(),
              'name': pName,
              'price': _parseMoneyValueShared(p['price']),
              'duration': int.tryParse('${p['duration'] ?? 40}') ?? 40,
              'isPlan': true,
              'sessionsPerMonth':
                  int.tryParse('${p['sessionsPerMonth'] ?? 4}') ?? 4,
              'mode': 'plan_only',
            });
          }
        }

        if (planOnly.isNotEmpty) return planOnly;

        return [
          {
            'id': (member['planId'] ?? '').toString(),
            'name': (member['planName'] ?? 'Plano Mensal').toString(),
            'price': _parseMoneyValueShared(member['planPrice']),
            'duration': int.tryParse('${member['duration'] ?? 40}') ?? 40,
            'isPlan': true,
            'sessionsPerMonth':
                int.tryParse('${member['sessionsPerMonth'] ?? 4}') ?? 4,
            'mode': 'plan_only',
          }
        ];
      } else {
        final List<JsonMap> avulsosOnly = [];
        for (final s in _services) {
          if (s['active'] == false) continue;
          avulsosOnly.add({
            'id': (s['id'] ?? '').toString(),
            'name': (s['name'] ?? '').toString(),
            'price': _parseMoneyValueShared(s['price']),
            'duration': int.tryParse('${s['duration'] ?? 30}') ?? 30,
            'isPlan': false,
            'sessionsPerMonth': 1,
            'mode': 'expired_avulso_only',
          });
        }
        return avulsosOnly;
      }
    }

    final List<JsonMap> all = [];
    for (final s in _services) {
      if (s['active'] == false) continue;
      all.add({
        'id': (s['id'] ?? '').toString(),
        'name': (s['name'] ?? '').toString(),
        'price': _parseMoneyValueShared(s['price']),
        'duration': int.tryParse('${s['duration'] ?? 30}') ?? 30,
        'isPlan': false,
        'sessionsPerMonth': 1,
        'mode': 'normal',
      });
    }
    for (final p in _plans) {
      if (p['active'] == false) continue;
      all.add({
        'id': (p['id'] ?? '').toString(),
        'name': (p['name'] ?? '').toString(),
        'price': _parseMoneyValueShared(p['price']),
        'duration': int.tryParse('${p['duration'] ?? 40}') ?? 40,
        'isPlan': true,
        'sessionsPerMonth': int.tryParse('${p['sessionsPerMonth'] ?? 4}') ?? 4,
        'mode': 'normal',
      });
    }
    return all;
  }

  int? _timeToMinutes(String raw) {
    final cleanInput = raw.trim().replaceAll(RegExp(r'[hH]'), ':');
    final match = RegExp(r'(\d{1,2}:\d{2})').firstMatch(cleanInput);
    final clean = match != null ? match.group(1)! : cleanInput;
    if (clean.isEmpty) return null;
    final parts = clean.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  String _minutesToTime(int mins) {
    final clamped = mins.clamp(0, 23 * 60 + 59);
    final h = (clamped ~/ 60).toString().padLeft(2, '0');
    final m = (clamped % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _expedienteKeyForDate(DateTime dt) {
    if (dt.weekday == DateTime.sunday) return '0';
    return dt.weekday.toString();
  }

  int _bookingDurationMinutes(Map b) {
    if (b['items'] is List && (b['items'] as List).isNotEmpty) {
      int total = 0;
      for (final it in (b['items'] as List).whereType()) {
        total += int.tryParse('${it['duration'] ?? 30}') ?? 30;
      }
      if (total > 0) return total;
    }
    final directDur = int.tryParse('${b['duration'] ?? 0}') ?? 0;
    if (directDur > 0) return directDur;

    final srvName = _normalizeNameShared(
        (b['serviceName'] ?? b['service'] ?? '').toString());
    if (srvName.isNotEmpty) {
      for (final s in [..._services, ..._plans]) {
        if (_normalizeNameShared((s['name'] ?? '').toString()) == srvName) {
          return int.tryParse('${s['duration'] ?? 40}') ?? 40;
        }
      }
    }
    return 40;
  }

  bool _sameBarberName(String? a, String? b) {
    final x = _canonicalBarberKeyShared(a ?? '');
    final y = _canonicalBarberKeyShared(b ?? '');
    if (x.isEmpty || y.isEmpty) return false;
    return x == y;
  }

  bool _isSameDay(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _hasBookingConflict({
    required DateTime day,
    required int startMin,
    required int durationMin,
    required String barberName,
    String? ignoreBookingKey,
  }) {
    final int endMin = startMin + durationMin;

    for (final b in _bookings) {
      final st = (b['status'] ?? 'confirmado').toString().trim().toLowerCase();
      if (st == 'cancelado' || st == 'cancelada') continue;

      if (ignoreBookingKey != null &&
          ignoreBookingKey.isNotEmpty &&
          _allKeysForBooking(b).contains(ignoreBookingKey)) {
        continue;
      }

      final bDt = _parseBookingDate(b);
      if (bDt == null || !_isSameDay(bDt, day)) continue;

      if (!_sameBarberName(_extractBookingBarberRaw(b), barberName)) {
        continue;
      }

      final bStart = _timeToMinutes(_extractBookingTimeRaw(b));
      if (bStart == null) continue;
      final bEnd = bStart + _bookingDurationMinutes(b);

      if (startMin < bEnd && endMin > bStart) {
        return true;
      }
    }
    return false;
  }
  double _lookupPriceByServiceName(String rawName) {
    final norm = _normalizeNameShared(rawName);
    if (norm.isEmpty) return 0.0;

    for (final s in _services) {
      final sn = _normalizeNameShared((s['name'] ?? '').toString());
      if (sn == norm ||
          (sn.isNotEmpty && (sn.contains(norm) || norm.contains(sn)))) {
        final p = _parseMoneyValueShared(s['price']);
        if (p > 0) return p;
      }
    }
    for (final pItem in _plans) {
      final pn = _normalizeNameShared((pItem['name'] ?? '').toString());
      if (pn == norm ||
          (pn.isNotEmpty && (pn.contains(norm) || norm.contains(pn)))) {
        final pr = _parseMoneyValueShared(pItem['price']);
        final sess = int.tryParse('${pItem['sessionsPerMonth'] ?? 4}') ?? 4;
        if (pr > 0) return pr / (sess <= 0 ? 4 : sess);
      }
    }

    if (norm.contains('cabelo') && norm.contains('barba')) return 65.0;
    if (norm.contains('platinado') || norm.contains('luzes')) return 100.0;
    if (norm.contains('maquina') || norm.contains('pente')) return 35.0;
    if (norm.contains('cabelo') ||
        norm.contains('corte') ||
        norm.contains('degrade') ||
        norm.contains('disfarcado')) {
      return 40.0;
    }
    if (norm.contains('barba')) return 30.0;
    if (norm.contains('pigment')) return 15.0;
    if (norm.contains('pe')) return 10.0;
    if (norm.contains('sobrancelha')) return 8.0;

    return 40.0;
  }

  double _getBarberCommissionPct(String? barberName) {
    final target = _canonicalBarberKeyShared(barberName ?? '');
    if (target.isNotEmpty) {
      for (final b in _barbers) {
        final bName = _canonicalBarberKeyShared((b['name'] ?? '').toString());
        if (bName == target) {
          final val = _parseMoneyValueShared(b['commission'] ?? 50.0);
          return val.clamp(0.0, 100.0);
        }
      }
    }
    return 50.0;
  }

  double _calcReceitaItem(Map item) {
    double price = _parseMoneyValueShared(item['price'] ?? item['valor'] ?? 0);
    if (price <= 0 && item['name'] != null) {
      price = _lookupPriceByServiceName(item['name'].toString());
    }
    final bool isPlan = item['isPlan'] == true;
    final int sessions = int.tryParse('${item['sessionsPerMonth'] ?? 4}') ?? 4;
    return isPlan ? (price / (sessions <= 0 ? 4 : sessions)) : price;
  }

  double _calcBookingValue(Map b) {
    double sum = 0;
    final items = b['items'];
    if (items is List) {
      for (final it in items.whereType()) {
        sum += _calcReceitaItem(it);
      }
    }
    if (sum <= 0) {
      for (final k in ['price', 'total', 'valor', 'amount', 'servicePrice']) {
        final v = _parseMoneyValueShared(b[k]);
        if (v > 0) {
          sum = v;
          break;
        }
      }
    }
    if (sum <= 0) {
      final srvText =
          (b['serviceName'] ?? b['service'] ?? b['servico'] ?? '').toString();
      sum = _lookupPriceByServiceName(srvText);
    }
    return sum;
  }

  double _calcBookingCommission(Map b) {
    final pct = _getBarberCommissionPct(_extractBookingBarberRaw(b));
    return _calcBookingValue(b) * (pct / 100.0);
  }

  double _calcBookingShopNet(Map b) {
    final total = _calcBookingValue(b);
    final barberShare = _calcBookingCommission(b);
    return (total - barberShare).clamp(0.0, double.infinity);
  }

  bool _isCompletedStatus(Map b) {
    final st = (b['status'] ?? 'confirmado').toString().trim().toLowerCase();
    return st == 'concluído' || st == 'concluido';
  }

  DateTime? _parseBookingDate(Map b) {
    final rawDate = _extractBookingDateRaw(b);
    if (rawDate.isNotEmpty) {
      final parsed = _parseDateString(rawDate);
      if (parsed != null) return parsed;
    }
    final created = (b['createdAt'] ?? '').toString().trim();
    if (created.isNotEmpty) {
      final parsed = DateTime.tryParse(created);
      if (parsed != null) {
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
    }
    return null;
  }

  bool _matchesPeriod(Map b, String period) {
    final dt = _parseBookingDate(b);
    if (dt == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (period == 'diario') {
      return dt.year == today.year &&
          dt.month == today.month &&
          dt.day == today.day;
    }
    if (period == 'mensal') {
      return dt.year == today.year && dt.month == today.month;
    }
    final weekStart = today.subtract(const Duration(days: 6));
    final weekEnd = today.add(const Duration(days: 1));
    return !dt.isBefore(weekStart) && dt.isBefore(weekEnd);
  }

  bool _shouldCountBooking(Map b, {bool onlyCompleted = true}) {
    final st = (b['status'] ?? 'confirmado').toString().trim().toLowerCase();
    if (st == 'cancelado' ||
        st == 'cancelada' ||
        st == 'não concluído' ||
        st == 'nao concluido') {
      return false;
    }
    if (onlyCompleted) {
      return st == 'concluído' || st == 'concluido';
    }
    return true;
  }
  JsonMap _periodFinancialSummary(
    String period, {
    bool onlyCompleted = true,
  }) {
    double faturamento = 0;
    double comissao = 0;
    double barbearia = 0;
    int count = 0;
    for (final b in _bookings) {
      if (!_shouldCountBooking(b, onlyCompleted: onlyCompleted)) continue;
      if (!_matchesPeriod(b, period)) continue;
      final r = _calcBookingValue(b);
      final c = _calcBookingCommission(b);
      final l = (r - c).clamp(0.0, double.infinity);
      faturamento += r;
      comissao += c;
      barbearia += l;
      count++;
    }
    return {
      'faturamento': faturamento,
      'comissao': comissao,
      'barbearia': barbearia,
      'count': count,
    };
  }

  List<String> _allKeysForBooking(Map b) {
    final list = <String>[];
    final mainKey = (b['firebaseKey'] ?? '').toString();
    if (mainKey.isNotEmpty) list.add(mainKey);
    if (b['_mergedFirebaseKeys'] is List) {
      for (final mk in (b['_mergedFirebaseKeys'] as List)) {
        if (mk.toString().isNotEmpty) list.add(mk.toString());
      }
    }
    return list.toSet().toList();
  }

  Future<void> _patchBookingKeys(
    List<String> keys,
    JsonMap patch,
  ) async {
    final cleanKeys = keys.where((k) => k.isNotEmpty).toSet().toList();
    if (cleanKeys.isEmpty) return;

    for (final k in cleanKeys) {
      await _rtdbPatch('/bookings/$k.json', patch);
      await _rtdbPatch('/site_bookings/$k.json', patch);
      await _rtdbPatch('/agendamentos/$k.json', patch);
    }
    await _publishAllConfigToSite();
  }

  String _buildServiceSummary(Map b) {
    final List<String> srvNames = [];
    if (b['items'] is List) {
      for (final it in (b['items'] as List).whereType()) {
        if (it['name'] != null) {
          srvNames.add(it['name'].toString());
        }
      }
    }
    if (srvNames.isNotEmpty) return srvNames.join(' + ');
    final fallback = (b['serviceName'] ?? b['service'] ?? '').toString().trim();
    return fallback.isEmpty ? 'Cabelo Disfarçado / Degradê' : fallback;
  }

  Future<void> _openWhatsApp(Map b, {bool rescheduled = false}) async {
    final client = _extractBookingClientName(b);
    final dateLbl = _extractBookingDateRaw(b);
    final timeLbl = _extractBookingTimeRaw(b);
    final barber = _extractBookingBarberRaw(b);
    final srvSummary = _buildServiceSummary(b);

    final rawPhone =
        _extractBookingClientPhone(b).replaceAll(RegExp(r'\D'), '');

    String normalizedPhone = rawPhone;
    if (normalizedPhone.length >= 10 && !normalizedPhone.startsWith('55')) {
      normalizedPhone = '55$normalizedPhone';
    }

    final reminderText = rescheduled
        ? 'Olá $client! Seu horário na *Barbearia Mr Jone* foi atualizado para *$dateLbl* às *$timeLbl* ($srvSummary com *$barber*). Estamos à disposição!'
        : 'Olá $client! Lembrete da *Barbearia Mr Jone*: seu horário está marcado para *$dateLbl* às *$timeLbl* ($srvSummary com *$barber*). Estamos à sua espera!';

    final encodedMsg = Uri.encodeComponent(reminderText);
    final Uri waUri = normalizedPhone.length >= 12
        ? Uri.parse(
            'https://api.whatsapp.com/send?phone=$normalizedPhone&text=$encodedMsg')
        : Uri.parse('https://api.whatsapp.com/send?text=$encodedMsg');

    try {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (!_unlocked) {
      return Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF141417),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0x55D4AF37)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.content_cut,
                      size: 48, color: Color(0xFFD4AF37)),
                  const SizedBox(height: 12),
                  const Text(
                    'BARBEARIA MR JONE',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF3D97E),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _passController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _checkPass(),
                    decoration: InputDecoration(
                      labelText: 'Palavra-passe Admin',
                      prefixIcon: const Icon(Icons.lock_outline,
                          color: Color(0xFFD4AF37)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                      ),
                      onPressed: _checkPass,
                      child: const Text('ENTRAR NA GESTÃO',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final List<Widget> tabs = [
      _buildAgendaAndAccountingTab(),
      _buildCatalogTab(),
      _buildExpedienteTab(),
      _buildClientsAndPlansTab(),
      _buildBarbersTab(),
      _buildSettingsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF141417),
        title: const Text(
          'MR JONE • GESTÃO COMPLETA',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF3D97E),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFD4AF37)),
            onPressed: _syncAll,
          ),
        ],
      ),
      body: IndexedStack(index: _tabIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (idx) => setState(() => _tabIndex = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF141417),
        selectedItemColor: const Color(0xFFD4AF37),
        unselectedItemColor: Colors.white60,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_view_day), label: 'Agenda/Caixa'),
          BottomNavigationBarItem(
              icon: Icon(Icons.attach_money), label: 'Preços'),
          BottomNavigationBarItem(
              icon: Icon(Icons.access_time), label: 'Horários'),
          BottomNavigationBarItem(
              icon: Icon(Icons.card_membership), label: 'Planos/Cli'),
          BottomNavigationBarItem(
              icon: Icon(Icons.people), label: 'Barbeiros'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Ajustes'),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1915),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x44D4AF37)),
      ),
      child: Row(
        children: [
          const Icon(Icons.sync, size: 16, color: Color(0xFFD4AF37)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _statusMsg,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgendaAndAccountingTab() {
    final diario = _periodFinancialSummary('diario',
        onlyCompleted: _onlyCompletedInAccounting);
    final semanal = _periodFinancialSummary('semanal',
        onlyCompleted: _onlyCompletedInAccounting);
    final mensal = _periodFinancialSummary('mensal',
        onlyCompleted: _onlyCompletedInAccounting);

    final accountingFilteredBookings = _bookings.where((b) {
      if (!_shouldCountBooking(b, onlyCompleted: _onlyCompletedInAccounting)) {
        return false;
      }
      return _matchesPeriod(b, _accountingPeriodFilter);
    }).toList();

    return RefreshIndicator(
      onRefresh: _syncAll,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildHeaderBanner(),
          _buildScheduleGridSection(),
          Card(
            color: const Color(0xFF141417),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0x44D4AF37)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'DIVISÃO DE FATURAMENTO (BRUTO / BARBEIRO / BARBEARIA)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF3D97E),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Text('Só concluídos',
                              style: TextStyle(fontSize: 10)),
                          Switch(
                            value: _onlyCompletedInAccounting,
                            activeThumbColor: const Color(0xFFD4AF37),
                            onChanged: (v) =>
                                setState(() => _onlyCompletedInAccounting = v),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Table(
                    border: TableBorder.all(color: const Color(0x33D4AF37)),
                    columnWidths: const {
                      0: FlexColumnWidth(1.2),
                      1: FlexColumnWidth(1.1),
                      2: FlexColumnWidth(1.1),
                      3: FlexColumnWidth(1.1),
                    },
                    children: [
                      const TableRow(
                        decoration: BoxDecoration(color: Color(0xFF231D09)),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(6),
                            child: Text('Período',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFF3D97E))),
                          ),
                          Padding(
                            padding: EdgeInsets.all(6),
                            child: Text('Total Bruto',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.greenAccent)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(6),
                            child: Text('Barbeiros',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orangeAccent)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(6),
                            child: Text('Barbearia',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.lightBlueAccent)),
                          ),
                        ],
                      ),
                      _buildAccountingTableRow('Diário', diario),
                      _buildAccountingTableRow('Semanal', semanal),
                      _buildAccountingTableRow('Mensal', mensal),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _periodChip('diario', 'Diário'),
                      const SizedBox(width: 6),
                      _periodChip('semanal', 'Semanal'),
                      const SizedBox(width: 6),
                      _periodChip('mensal', 'Mensal'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...accountingFilteredBookings.map((b) {
                    final total = _calcBookingValue(b);
                    final com = _calcBookingCommission(b);
                    final shop = _calcBookingShopNet(b);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B1B20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_extractBookingClientName(b)} • ${_extractBookingBarberRaw(b)} (${_extractBookingTimeRaw(b)})',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          Text(
                            'Bruto: R\$ ${total.toStringAsFixed(2)} | Brb: R\$ ${com.toStringAsFixed(2)} | Casa: R\$ ${shop.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.greenAccent,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildAccountingTableRow(String label, JsonMap data) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            '$label (${data['count']})',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            'R\$ ${(data['faturamento'] as double).toStringAsFixed(2)}',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.greenAccent),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            'R\$ ${(data['comissao'] as double).toStringAsFixed(2)}',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            'R\$ ${(data['barbearia'] as double).toStringAsFixed(2)}',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.lightBlueAccent),
          ),
        ),
      ],
    );
  }

  Widget _periodChip(String key, String label) {
    final selected = _accountingPeriodFilter == key;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      selectedColor: const Color(0xFFD4AF37),
      labelStyle: TextStyle(
        color: selected ? Colors.black : Colors.white,
        fontWeight: FontWeight.bold,
      ),
      onSelected: (_) => setState(() => _accountingPeriodFilter = key),
    );
  }

  Widget _buildBookedClientCard(JsonMap bk, String barberName) {
    final bool isDone = _isCompletedStatus(bk);
    final int startM = _timeToMinutes(_extractBookingTimeRaw(bk)) ?? 0;
    final int durM = _bookingDurationMinutes(bk);
    final String startStr = _minutesToTime(startM);
    final String endStr = _minutesToTime(startM + durM);
    final String cName = _extractBookingClientName(bk);
    final String cPhone = _extractBookingClientPhone(bk);
    final String srvSummary = _buildServiceSummary(bk);
    final double val = _calcBookingValue(bk);
    final double com = _calcBookingCommission(bk);
    final double shop = _calcBookingShopNet(bk);
    final String stLabel = (bk['status'] ?? 'confirmado').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDone ? const Color(0xFF132619) : const Color(0xFF261F0A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDone
              ? Colors.greenAccent.withValues(alpha: 0.7)
              : const Color(0xFFD4AF37),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isDone ? Colors.greenAccent : const Color(0xFFD4AF37),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$startStr até $endStr',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$cName • $startStr até $endStr (${durM}m)',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFFF3D97E),
                      ),
                    ),
                    if (cPhone.isNotEmpty)
                      Text('Tel: $cPhone',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white70)),
                    Text('$srvSummary • $barberName ($stLabel)',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.white)),
                    Text(
                      'Total: R\$ ${val.toStringAsFixed(2)} • Barbeiro: R\$ ${com.toStringAsFixed(2)} • Barbearia: R\$ ${shop.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_note,
                    color: Color(0xFFF3D97E), size: 26),
                onPressed: () => _openEditBookingDialog(bk),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _miniActionBtn(
                label: 'Trocar Serviço',
                icon: Icons.swap_horiz,
                color: const Color(0xFFF3D97E),
                onTap: () => _openEditBookingDialog(bk),
              ),
              _miniActionBtn(
                label: isDone ? 'Concluído ✓' : 'Concluir',
                icon: Icons.check_circle_outline,
                color: Colors.greenAccent,
                onTap: () async {
                  try {
                    final resolvedVal = _calcBookingValue(bk);
                    await _patchBookingKeys(_allKeysForBooking(bk), {
                      'status': 'concluído',
                      'attended': true,
                      'price': resolvedVal,
                      'total': resolvedVal,
                      'completedAt': DateTime.now().toIso8601String(),
                    });
                    await _fetchBookings(silent: true);
                  } catch (_) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Colors.redAccent,
                        content: Text('Falha ao concluir agendamento.'),
                      ),
                    );
                  }
                },
              ),
              _miniActionBtn(
                label: 'WhatsApp',
                icon: Icons.chat,
                color: Colors.lightGreenAccent,
                onTap: () => _openWhatsApp(bk),
              ),
              _miniActionBtn(
                label: 'Excluir',
                icon: Icons.delete_outline,
                color: Colors.redAccent,
                onTap: () => _deleteBookingAndFreeSiteSlot(bk),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<JsonMap> _buildServiceBasedTimelineItems({
    required DateTime day,
    required String barberFilter,
    required int serviceDurationMin,
  }) {
    final String expKey = _expedienteKeyForDate(day);
    final JsonMap dayExp = _expediente[expKey] ?? {};
    final bool isOpen = dayExp['ativo'] == true;

    final List<JsonMap> timeline = [];
    final List<JsonMap> dayBookings = [];

    for (final b in _bookings) {
      final st = (b['status'] ?? 'confirmado').toString().trim().toLowerCase();
      if (st == 'cancelado' || st == 'cancelada') continue;
      final bDt = _parseBookingDate(b);
      if (bDt == null || !_isSameDay(bDt, day)) continue;
      if (!_sameBarberName(_extractBookingBarberRaw(b), barberFilter)) continue;

      final startM = _timeToMinutes(_extractBookingTimeRaw(b));
      if (startM == null) continue;
      final bDur = _bookingDurationMinutes(b);
      final endM = startM + bDur;

      dayBookings.add({'booking': b, 'startMin': startM, 'endMin': endM});
      timeline.add({
        'type': 'booking',
        'startMin': startM,
        'endMin': endM,
        'booking': b,
      });
    }

    final List<JsonMap> dayPauses = [];
    for (final p in _pauses) {
      final pDt = _parseDateString((p['date'] ?? '').toString());
      if (pDt != null && !_isSameDay(pDt, day)) continue;
      final ps = _timeToMinutes((p['start'] ?? '').toString());
      final pe = _timeToMinutes((p['end'] ?? '').toString());
      if (ps != null && pe != null && pe > ps) {
        final pauseObj = {
          'type': 'pause',
          'startMin': ps,
          'endMin': pe,
          'reason': (p['reason'] ?? 'Pausa / Bloqueio').toString(),
        };
        dayPauses.add(pauseObj);
        timeline.add(pauseObj);
      }
    }

    if (isOpen) {
      final List<IntMap> turnos = [];
      final int? t1s =
          _timeToMinutes((dayExp['t1Inicio'] ?? '09:00').toString());
      final int? t1e = _timeToMinutes((dayExp['t1Fim'] ?? '12:00').toString());
      if (t1s != null && t1e != null && t1e > t1s) {
        turnos.add({'start': t1s, 'end': t1e});
      }
      if (dayExp['t2Ativo'] == true) {
        final int? t2s =
            _timeToMinutes((dayExp['t2Inicio'] ?? '14:00').toString());
        final int? t2e =
            _timeToMinutes((dayExp['t2Fim'] ?? '19:00').toString());
        if (t2s != null && t2e != null && t2e > t2s) {
          turnos.add({'start': t2s, 'end': t2e});
        }
      }

      final activeServices =
          _services.where((s) => s['active'] != false).toList();
      final int minServiceDuration = activeServices.isEmpty
          ? 10
          : activeServices
              .map((s) => int.tryParse('${s['duration'] ?? 40}') ?? 40)
              .reduce((a, b) => a < b ? a : b);

      for (final turno in turnos) {
        final int turnStart = turno['start'] ?? 0;
        final int turnEnd = turno['end'] ?? 0;
        final List<IntMap> blocks = [];

        for (final bk in dayBookings) {
          final int bs = bk['startMin'] as int;
          final int be = bk['endMin'] as int;
          if (be > turnStart && bs < turnEnd) {
            blocks.add({
              'start': bs < turnStart ? turnStart : bs,
              'end': be > turnEnd ? turnEnd : be,
            });
          }
        }
        for (final pz in dayPauses) {
          final int ps = pz['startMin'] as int;
          final int pe = pz['endMin'] as int;
          if (pe > turnStart && ps < turnEnd) {
            blocks.add({
              'start': ps < turnStart ? turnStart : ps,
              'end': pe > turnEnd ? turnEnd : pe,
            });
          }
        }

        blocks.sort((a, b) => (a['start'] ?? 0).compareTo(b['start'] ?? 0));

        final List<IntMap> freeGaps = [];
        int cursor = turnStart;
        for (final blk in blocks) {
          final int bs = blk['start'] ?? 0;
          final int be = blk['end'] ?? 0;
          if (bs > cursor) freeGaps.add({'start': cursor, 'end': bs});
          if (be > cursor) cursor = be;
        }
        if (cursor < turnEnd) freeGaps.add({'start': cursor, 'end': turnEnd});

        for (final gap in freeGaps) {
          final int gStart = gap['start'] ?? 0;
          final int gEnd = gap['end'] ?? 0;
          final int gapDuration = gEnd - gStart;
          if (gapDuration < minServiceDuration) continue;

          if (serviceDurationMin == 0 || gapDuration >= serviceDurationMin) {
            final fitting = activeServices.where((s) {
              final d = int.tryParse('${s['duration'] ?? 40}') ?? 40;
              return d <= gapDuration;
            }).toList();

            if (fitting.isNotEmpty) {
              timeline.add({
                'type': 'free',
                'startMin': gStart,
                'endMin': gEnd,
                'duration': gapDuration,
                'fittingServices': fitting,
              });
            }
          }
        }
      }
    }

    timeline.sort((a, b) => (a['startMin'] as int).compareTo(b['startMin'] as int));
    return timeline;
  }
  List<Widget> _buildGridRowsForSingleBarber(
    DateTime day,
    String barberName,
    bool isOpen,
  ) {
    final String dateBR = _formatDateBR(day);
    final List<JsonMap> timeline = _buildServiceBasedTimelineItems(
      day: day,
      barberFilter: barberName,
      serviceDurationMin: _gridServiceDurationMinutes,
    );

    if (timeline.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            isOpen
                ? 'Nenhum horário livre disponível neste dia.'
                : 'Expediente fechado neste dia.',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ),
      ];
    }

    final List<Widget> rows = [];
    for (final item in timeline) {
      final String type = (item['type'] ?? '').toString();
      final int startM = item['startMin'] as int;
      final int endM = item['endMin'] as int;
      final String slotStartStr = _minutesToTime(startM);
      final String slotEndStr = _minutesToTime(endM);

      if (type == 'booking') {
        rows.add(_buildBookedClientCard(item['booking'] as JsonMap, barberName));
        continue;
      }

      if (type == 'pause') {
        rows.add(
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF221517),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$slotStartStr até $slotEndStr • PAUSA (${item['reason']})',
              style: const TextStyle(fontSize: 12, color: Colors.redAccent),
            ),
          ),
        );
        continue;
      }

      final int slotDur = endM - startM;
      final List<JsonMap> fittingServices =
          (item['fittingServices'] as List?)
                  ?.whereType()
                  .map((e) => JsonMap.from(e))
                  .toList() ??
              [];

      rows.add(
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF19191E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('$slotStartStr até $slotEndStr',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('LIVRE (${slotDur} min)',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.greenAccent)),
                  ),
                  TextButton.icon(
                    onPressed: () => _openManualEntryDialog(
                      presetDateStr: dateBR,
                      presetTimeStr: slotStartStr,
                      presetBarberName: barberName,
                      presetServiceId: fittingServices.isNotEmpty
                          ? (fittingServices.first['id'] ?? '').toString()
                          : null,
                    ),
                    icon: const Icon(Icons.add,
                        size: 15, color: Color(0xFFD4AF37)),
                    label: const Text('Agendar',
                        style:
                            TextStyle(fontSize: 11, color: Color(0xFFF3D97E))),
                  ),
                ],
              ),
              if (fittingServices.isNotEmpty)
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: fittingServices.map((srv) {
                    return InkWell(
                      onTap: () => _openManualEntryDialog(
                        presetDateStr: dateBR,
                        presetTimeStr: slotStartStr,
                        presetBarberName: barberName,
                        presetServiceId: (srv['id'] ?? '').toString(),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF25231B),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0x55D4AF37)),
                        ),
                        child: Text(
                          '${srv['name']} (${srv['duration']}m)',
                          style: const TextStyle(
                              fontSize: 10, color: Color(0xFFF3D97E)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  Widget _buildScheduleGridSection() {
    final String expKey = _expedienteKeyForDate(_gridSelectedDate);
    final JsonMap dayExp = _expediente[expKey] ?? {};
    final bool isOpen = dayExp['ativo'] == true;
    final String dateBR = _formatDateBR(_gridSelectedDate);
    final String weekdayName = _weekdayFullName(_gridSelectedDate);

    final List<String> barberNames = _barbers
        .map((br) => (br['name'] ?? '').toString().trim())
        .where((n) => n.isNotEmpty)
        .toList();
    if (barberNames.isEmpty) barberNames.add('Jhonny');

    final int safeBarberIdx =
        _selectedBarberTabIdx.clamp(0, barberNames.length - 1);
    final String activeBarberName = barberNames[safeBarberIdx];

    return Card(
      color: const Color(0xFF141417),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0x44D4AF37)),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...List<Widget>.generate(7, (int idx) {
                    final DateTime d = DateTime.now().add(Duration(days: idx));
                    final bool selected = _isSameDay(d, _gridSelectedDate);
                    final String lbl =
                        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} • ${_weekdayFullName(d).substring(0, 3)}';
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(lbl, style: const TextStyle(fontSize: 11)),
                        selected: selected,
                        selectedColor: const Color(0xFFD4AF37),
                        labelStyle: TextStyle(
                            color: selected ? Colors.black : Colors.white,
                            fontWeight: FontWeight.bold),
                        onSelected: (_) =>
                            setState(() => _gridSelectedDate = d),
                      ),
                    );
                  }),
                  IconButton(
                    icon: const Icon(Icons.calendar_month,
                        color: Color(0xFFD4AF37)),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _gridSelectedDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null && mounted) {
                        setState(() => _gridSelectedDate = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(barberNames.length, (idx) {
                  final bName = barberNames[idx];
                  final isTabActive = idx == safeBarberIdx;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () =>
                          setState(() => _selectedBarberTabIdx = idx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isTabActive
                              ? const Color(0xFFD4AF37)
                              : const Color(0xFF1A1A20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          bName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isTabActive ? Colors.black : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const Divider(color: Colors.white12, height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'AGENDA DE $activeBarberName • $weekdayName ($dateBR)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF3D97E),
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openManualEntryDialog(
                    presetDateStr: dateBR,
                    presetBarberName: activeBarberName,
                  ),
                  icon: const Icon(Icons.add_circle_outline,
                      size: 16, color: Color(0xFFD4AF37)),
                  label: const Text('+ Encaixe',
                      style:
                          TextStyle(fontSize: 11, color: Color(0xFFF3D97E))),
                ),
              ],
            ),
            ..._buildGridRowsForSingleBarber(
                _gridSelectedDate, activeBarberName, isOpen),
          ],
        ),
      ),
    );
  }

  Widget _miniActionBtn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditBookingDialog(JsonMap b) async {
    final nameCtrl =
        TextEditingController(text: _extractBookingClientName(b));
    final phoneCtrl =
        TextEditingController(text: _extractBookingClientPhone(b));
    final dateCtrl = TextEditingController(
        text: _extractBookingDateRaw(b).isNotEmpty
            ? _extractBookingDateRaw(b)
            : _formatDateBR(DateTime.now()));
    final timeCtrl = TextEditingController(
        text: _extractBookingTimeRaw(b).isNotEmpty
            ? _extractBookingTimeRaw(b)
            : '09:00');
    String selectedBarber = _extractBookingBarberRaw(b);
    final options = _allowedCatalogOptions(
        clientName: nameCtrl.text, clientPhone: phoneCtrl.text);
    if (options.isEmpty) {
      nameCtrl.dispose();
      phoneCtrl.dispose();
      dateCtrl.dispose();
      timeCtrl.dispose();
      return;
    }
    JsonMap selectedService = options.first;
    final barberItems = _barbers.isEmpty
        ? [
            {'name': selectedBarber.isEmpty ? 'Jhonny' : selectedBarber}
          ]
        : _barbers;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: const Color(0xFF141417),
          title: const Text('Editar Horário / Serviço',
              style: TextStyle(color: Color(0xFFF3D97E), fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Cliente')),
                TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(labelText: 'WhatsApp')),
                TextField(
                    controller: dateCtrl,
                    decoration: const InputDecoration(labelText: 'Data')),
                TextField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(labelText: 'Hora')),
                DropdownButtonFormField<String>(
                  value: selectedService['name'].toString(),
                  isExpanded: true,
                  items: options
                      .map((opt) => DropdownMenuItem(
                            value: opt['name'].toString(),
                            child: Text(
                                '${opt['name']} • R\$ ${(opt['price'] as double).toStringAsFixed(2)}'),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() => selectedService = options
                          .firstWhere((o) => o['name'].toString() == val));
                    }
                  },
                ),
                DropdownButtonFormField<String>(
                  value: barberItems.any((br) =>
                          _sameBarberName(br['name']?.toString(), selectedBarber))
                      ? barberItems
                          .firstWhere((br) => _sameBarberName(
                              br['name']?.toString(), selectedBarber))['name']
                          .toString()
                      : barberItems.first['name'].toString(),
                  items: barberItems
                      .map((br) => DropdownMenuItem(
                            value: br['name'].toString(),
                            child: Text(br['name'].toString()),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setModalState(() => selectedBarber = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final normDate = _normalizeDateShared(dateCtrl.text);
                final normTime = _normalizeTimeShared(timeCtrl.text);
                final startM = _timeToMinutes(normTime) ?? 0;
                final durM =
                    int.tryParse('${selectedService['duration'] ?? 40}') ?? 40;
                final parsedDt = _parseDateString(normDate);
                if (parsedDt != null &&
                    _hasBookingConflict(
                      day: parsedDt,
                      startMin: startM,
                      durationMin: durM,
                      barberName: selectedBarber,
                      ignoreBookingKey: (b['firebaseKey'] ?? '').toString(),
                    )) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        backgroundColor: Colors.redAccent,
                        content: Text('Horário ocupado para este barbeiro!')),
                  );
                  return;
                }
                try {
                  await _patchBookingKeys(_allKeysForBooking(b), {
                    'clientName': nameCtrl.text.trim(),
                    'clientPhone': _normalizePhone(phoneCtrl.text),
                    'dateLabel': normDate,
                    'date': normDate,
                    'time': normTime,
                    'barberName': selectedBarber,
                    'serviceName': selectedService['name'],
                    'price': selectedService['price'],
                    'total': selectedService['price'],
                    'duration': durM,
                    'items': [selectedService],
                  });
                  await _fetchBookings(silent: true);
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (_) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        backgroundColor: Colors.redAccent,
                        content: Text('Falha ao salvar alterações!')),
                  );
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
    dateCtrl.dispose();
    timeCtrl.dispose();
  }

  Future<void> _openManualEntryDialog({
    String? presetDateStr,
    String? presetTimeStr,
    String? presetBarberName,
    String? presetServiceId,
  }) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
        text: presetDateStr ?? _formatDateBR(_gridSelectedDate));
    final timeCtrl = TextEditingController(text: presetTimeStr ?? '09:00');
    String selectedBarber = presetBarberName ??
        (_barbers.isNotEmpty ? _barbers.first['name'].toString() : 'Jhonny');
    bool markDone = false;
    final options = _allowedCatalogOptions();
    if (options.isEmpty) {
      nameCtrl.dispose();
      phoneCtrl.dispose();
      dateCtrl.dispose();
      timeCtrl.dispose();
      return;
    }
    JsonMap selectedService = options.firstWhere(
      (o) => (o['id'] ?? '').toString() == (presetServiceId ?? ''),
      orElse: () => options.first,
    );

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: const Color(0xFF141417),
          title: const Text('Novo Agendamento',
              style: TextStyle(color: Color(0xFFF3D97E), fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Cliente')),
                TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(labelText: 'WhatsApp')),
                TextField(
                    controller: dateCtrl,
                    decoration: const InputDecoration(labelText: 'Data')),
                TextField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(labelText: 'Hora')),
                DropdownButtonFormField<String>(
                  value: selectedService['name'].toString(),
                  isExpanded: true,
                  items: options
                      .map((opt) => DropdownMenuItem(
                            value: opt['name'].toString(),
                            child: Text(
                                '${opt['name']} • R\$ ${(opt['price'] as double).toStringAsFixed(2)}'),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() => selectedService = options
                          .firstWhere((o) => o['name'].toString() == val));
                    }
                  },
                ),
                DropdownButtonFormField<String>(
                  value: _barbers.isEmpty
                      ? selectedBarber
                      : (_barbers.any((br) => _sameBarberName(
                              br['name']?.toString(), selectedBarber))
                          ? _barbers
                              .firstWhere((br) => _sameBarberName(
                                  br['name']?.toString(), selectedBarber))['name']
                              .toString()
                          : _barbers.first['name'].toString()),
                  items: (_barbers.isEmpty
                          ? [
                              {'name': selectedBarber}
                            ]
                          : _barbers)
                      .map((br) => DropdownMenuItem(
                            value: br['name'].toString(),
                            child: Text(br['name'].toString()),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setModalState(() => selectedBarber = val);
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Concluído agora',
                      style: TextStyle(fontSize: 12)),
                  value: markDone,
                  onChanged: (v) => setModalState(() => markDone = v ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final clientName = nameCtrl.text.trim().isEmpty
                    ? 'Cliente Avulso'
                    : nameCtrl.text.trim();
                final normPhone = _normalizePhone(phoneCtrl.text);
                final normDate = _normalizeDateShared(dateCtrl.text);
                final normTime = _normalizeTimeShared(timeCtrl.text);
                final startM = _timeToMinutes(normTime) ?? 0;
                final durM =
                    int.tryParse('${selectedService['duration'] ?? 40}') ?? 40;
                final parsedDt = _parseDateString(normDate);

                if (parsedDt != null &&
                    _hasBookingConflict(
                      day: parsedDt,
                      startMin: startM,
                      durationMin: durM,
                      barberName: selectedBarber,
                    )) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        backgroundColor: Colors.redAccent,
                        content: Text('Horário ocupado para este barbeiro!')),
                  );
                  return;
                }

                final suffix = DateTime.now().millisecondsSinceEpoch % 10000;
                final id =
                    'bk_${normDate.replaceAll('/', '')}_${normTime.replaceAll(':', '')}_${_canonicalBarberKeyShared(selectedBarber)}_$suffix';
                final payload = {
                  'firebaseKey': id,
                  'bookingId': id,
                  'clientName': clientName,
                  'clientPhone': normPhone,
                  'phone': normPhone,
                  'dateLabel': normDate,
                  'date': normDate,
                  'time': normTime,
                  'endTime': _minutesToTime(startM + durM),
                  'barberName': selectedBarber,
                  'serviceName': selectedService['name'],
                  'price': selectedService['price'],
                  'total': selectedService['price'],
                  'duration': durM,
                  'status': markDone ? 'concluído' : 'confirmado',
                  'items': [selectedService],
                };
                try {
                  await _rtdbPut('/bookings/$id.json', payload);
                  await _publishAllConfigToSite();
                  await _fetchBookings(silent: true);
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (_) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        backgroundColor: Colors.redAccent,
                        content: Text('Erro ao salvar agendamento!')),
                  );
                }
              },
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
    dateCtrl.dispose();
    timeCtrl.dispose();
  }

  Widget _buildCatalogTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _buildHeaderBanner(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('SERVIÇOS AVULSOS',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF3D97E),
                    fontSize: 12)),
            ElevatedButton(
              onPressed: () => _openCatalogItemDialog(isPlan: false),
              child: const Text('+ Serviço'),
            ),
          ],
        ),
        ..._services.map((s) => _buildCatalogItemCard(s, isPlan: false)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('PLANOS MENSAIS',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF3D97E),
                    fontSize: 12)),
            ElevatedButton(
              onPressed: () => _openCatalogItemDialog(isPlan: true),
              child: const Text('+ Plano'),
            ),
          ],
        ),
        ..._plans.map((p) => _buildCatalogItemCard(p, isPlan: true)),
      ],
    );
  }

  Widget _buildCatalogItemCard(JsonMap item, {required bool isPlan}) {
    final price = _parseMoneyValueShared(item['price']);
    return Card(
      color: const Color(0xFF141417),
      child: ListTile(
        title: Text((item['name'] ?? '').toString(),
            style: const TextStyle(color: Color(0xFFF3D97E), fontSize: 13)),
        subtitle: Text(
            'R\$ ${price.toStringAsFixed(2)} • ${item['duration'] ?? 40} min'),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Color(0xFFD4AF37)),
          onPressed: () =>
              _openCatalogItemDialog(existing: item, isPlan: isPlan),
        ),
      ),
    );
  }

  Future<void> _openCatalogItemDialog({
    JsonMap? existing,
    required bool isPlan,
  }) async {
    final nameCtrl =
        TextEditingController(text: (existing?['name'] ?? '').toString());
    final priceCtrl =
        TextEditingController(text: (existing?['price'] ?? '40').toString());
    final durCtrl =
        TextEditingController(text: (existing?['duration'] ?? '40').toString());

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141417),
        title: Text(existing == null ? 'Novo Item' : 'Editar Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome')),
            TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Preço')),
            TextField(
                controller: durCtrl,
                decoration: const InputDecoration(labelText: 'Duração (min)')),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              final node = isPlan ? 'plans' : 'services';
              final id = (existing?['id'] ??
                      '${isPlan ? 'pln' : 'srv'}_${DateTime.now().millisecondsSinceEpoch}')
                  .toString();
              final payload = {
                'id': id,
                'name': nameCtrl.text.trim(),
                'price': _parseMoneyValueShared(priceCtrl.text),
                'duration': int.tryParse(durCtrl.text.trim()) ?? 40,
                'isPlan': isPlan,
                'sessionsPerMonth': isPlan ? 4 : 1,
                'active': true,
              };
              try {
                await _rtdbPut('/$node/$id.json', payload);
                await _fetchCatalog();
                await _publishAllConfigToSite(showFeedback: true);
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.redAccent,
                    content: Text('Falha ao salvar item do catálogo.'),
                  ),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    priceCtrl.dispose();
    durCtrl.dispose();
  }

  Widget _buildExpedienteTab() {
    const orderedKeys = ['1', '2', '3', '4', '5', '6', '0'];
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _buildHeaderBanner(),
        ...orderedKeys.map((dayKey) {
          final info = _expediente[dayKey] ?? {};
          final bool ativo = info['ativo'] == true;
          final bool t2Ativo = info['t2Ativo'] == true;
          return Card(
            color: const Color(0xFF141417),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: ativo,
                        onChanged: (v) => setState(() {
                          _expediente.putIfAbsent(dayKey, () => {});
                          _expediente[dayKey]!['ativo'] = v ?? false;
                        }),
                      ),
                      Text((info['name'] ?? '').toString(),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF3D97E))),
                    ],
                  ),
                  if (ativo)
                    Row(
                      children: [
                        Expanded(
                            child: TextField(
                                controller:
                                    _expControllers['${dayKey}_t1Ini'])),
                        const SizedBox(width: 6),
                        Expanded(
                            child: TextField(
                                controller:
                                    _expControllers['${dayKey}_t1Fim'])),
                        if (t2Ativo) ...[
                          const SizedBox(width: 6),
                          Expanded(
                              child: TextField(
                                  controller:
                                      _expControllers['${dayKey}_t2Ini'])),
                          const SizedBox(width: 6),
                          Expanded(
                              child: TextField(
                                  controller:
                                      _expControllers['${dayKey}_t2Fim'])),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          );
        }),
        ElevatedButton(
          onPressed: _saveExpedienteAndSync,
          child: const Text('SALVAR EXPEDIENTE'),
        ),
      ],
    );
  }

  Widget _buildClientsAndPlansTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _buildHeaderBanner(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('ASSINANTES DE PLANO',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFFF3D97E))),
            ElevatedButton(
              onPressed: () => _openPlanMemberDialog(),
              child: const Text('+ Assinante'),
            ),
          ],
        ),
        ..._planMembers.map((m) => Card(
              color: const Color(0xFF141417),
              child: ListTile(
                title: Text((m['clientName'] ?? '').toString()),
                subtitle: Text(
                    '${m['planName']} • Vence: ${m['expiresAt'] ?? ''}'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _openPlanMemberDialog(existing: m),
                ),
              ),
            )),
      ],
    );
  }

  Future<void> _openPlanMemberDialog({JsonMap? existing}) async {
    if (_plans.isEmpty) return;
    final nameCtrl = TextEditingController(
        text: (existing?['clientName'] ?? '').toString());
    final phoneCtrl =
        TextEditingController(text: (existing?['phone'] ?? '').toString());
    final expiryCtrl = TextEditingController(
        text: (existing?['expiresAt'] ??
                _formatDateBR(DateTime.now().add(const Duration(days: 30))))
            .toString());
    JsonMap selectedPlan = _plans.firstWhere(
      (p) =>
          _normalizeNameShared((p['name'] ?? '').toString()) ==
          _normalizeNameShared((existing?['planName'] ?? '').toString()),
      orElse: () => _plans.first,
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141417),
        title: const Text('Assinante do Plano'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome')),
            TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'WhatsApp')),
            TextField(
                controller: expiryCtrl,
                decoration: const InputDecoration(labelText: 'Vencimento')),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              final normPhone = _normalizePhone(phoneCtrl.text);
              final id = (existing?['id'] ??
                      'mem_${normPhone.isNotEmpty ? normPhone : DateTime.now().millisecondsSinceEpoch}')
                  .toString();
              try {
                await _rtdbPut('/plan_members/$id.json', {
                  'id': id,
                  'clientName': nameCtrl.text.trim(),
                  'phone': normPhone,
                  'planName': selectedPlan['name'],
                  'planPrice': selectedPlan['price'],
                  'expiresAt': _normalizeDateShared(expiryCtrl.text),
                  'active': true,
                });
                await _fetchClientsAndPlanMembers();
                await _syncPlanRulesToSiteRemote();
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.redAccent,
                    content: Text('Falha ao salvar assinante.'),
                  ),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
    expiryCtrl.dispose();
  }

  Widget _buildBarbersTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _buildHeaderBanner(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('EQUIPE DE BARBEIROS',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFFF3D97E))),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
              ),
              onPressed: () => _openBarberDialog(),
              icon: const Icon(Icons.person_add_alt_1, size: 16),
              label: const Text('Novo Barbeiro'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Diário'),
              selected: _barberReportPeriod == 'diario',
              onSelected: (_) =>
                  setState(() => _barberReportPeriod = 'diario'),
            ),
            const SizedBox(width: 6),
            ChoiceChip(
              label: const Text('Semanal'),
              selected: _barberReportPeriod == 'semanal',
              onSelected: (_) =>
                  setState(() => _barberReportPeriod = 'semanal'),
            ),
            const SizedBox(width: 6),
            ChoiceChip(
              label: const Text('Mensal'),
              selected: _barberReportPeriod == 'mensal',
              onSelected: (_) =>
                  setState(() => _barberReportPeriod = 'mensal'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._barbers.map((br) {
          final bName = (br['name'] ?? '').toString().trim();
          final roleStr = (br['role'] ?? 'Barbeiro').toString();
          final commPct = _getBarberCommissionPct(bName);

          double gerado = 0;
          int atendimentos = 0;
          for (final bk in _bookings) {
            if (!_shouldCountBooking(bk,
                onlyCompleted: _onlyCompletedInAccounting)) {
              continue;
            }
            if (!_matchesPeriod(bk, _barberReportPeriod)) continue;
            if (!_sameBarberName(_extractBookingBarberRaw(bk), bName)) continue;
            gerado += _calcBookingValue(bk);
            atendimentos++;
          }
          final comissao = gerado * (commPct / 100.0);
          final barbearia = (gerado - comissao).clamp(0.0, double.infinity);

          return Card(
            color: const Color(0xFF141417),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                '$bName • Comissão: ${commPct.toStringAsFixed(0)}%',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFFF3D97E)),
              ),
              subtitle: Text(
                '$roleStr ($atendimentos atend.)\n'
                'Bruto: R\$ ${gerado.toStringAsFixed(2)} • '
                'Barbeiro: R\$ ${comissao.toStringAsFixed(2)} • '
                'Barbearia: R\$ ${barbearia.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 12),
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color(0xFFD4AF37)),
                    onPressed: () => _openBarberDialog(existing: br),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () async {
                      try {
                        await _deleteBarber(br);
                      } catch (_) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.redAccent,
                            content: Text('Falha ao remover barbeiro.'),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _openBarberDialog({JsonMap? existing}) async {
    final nameCtrl =
        TextEditingController(text: (existing?['name'] ?? '').toString());
    final roleCtrl = TextEditingController(
        text: (existing?['role'] ?? 'Barbeiro').toString());
    final commCtrl = TextEditingController(
        text: (existing?['commission'] ?? '50').toString());

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141417),
        title: Text(existing == null ? 'Adicionar Barbeiro' : 'Editar Barbeiro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome')),
            TextField(
                controller: roleCtrl,
                decoration: const InputDecoration(labelText: 'Cargo')),
            TextField(
                controller: commCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Comissão (%)')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final cleanName = nameCtrl.text.trim();
              if (cleanName.isEmpty) return;
              try {
                await _saveBarber(
                  existing: existing,
                  name: cleanName,
                  role: roleCtrl.text,
                  commission: _parseMoneyValueShared(commCtrl.text),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.redAccent,
                    content: Text('Falha ao salvar barbeiro.'),
                  ),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    roleCtrl.dispose();
    commCtrl.dispose();
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _buildHeaderBanner(),
        ElevatedButton.icon(
          onPressed: () => _publishAllConfigToSite(showFeedback: true),
          icon: const Icon(Icons.cloud_upload),
          label: const Text('SINCRONIZAR APP E SITE AGORA'),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _newPassController,
          obscureText: true,
          decoration:
              const InputDecoration(labelText: 'Nova palavra-passe admin'),
        ),
        ElevatedButton(
          onPressed: () => _saveNewAdminPass(_newPassController.text),
          child: const Text('GUARDAR NOVA SENHA'),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _logoutAccount,
          child: const Text('SAIR DO PAINEL'),
        ),
      ],
    );
  }
}
