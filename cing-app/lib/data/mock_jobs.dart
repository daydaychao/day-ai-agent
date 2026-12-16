import '../models/job.dart';
import '../models/models.dart';

const mockJobs = <CleanTab, List<Job>>{
  CleanTab.open: [
    Job(id: 'AA', name: '東京AA房', addr: '澀谷區神南 1-2-3', dist: '0.8 km', price: '800', area: '12 坪', type: '1LDK', time: '06-10 12:00 起', notes: ['廁所轉角要清乾淨', '陽台落地窗加強擦拭']),
    Job(id: 'BB', name: '東京BB房', addr: '新宿區西新宿 4-5', dist: '1.5 km', price: '1,000', area: '18 坪', type: '2LDK', time: '06-10 15:00 起', notes: ['廚房油污加強清潔']),
    Job(id: 'CC', name: '東京CC房', addr: '港區六本木 7-8', dist: '2.3 km', price: '750', area: '10 坪', type: '1R', time: '06-11 10:00 起'),
    Job(id: 'DD', name: '東京DD房', addr: '目黑區自由之丘 9-1', dist: '3.1 km', price: '900', area: '15 坪', type: '1LDK', time: '06-11 13:00 起', notes: ['寵物毛髮較多，地板加強']),
  ],
  CleanTab.booked: [
    Job(id: 'AA', name: '東京AA房', addr: '澀谷區神南 1-2-3', dist: '0.8 km', price: '800', area: '12 坪', type: '1LDK', time: '06-10 12:00 起', notes: ['廁所轉角要清乾淨', '陽台落地窗加強擦拭'], cancelBy: '06-05 前可取消'),
  ],
  CleanTab.active: [
    Job(
      id: 'EE', name: '東京EE房', addr: '澀谷區道玄坂 3-3', dist: '0.4 km', price: '850', area: '13 坪', type: '1LDK', time: '今天 12:00 起',
      notes: ['玄關地墊更換', '浴室鏡面除水垢'],
      rooms: [
        JobRoom('主臥室', '床頭板縫隙與窗溝加強除塵'),
        JobRoom('客廳'),
        JobRoom('廁所', '轉角與磁磚縫加強刷洗'),
        JobRoom('廚房'),
      ],
    ),
    Job(
      id: 'FF', name: '東京FF房', addr: '澀谷區櫻丘 5-2', dist: '1.1 km', price: '820', area: '14 坪', type: '1LDK', time: '昨日 14:00',
      notes: ['廁所轉角加強', '廚房檯面油漬'],
      returned: true,
      rejectRooms: ['廁所', '廚房'],
      rejectReason: '廁所轉角仍有水垢、廚房檯面油漬未清乾淨，麻煩這 2 區重新處理',
      rooms: [
        JobRoom('主臥室'),
        JobRoom('客廳'),
        JobRoom('廁所', '轉角加強'),
        JobRoom('廚房', '檯面油漬'),
      ],
    ),
  ],
  CleanTab.pending: [
    Job(id: 'GG', name: '東京GG房', addr: '澀谷區宇田川 8-4', dist: '0.6 km', price: '780', area: '11 坪', type: '1R', time: '今日 11:30 提交', submitted: '今日 11:30 提交'),
  ],
};

const mockCleanerThread = Thread(
  id: 'cleaner-host',
  type: ThreadType.guest, // 對方（房東）頭像用房客配色
  name: '房東',
  prop: '東京EE房',
  av: '房',
  archived: false,
  ctx: '清潔中',
  time: '09:50',
  unread: 0,
  meta: '清潔案 · 今日 12:00 起',
  msgs: [
    ChatMsg.text('你好，這次廁所轉角麻煩加強清潔，謝謝！', me: false),
    ChatMsg.text('好的，收到～完成後我會上傳照片給您確認', me: true),
    ChatMsg.text('太感謝了，辛苦了', me: false),
  ],
);
