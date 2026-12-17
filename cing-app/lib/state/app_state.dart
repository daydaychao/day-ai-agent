import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_data.dart';
import '../models/models.dart';

/// 登入身份
class RoleN extends Notifier<Role> {
  @override
  Role build() => Role.host;
  void set(Role r) => state = r;
}

final roleProvider = NotifierProvider<RoleN, Role>(RoleN.new);

/// 審核狀態（假資料模式預設已通過）
class StatusN extends Notifier<AccountStatus> {
  @override
  AccountStatus build() => AccountStatus.approved;
  String? note;
  void set(AccountStatus s, [String? n]) {
    note = n;
    state = s;
  }
}

final statusProvider = NotifierProvider<StatusN, AccountStatus>(StatusN.new);

/// 房源
class PropsN extends Notifier<List<Property>> {
  @override
  List<Property> build() => mockProps;
  void setAll(List<Property> v) => state = v;
}

final propsProvider = NotifierProvider<PropsN, List<Property>>(PropsN.new);

/// 房門進出紀錄
class LogsN extends Notifier<List<LogEntry>> {
  @override
  List<LogEntry> build() => mockLogs;
  void setAll(List<LogEntry> v) => state = v;
}

final logsProvider = NotifierProvider<LogsN, List<LogEntry>>(LogsN.new);

/// 房門密碼
class PasswordN extends Notifier<String> {
  @override
  String build() => '654321';
  void set(String v) => state = v;
}

final passwordProvider = NotifierProvider<PasswordN, String>(PasswordN.new);

/// 訂房
class BookingsN extends Notifier<Map<BookTab, List<Booking>>> {
  int _seq = 100;

  @override
  Map<BookTab, List<Booking>> build() =>
      {for (final e in mockBookings.entries) e.key: List.of(e.value)};

  void setAll(Map<BookTab, List<Booking>> v) => state = v;

  Booking? byId(String id) {
    for (final l in state.values) {
      for (final b in l) {
        if (b.id == id) return b;
      }
    }
    return null;
  }

  void add({
    required Property prop,
    required String guest,
    required String phone,
    required String checkIn,
    required String checkOut,
    required String guests,
    required String code,
    required String src,
  }) {
    final b = Booking(
      id: 'b${_seq++}',
      prop: prop.name,
      addr: prop.addr.replaceAll('東京都', '').split(RegExp(r'\s')).first.replaceAll(RegExp(r'[0-9\-]'), ''),
      src: src,
      guest: guest,
      when: '$checkIn 入住',
      status: '即將開始',
      kind: PillKind.sage,
      phone: phone,
      checkIn: '$checkIn 起',
      checkOut: '$checkOut 止',
      guests: guests,
      code: code,
    );
    state = {
      ...state,
      BookTab.upcoming: [b, ...state[BookTab.upcoming]!],
    };
  }

  /// 驗收通過 → 移出「清潔中」、加入「已完成」
  void closeReview(Review r) {
    final cleaning = state[BookTab.cleaning]!.where((b) => b.reviewId != r.id).toList();
    final done = [
      Booking(
        id: 'done-${r.id}',
        prop: r.prop,
        addr: r.addr.split(RegExp(r'\s')).first.replaceAll(RegExp(r'[0-9\-]'), ''),
        src: '清潔已驗收',
        guest: '已結案',
        when: '今日 · 清潔完畢',
        status: '已完成',
        kind: PillKind.gray,
      ),
      ...state[BookTab.done]!,
    ];
    state = {...state, BookTab.cleaning: cleaning, BookTab.done: done};
  }

  /// 退回重做
  void returnReview(Review r) {
    final cleaning = [
      for (final b in state[BookTab.cleaning]!)
        if (b.reviewId == r.id)
          b.copyWith(status: '退回重做', kind: PillKind.amber, when: '已退回 · 待重新清潔', clearReview: true)
        else
          b
    ];
    state = {...state, BookTab.cleaning: cleaning};
  }
}

final bookingsProvider = NotifierProvider<BookingsN, Map<BookTab, List<Booking>>>(BookingsN.new);

class BookTabN extends Notifier<BookTab> {
  @override
  BookTab build() => BookTab.upcoming;
  void set(BookTab t) => state = t;
}

final bookTabProvider = NotifierProvider<BookTabN, BookTab>(BookTabN.new);

/// 清潔驗收
class ReviewsN extends Notifier<Map<String, Review>> {
  @override
  Map<String, Review> build() => Map.of(mockReviews);
  void setAll(Map<String, Review> v) => state = v;

  void setStatus(String id, ReviewStatus s) {
    final r = state[id];
    if (r == null) return;
    state = {...state, id: r.withStatus(s)};
  }
}

final reviewsProvider = NotifierProvider<ReviewsN, Map<String, Review>>(ReviewsN.new);

/// 訊息
class ThreadsN extends Notifier<List<Thread>> {
  @override
  List<Thread> build() => List.of(mockThreads);
  void setAll(List<Thread> v) => state = v;

  void _update(String id, Thread Function(Thread) f) {
    state = [for (final t in state) t.id == id ? f(t) : t];
  }

  void markRead(String id) => _update(id, (t) => t.copyWith(unread: 0));

  void send(String id, ChatMsg m) =>
      _update(id, (t) => t.copyWith(msgs: [...t.msgs, m], time: '剛剛'));
}

final threadsProvider = NotifierProvider<ThreadsN, List<Thread>>(ThreadsN.new);

class InboxTypeN extends Notifier<ThreadType?> {
  @override
  ThreadType? build() => null; // null = 全部
  void set(ThreadType? t) => state = t;
}

final inboxTypeProvider = NotifierProvider<InboxTypeN, ThreadType?>(InboxTypeN.new);

class InboxArchivedN extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final inboxArchivedProvider = NotifierProvider<InboxArchivedN, bool>(InboxArchivedN.new);

final unreadProvider = Provider<int>(
  (ref) => ref.watch(threadsProvider).where((t) => !t.archived).fold(0, (a, t) => a + t.unread),
);
