enum Role { host, cleaner }

/// 平台審核狀態
enum AccountStatus {
  pending,
  approved,
  rejected,
  suspended;

  static AccountStatus parse(String? s) =>
      AccountStatus.values.firstWhere((e) => e.name == s, orElse: () => AccountStatus.pending);
}

class Account {
  final Role role;
  final AccountStatus status;
  final String? note;
  const Account({required this.role, required this.status, this.note});
}

enum PillKind { sage, amber, gray, danger, info, live }

enum BookTab { upcoming, staying, cleaning, done }

class Property {
  final String id;
  final String name;
  final String addr;
  final bool live;
  final String? ltr;
  const Property(this.id, this.name, this.addr, {this.live = false, this.ltr});
  String get letter => ltr ?? id;
}

class Booking {
  final String id;
  final String prop;
  final String addr;
  final String src;
  final String guest;
  final String when;
  final String status;
  final PillKind kind;
  final String? reviewId;
  final String checkIn;
  final String checkOut;
  final String phone;
  final String guests;
  final String code;
  final String propId;
  final String? ltr;
  const Booking({
    required this.id,
    required this.prop,
    required this.addr,
    required this.src,
    required this.guest,
    required this.when,
    required this.status,
    required this.kind,
    this.reviewId,
    this.checkIn = '2026-06-04 13:00 起',
    this.checkOut = '2026-06-06 12:00 止',
    this.phone = '+886 955 375 731',
    this.guests = '1 成人 · 1 兒童',
    this.code = 'HMM9384F',
    this.propId = '',
    this.ltr,
  });

  String get letter => ltr ?? prop.replaceAll('東京', '').substring(0, 1);

  Booking copyWith({String? when, String? status, PillKind? kind, bool clearReview = false}) =>
      Booking(
        id: id,
        prop: prop,
        addr: addr,
        src: src,
        guest: guest,
        when: when ?? this.when,
        status: status ?? this.status,
        kind: kind ?? this.kind,
        reviewId: clearReview ? null : reviewId,
        checkIn: checkIn,
        checkOut: checkOut,
        phone: phone,
        guests: guests,
        code: code,
        propId: propId,
        ltr: ltr,
      );
}

enum ThreadType { guest, cleaner }

class ChatMsg {
  final bool me;
  final String? text;
  final bool photo;
  final String? caption;
  const ChatMsg.text(this.text, {required this.me})
      : photo = false,
        caption = null;
  const ChatMsg.photo({required this.me, this.caption})
      : text = null,
        photo = true;
}

class Thread {
  final String id;
  final ThreadType type;
  final String name;
  final String prop;
  final String av;
  final bool archived;
  final String ctx;
  final String time;
  final int unread;
  final String meta;
  final List<ChatMsg> msgs;
  const Thread({
    required this.id,
    required this.type,
    required this.name,
    required this.prop,
    required this.av,
    required this.archived,
    required this.ctx,
    required this.time,
    required this.unread,
    required this.meta,
    required this.msgs,
  });

  String get last {
    final m = msgs.last;
    return m.photo ? '[照片]' : m.text!;
  }

  Thread copyWith({int? unread, List<ChatMsg>? msgs, String? time}) => Thread(
        id: id,
        type: type,
        name: name,
        prop: prop,
        av: av,
        archived: archived,
        ctx: ctx,
        time: time ?? this.time,
        unread: unread ?? this.unread,
        meta: meta,
        msgs: msgs ?? this.msgs,
      );
}

class LogEntry {
  final String act;
  final String date;
  final String time;
  final bool inDir;
  const LogEntry(this.act, this.date, this.time, this.inDir);
}

class ReviewArea {
  final String name;
  final int photos;
  final String strong;
  const ReviewArea(this.name, this.photos, this.strong);
}

enum ReviewStatus { pending, closed, returned }

class Review {
  final String id;
  final String prop;
  final String addr;
  final String cleaner;
  final String submitted;
  final List<ReviewArea> areas;
  final ReviewStatus status;
  const Review({
    required this.id,
    required this.prop,
    required this.addr,
    required this.cleaner,
    required this.submitted,
    required this.areas,
    this.status = ReviewStatus.pending,
  });

  Review withStatus(ReviewStatus s) => Review(
        id: id,
        prop: prop,
        addr: addr,
        cleaner: cleaner,
        submitted: submitted,
        areas: areas,
        status: s,
      );
}
