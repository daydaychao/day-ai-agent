enum CleanTab { open, booked, active, pending }

class JobRoom {
  final String name;
  final String strong; // 房東交代的加強重點（空字串 = 一般清潔）
  const JobRoom(this.name, [this.strong = '']);
}

class Job {
  final String id;
  final String name;
  final String addr;
  final String dist;
  final String price;
  final String area;
  final String type;
  final String time;
  final List<String> notes;
  final List<JobRoom> rooms;
  final bool returned;
  final List<String> rejectRooms;
  final String rejectReason;
  final String cancelBy;
  final String submitted;
  final String? ltr;
  const Job({
    required this.id,
    required this.name,
    required this.addr,
    required this.dist,
    required this.price,
    required this.area,
    required this.type,
    required this.time,
    this.notes = const [],
    this.rooms = defaultRooms,
    this.returned = false,
    this.rejectRooms = const [],
    this.rejectReason = '',
    this.cancelBy = '',
    this.submitted = '',
    this.ltr,
  });

  String get letter => ltr ?? id.substring(0, 1);

  Job copyWith({String? cancelBy, String? submitted}) => Job(
        id: id,
        name: name,
        addr: addr,
        dist: dist,
        price: price,
        area: area,
        type: type,
        time: time,
        notes: notes,
        rooms: rooms,
        returned: returned,
        rejectRooms: rejectRooms,
        rejectReason: rejectReason,
        cancelBy: cancelBy ?? this.cancelBy,
        submitted: submitted ?? this.submitted,
        ltr: ltr,
      );
}

const defaultRooms = [
  JobRoom('主臥室'),
  JobRoom('客廳'),
  JobRoom('廁所'),
  JobRoom('廚房'),
];
