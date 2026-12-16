import '../models/models.dart';

/// 假資料（無後端）。之後換成 Supabase 時，只需替換 state/ 內的資料來源。
const mockProps = [
  Property('A', '東京A房', '東京都澀谷區神南 1-2-3', live: true),
  Property('B', '東京B房', '東京都新宿區西新宿 4-5'),
  Property('C', '東京C房', '東京都港區六本木 7-8'),
];

const mockBookings = <BookTab, List<Booking>>{
  BookTab.upcoming: [
    Booking(id: 'b1', prop: '東京A房', addr: '澀谷區', src: 'Airbnb', guest: 'Leonardo D.', when: '今天 13:00 入住', status: '即將開始', kind: PillKind.sage),
    Booking(id: 'b2', prop: '東京C房', addr: '港區', src: 'Agoda', guest: '陳先生', when: '今天 15:00 入住', status: '即將開始', kind: PillKind.sage, checkIn: '2026-06-08 15:00 起', checkOut: '2026-06-10 11:00 止', phone: '+886 912 000 111', guests: '2 成人', code: 'AGD7721K'),
    Booking(id: 'b3', prop: '東京B房', addr: '新宿區', src: '電話預訂', guest: '王小姐', when: '明天 13:00 入住', status: '即將開始', kind: PillKind.sage, checkIn: '2026-06-09 13:00 起', checkOut: '2026-06-11 12:00 止', phone: '+886 922 333 444', guests: '1 成人', code: 'TEL0031A'),
  ],
  BookTab.staying: [
    Booking(id: 'b4', prop: '東京A房', addr: '澀谷區', src: 'Airbnb', guest: 'Sophie M.', when: '06-06 12:00 退房', status: '入住中', kind: PillKind.amber, code: 'HMM1120Q'),
  ],
  BookTab.cleaning: [
    Booking(id: 'b5', prop: '東京A房', addr: '澀谷區', src: '清潔員 陳雅琴', guest: '退房後清潔', when: '今日 12:30 提交', status: '待驗收', kind: PillKind.amber, reviewId: 'r1'),
    Booking(id: 'b6', prop: '東京C房', addr: '港區', src: '清潔員 林志偉', guest: '退房後清潔', when: '清潔中 · 預計 15:00', status: '清潔中', kind: PillKind.sage),
  ],
  BookTab.done: [
    Booking(id: 'b7', prop: '東京A房', addr: '澀谷區', src: 'Booking.com', guest: '張先生', when: '05-30 已退房', status: '已完成', kind: PillKind.gray),
    Booking(id: 'b8', prop: '東京C房', addr: '港區', src: 'Airbnb', guest: 'Kim J.', when: '05-28 已退房', status: '已完成', kind: PillKind.gray),
  ],
};

const mockThreads = <Thread>[
  Thread(id: 'g1', type: ThreadType.guest, name: 'Leonardo D.', prop: '東京A房', av: 'L', archived: false, ctx: '入住中', time: '10:24', unread: 0, meta: '入住 2026-06-04 → 06-06', msgs: [
    ChatMsg.text('你好，請問可以提早入住嗎？大概下午一點到', me: false),
    ChatMsg.text('沒問題，房門密碼是 654321，期待您的入住', me: true),
    ChatMsg.text('太好了，謝謝你！', me: false),
  ]),
  Thread(id: 'c1', type: ThreadType.cleaner, name: '陳雅琴', prop: '東京EE房', av: '雅', archived: false, ctx: '清潔中', time: '09:50', unread: 2, meta: '清潔案 · 今日 12:00 起', msgs: [
    ChatMsg.text('你好，這次廁所轉角麻煩加強清潔，謝謝！', me: true),
    ChatMsg.text('好的，收到～完成後我會上傳照片給您確認', me: false),
    ChatMsg.text('另外玄關地墊有點髒，我幫您換一塊新的', me: false),
  ]),
  Thread(id: 'g2', type: ThreadType.guest, name: '陳先生', prop: '東京C房', av: '陳', archived: false, ctx: '即將入住', time: '昨天', unread: 0, meta: '入住 2026-06-08 → 06-10', msgs: [
    ChatMsg.text('請問有停車位嗎？', me: false),
    ChatMsg.text('有的，地下一樓 B2-14 車位，密碼同房門', me: true),
  ]),
  Thread(id: 'c2', type: ThreadType.cleaner, name: '林志偉', prop: '東京B房', av: '志', archived: false, ctx: '已預約', time: '昨天', unread: 0, meta: '清潔案 · 明日 10:00 起', msgs: [
    ChatMsg.text('你好，B房退房後需要清潔，方便嗎？', me: true),
    ChatMsg.text('明天上午可以過去清潔', me: false),
  ]),
  Thread(id: 'g3', type: ThreadType.guest, name: '張先生', prop: '東京A房', av: '張', archived: true, ctx: '已退房', time: '05-30', unread: 0, meta: '入住 2026-05-28 → 05-30 · 已退房', msgs: [
    ChatMsg.text('請問退房是幾點？', me: false),
    ChatMsg.text('中午 12:00 前即可，鑰匙放桌上就好', me: true),
    ChatMsg.text('已退房，住得很開心，謝謝！', me: false),
  ]),
  Thread(id: 'c3', type: ThreadType.cleaner, name: '陳雅琴', prop: '東京C房', av: '雅', archived: true, ctx: '已完成', time: '05-29', unread: 0, meta: '清潔案 · 05-29 · 已完成', msgs: [
    ChatMsg.text('C房麻煩今日清潔，謝謝', me: true),
    ChatMsg.text('收到', me: false),
    ChatMsg.text('清潔完畢，照片已上傳', me: false),
  ]),
];

const mockLogs = <LogEntry>[
  LogEntry('進門', '2026-05-22', '12:20', true),
  LogEntry('出門', '2026-05-22', '11:05', false),
  LogEntry('進門', '2026-05-21', '18:40', true),
  LogEntry('出門', '2026-05-21', '09:30', false),
  LogEntry('進門', '2026-05-20', '20:15', true),
];

const mockReviews = <String, Review>{
  'r1': Review(
    id: 'r1',
    prop: '東京A房',
    addr: '澀谷區神南 1-2-3',
    cleaner: '陳雅琴',
    submitted: '今日 12:30 提交',
    areas: [
      ReviewArea('主臥室', 2, '床頭板縫隙與窗溝加強除塵'),
      ReviewArea('客廳', 2, ''),
      ReviewArea('廁所', 3, '轉角與磁磚縫加強刷洗'),
      ReviewArea('廚房', 2, ''),
    ],
  ),
};

const briefRooms = ['主臥室', '客廳', '廁所', '廚房'];
const sources = ['Airbnb', 'Agoda', 'Booking.com', '電話預訂'];
