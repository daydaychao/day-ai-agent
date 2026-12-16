import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_jobs.dart';
import '../models/job.dart';
import '../models/models.dart';

class CleanTabN extends Notifier<CleanTab> {
  @override
  CleanTab build() => CleanTab.open;
  void set(CleanTab t) => state = t;
}

final cleanTabProvider = NotifierProvider<CleanTabN, CleanTab>(CleanTabN.new);

class JobsN extends Notifier<Map<CleanTab, List<Job>>> {
  @override
  Map<CleanTab, List<Job>> build() => {for (final e in mockJobs.entries) e.key: List.of(e.value)};
  void setAll(Map<CleanTab, List<Job>> v) => state = v;

  /// 依 id 找案件，同時回傳它目前在哪個分頁
  (Job, CleanTab)? find(String id, {CleanTab? preferTab}) {
    final order = [if (preferTab != null) preferTab, ...CleanTab.values];
    for (final t in order) {
      for (final j in state[t]!) {
        if (j.id == id) return (j, t);
      }
    }
    return null;
  }

  void accept(Job j) {
    state = {
      ...state,
      CleanTab.open: state[CleanTab.open]!.where((x) => x.id != j.id).toList(),
      CleanTab.booked: [...state[CleanTab.booked]!, j.copyWith(cancelBy: '06-05 前可取消')],
    };
  }

  void cancel(Job j) {
    state = {
      ...state,
      CleanTab.booked: state[CleanTab.booked]!.where((x) => x.id != j.id).toList(),
      CleanTab.open: [...state[CleanTab.open]!, j],
    };
  }

  void submit(Job j) {
    state = {
      ...state,
      CleanTab.active: state[CleanTab.active]!.where((x) => x.id != j.id).toList(),
      CleanTab.pending: [...state[CleanTab.pending]!, j.copyWith(submitted: '剛剛 提交')],
    };
  }
}

final jobsProvider = NotifierProvider<JobsN, Map<CleanTab, List<Job>>>(JobsN.new);

class CleanerThreadN extends Notifier<Thread> {
  @override
  Thread build() => mockCleanerThread;
  void setAll(Thread? t) => state = t ?? state;
  void markRead() => state = state.copyWith(unread: 0);
  void send(ChatMsg m) => state = state.copyWith(msgs: [...state.msgs, m], time: '剛剛');
}

final cleanerThreadProvider = NotifierProvider<CleanerThreadN, Thread>(CleanerThreadN.new);
