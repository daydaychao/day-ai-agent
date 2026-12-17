import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/job.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../state/cleaner_state.dart';

/// Supabase 專案（publishable key 可公開放在 client；RLS 負責保護資料）
const kSupabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://iyjoasafkcnmmsfzseuk.supabase.co');
const kSupabaseKey = String.fromEnvironment('SUPABASE_KEY', defaultValue: 'sb_publishable_xoIm46uv7BFnrb_6WI7vjA_vwImvLtk');

/// null = 假資料模式（測試）；main() 會注入 [Backend]
final backendProvider = Provider<Backend?>((ref) => null);

String _t(String? iso, [String f = 'MM-dd HH:mm']) =>
    iso == null ? '' : DateFormat(f).format(DateTime.parse(iso).toLocal());

String _district(String addr) {
  final m = RegExp(r'[^\s市縣]{1,4}[區鄉鎮市]').firstMatch(addr.replaceFirst(RegExp(r'^.{2}[市縣]'), ''));
  return m?.group(0) ?? addr;
}

String _ltr(String name) {
  final m = RegExp(r'[A-Za-z0-9]').firstMatch(name);
  return m?.group(0) ?? (name.isEmpty ? '?' : name.substring(0, 1));
}

/// 後端目前登入身份看到的所有資料
class Snapshot {
  final List<Property> props;
  final Map<BookTab, List<Booking>> bookings;
  final Map<String, Review> reviews;
  final List<Thread> threads;
  final List<LogEntry> logs;
  final String password;
  final Map<CleanTab, List<Job>> jobs;
  final Thread? cleanerThread;
  const Snapshot({
    this.props = const [],
    this.bookings = const {},
    this.reviews = const {},
    this.threads = const [],
    this.logs = const [],
    this.password = '',
    this.jobs = const {},
    this.cleanerThread,
  });
}

class Backend {
  final sb.SupabaseClient c;
  Backend(this.c);

  static Future<Backend> init() async {
    await sb.Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseKey);
    return Backend(sb.Supabase.instance.client);
  }

  String get uid => c.auth.currentUser!.id;

  /// 登入並回傳帳號資訊；失敗丟出 [sb.AuthException]
  Future<Account> signIn(String email, String pw) async {
    await c.auth.signInWithPassword(email: email, password: pw);
    return me();
  }

  /// 目前登入者的身份與審核狀態
  Future<Account> me() async {
    final p = await c.from('profiles').select('role,status,review_note').eq('id', uid).single();
    return Account(
      role: p['role'] == 'cleaner' ? Role.cleaner : Role.host,
      status: AccountStatus.parse(p['status']),
      note: p['review_note'],
    );
  }

  /// 註冊；回傳 true 表示需要先到信箱完成驗證
  Future<bool> signUp({
    required String email,
    required String password,
    required Role role,
    required String name,
    required String phone,
  }) async {
    final res = await c.auth.signUp(email: email, password: password, data: {
      'role': role == Role.cleaner ? 'cleaner' : 'host',
      'name': name,
      'phone': phone,
    });
    return res.session == null;
  }

  Future<void> signOut() => c.auth.signOut();

  // ───────────────── 載入 ─────────────────
  Future<Snapshot> load(Role role) => role == Role.host ? _loadHost() : _loadCleaner();

  Future<Snapshot> _loadHost() async {
    final props = (await c.from('properties').select().eq('host_id', uid).order('created_at')) as List;
    final books = (await c
        .from('bookings')
        .select('*, properties(name,address)')
        .order('check_in', ascending: false)) as List;
    final jobs = (await c
        .from('cleaning_jobs')
        .select('*, properties(name,address), cleaner:profiles!cleaning_jobs_cleaner_id_fkey(name), cleaning_areas(room,photo_urls), cleaning_briefs(room,need_strong,note)')
        .inFilter('status', ['pending_review', 'booked', 'cleaning', 'returned'])
        .not('booking_id', 'is', null)) as List;
    final logs = (await c.from('device_logs').select().order('occurred_at', ascending: false).limit(30)) as List;

    final reviews = <String, Review>{};
    final reviewByBooking = <String, String>{};
    final jobByBooking = <String, Map>{};
    for (final j in jobs) {
      jobByBooking[j['booking_id']] = j;
      if (j['status'] != 'pending_review') continue;
      final briefs = {for (final b in (j['cleaning_briefs'] as List)) b['room']: b};
      final areas = [
        for (final a in (j['cleaning_areas'] as List))
          ReviewArea(
            a['room'],
            (a['photo_urls'] as List?)?.length ?? 0,
            (briefs[a['room']]?['need_strong'] == true) ? (briefs[a['room']]['note'] ?? '加強清潔') : '',
          )
      ];
      final prop = j['properties'];
      reviews[j['id']] = Review(
        id: j['id'],
        prop: prop['name'],
        addr: prop['address'],
        cleaner: j['cleaner']?['name'] ?? '清潔員',
        submitted: '${_t(j['submitted_at'])} 提交',
        areas: areas,
      );
      reviewByBooking[j['booking_id']] = j['id'];
    }

    final tabs = {for (final t in BookTab.values) t: <Booking>[]};
    for (final b in books) {
      final prop = b['properties'];
      final job = jobByBooking[b['id']];
      final base = Booking(
        id: b['id'],
        propId: b['property_id'],
        prop: prop['name'],
        addr: _district(prop['address']),
        ltr: _ltr(prop['name']),
        src: b['source'] ?? '',
        guest: b['guest_name'],
        when: '',
        status: '',
        kind: PillKind.sage,
        phone: b['guest_phone'] ?? '',
        guests: b['guest_count'] ?? '',
        code: b['confirm_code'] ?? '',
        checkIn: '${_t(b['check_in'], 'yyyy-MM-dd HH:mm')} 起',
        checkOut: '${_t(b['check_out'], 'yyyy-MM-dd HH:mm')} 止',
      );
      Booking mk(String when, String status, PillKind kind, {String? review, String? src, String? guest}) => Booking(
            id: base.id, propId: base.propId, prop: base.prop, addr: base.addr, ltr: base.ltr,
            src: src ?? base.src, guest: guest ?? base.guest, when: when, status: status, kind: kind,
            reviewId: review, phone: base.phone, guests: base.guests, code: base.code,
            checkIn: base.checkIn, checkOut: base.checkOut,
          );
      switch (b['status']) {
        case 'confirmed':
          tabs[BookTab.upcoming]!.add(mk('${_t(b['check_in'])} 入住', '即將開始', PillKind.sage));
        case 'checked_in':
          tabs[BookTab.staying]!.add(mk('${_t(b['check_out'])} 退房', '入住中', PillKind.amber));
        case 'cleaning':
          final rid = reviewByBooking[b['id']];
          final cleaner = job?['cleaner']?['name'];
          if (rid != null) {
            tabs[BookTab.cleaning]!.add(mk('${_t(job!['submitted_at'])} 提交', '待驗收', PillKind.amber,
                review: rid, src: '清潔員 $cleaner', guest: '退房後清潔'));
          } else if (job?['status'] == 'returned') {
            tabs[BookTab.cleaning]!.add(mk('已退回 · 待重新清潔', '退回重做', PillKind.amber, guest: '退房後清潔'));
          } else {
            tabs[BookTab.cleaning]!.add(mk('清潔中', '清潔中', PillKind.sage,
                src: cleaner != null ? '清潔員 $cleaner' : '尚未有人接案', guest: '退房後清潔'));
          }
        case 'checked_out':
          tabs[BookTab.done]!.add(mk('${_t(b['check_out'])} 已退房', '已完成', PillKind.gray));
      }
    }

    return Snapshot(
      props: [
        for (final p in props)
          Property(p['id'], p['name'], p['address'],
              live: books.any((b) => b['property_id'] == p['id'] && b['status'] == 'checked_in'),
              ltr: _ltr(p['name']))
      ],
      bookings: tabs,
      reviews: reviews,
      threads: await _threads(host: true),
      logs: [
        for (final l in logs)
          LogEntry(
            (l['action'] as String).contains('關') || (l['action'] as String).contains('上鎖') ? '出門' : '進門',
            _t(l['occurred_at'], 'yyyy-MM-dd'),
            _t(l['occurred_at'], 'HH:mm'),
            !((l['action'] as String).contains('關') || (l['action'] as String).contains('上鎖')),
          )
      ],
      password: props.isNotEmpty ? (props.first['door_password'] ?? '') : '',
    );
  }

  Future<Snapshot> _loadCleaner() async {
    final rows = (await c
        .from('cleaning_jobs')
        .select('*, properties(name,address,area,room_type), cleaning_briefs(room,need_strong,note)')
        .neq('status', 'done')
        .order('scheduled_at')) as List;
    final tabs = {for (final t in CleanTab.values) t: <Job>[]};
    for (final j in rows) {
      final p = j['properties'];
      final briefs = (j['cleaning_briefs'] as List);
      final strong = {for (final b in briefs.where((b) => b['need_strong'] == true)) b['room']: (b['note'] ?? '加強') as String};
      final status = j['status'] as String;
      final areas = (await _areaRows(j['id'], status));
      final rejected = [for (final a in areas) if (a['review_state'] == 'reject') a['room'] as String];
      final rooms = areas.isEmpty
          ? defaultRooms
          : [for (final a in areas) JobRoom(a['room'], strong[a['room']] ?? '')];
      final job = Job(
        id: j['id'],
        ltr: _ltr(p['name']),
        name: p['name'],
        addr: p['address'],
        dist: '${j['distance_km']} km',
        price: NumberFormat('#,###').format(j['price']),
        area: p['area'] ?? '',
        type: p['room_type'] ?? '',
        time: '${_t(j['scheduled_at'])} 起',
        notes: [for (final b in briefs) if ((b['note'] ?? '') != '') '${b['room']}：${b['note']}'],
        rooms: rooms,
        returned: status == 'returned',
        rejectRooms: rejected,
        rejectReason: j['reject_reason'] ?? '',
        submitted: status == 'pending_review' ? '${_t(j['submitted_at'])} 提交' : '',
      );
      switch (status) {
        case 'open':
          tabs[CleanTab.open]!.add(job);
        case 'booked':
          tabs[CleanTab.booked]!.add(job);
        case 'cleaning' || 'returned':
          tabs[CleanTab.active]!.add(job);
        case 'pending_review':
          tabs[CleanTab.pending]!.add(job);
      }
    }
    final threads = await _threads(host: false);
    return Snapshot(jobs: tabs, cleanerThread: threads.isEmpty ? null : threads.first);
  }

  Future<List> _areaRows(String jobId, String status) async {
    if (status == 'open') return const [];
    return (await c.from('cleaning_areas').select('room,review_state').eq('job_id', jobId).order('created_at')) as List;
  }

  Future<List<Thread>> _threads({required bool host}) async {
    final convs = (await c
        .from('conversations')
        .select('*, host:profiles!conversations_host_id_fkey(name), other:profiles!conversations_counterpart_id_fkey(name), messages(sender_id,body,photo_url,created_at,read_at)')
        .order('last_message_at', ascending: false)) as List;
    final out = <Thread>[];
    for (final cv in convs) {
      final msgs = ((cv['messages'] as List)..sort((a, b) => a['created_at'].compareTo(b['created_at'])));
      final Map? who = (host ? cv['other'] : cv['host']) as Map?;
      final name = (who?['name'] ?? '對方').toString();
      out.add(Thread(
        id: cv['id'],
        type: cv['counterpart_type'] == 'cleaner' ? ThreadType.cleaner : ThreadType.guest,
        name: name,
        prop: '',
        av: name.toString().substring(0, 1),
        archived: false,
        ctx: cv['context_type'] == 'cleaning_job' ? '清潔' : '訂房',
        time: _t(cv['last_message_at'], 'HH:mm'),
        unread: msgs.where((m) => m['sender_id'] != uid && m['read_at'] == null).length,
        meta: cv['context_type'] == 'cleaning_job' ? '清潔案' : '訂房',
        msgs: [
          for (final m in msgs)
            m['photo_url'] != null
                ? ChatMsg.photo(me: m['sender_id'] == uid)
                : ChatMsg.text(m['body'] ?? '', me: m['sender_id'] == uid)
        ],
      ));
    }
    return out;
  }

  // ───────────────── 寫入 ─────────────────
  Future<void> addBooking({
    required String propId,
    required String guest,
    required String phone,
    required DateTime checkIn,
    required DateTime checkOut,
    required String guests,
    required String code,
    required String src,
  }) =>
      c.from('bookings').insert({
        'property_id': propId,
        'guest_name': guest,
        'guest_phone': phone,
        'check_in': DateTime(checkIn.year, checkIn.month, checkIn.day, 15).toUtc().toIso8601String(),
        'check_out': DateTime(checkOut.year, checkOut.month, checkOut.day, 11).toUtc().toIso8601String(),
        'guest_count': guests,
        'confirm_code': code,
        'source': src,
        'status': 'confirmed',
      });

  Future<void> reviewJob(String jobId, Map<String, bool> passByRoom, {String? reason}) => c.rpc('review_job', params: {
        'p_job': jobId,
        'p_results': [for (final e in passByRoom.entries) {'room': e.key, 'state': e.value ? 'pass' : 'reject'}],
        'p_reason': reason,
      });

  Future<void> submitBrief(String bookingId, Map<String, ({bool strong, String note})> items) =>
      c.rpc('submit_brief', params: {
        'p_booking': bookingId,
        'p_items': [for (final e in items.entries) {'room': e.key, 'need_strong': e.value.strong, 'note': e.value.note}],
      });

  Future<void> setPassword(String pw) => c.from('properties').update({'door_password': pw}).eq('host_id', uid);
  Future<void> acceptJob(String id) => c.rpc('accept_job', params: {'p_job': id});
  Future<void> cancelJob(String id) => c.rpc('cancel_job', params: {'p_job': id});
  Future<void> submitCleaning(String id) => c.rpc('submit_cleaning', params: {'p_job': id, 'p_rooms': []});

  Future<void> sendMessage(String convId, String text) async {
    await c.from('messages').insert({'conversation_id': convId, 'sender_id': uid, 'body': text});
    await c.from('conversations').update({'last_message_at': DateTime.now().toUtc().toIso8601String()}).eq('id', convId);
  }

  Future<void> markRead(String convId) =>
      c.from('messages').update({'read_at': DateTime.now().toUtc().toIso8601String()})
          .eq('conversation_id', convId).neq('sender_id', uid).isFilter('read_at', null);
}

/// 把後端資料灌進各 provider，並回傳是否成功
Future<bool> refreshAll(WidgetRef ref, {Role? role}) async {
  final be = ref.read(backendProvider);
  if (be == null) return true;
  final Role r = role ?? ref.read(roleProvider);
  final s = await be.load(r);
  if (r == Role.host) {
    ref.read(propsProvider.notifier).setAll(s.props);
    ref.read(bookingsProvider.notifier).setAll(s.bookings);
    ref.read(reviewsProvider.notifier).setAll(s.reviews);
    ref.read(threadsProvider.notifier).setAll(s.threads);
    ref.read(logsProvider.notifier).setAll(s.logs);
    ref.read(passwordProvider.notifier).set(s.password);
  } else {
    ref.read(jobsProvider.notifier).setAll(s.jobs);
    ref.read(cleanerThreadProvider.notifier).setAll(s.cleanerThread);
  }
  return true;
}

/// 有後端時執行寫入並重新載入；沒有後端（假資料）時直接視為成功。失敗回傳 false 並提示。
Future<bool> runBackend(WidgetRef ref, Future<void> Function(Backend be) f, void Function(String msg) onError) async {
  final be = ref.read(backendProvider);
  if (be == null) return true;
  try {
    await f(be);
    await refreshAll(ref);
    return true;
  } catch (e) {
    onError(e is sb.PostgrestException ? e.message : '操作失敗，請稍後再試');
    return false;
  }
}
