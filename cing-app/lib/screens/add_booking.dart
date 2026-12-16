import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../router.dart';
import '../data/backend.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';

class AddBookingScreen extends ConsumerStatefulWidget {
  const AddBookingScreen({super.key});

  @override
  ConsumerState<AddBookingScreen> createState() => _AddState();
}

class _AddState extends ConsumerState<AddBookingScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _guests = TextEditingController(text: '1 成人');
  final _code = TextEditingController();
  Property? _prop;
  DateTime? _in;
  DateTime? _out;
  String _src = sources.first;
  final Map<String, String?> _err = {};
  final _fmt = DateFormat('yyyy-MM-dd');

  @override
  void dispose() {
    for (final c in [_name, _phone, _guests, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(bool isIn) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: (isIn ? _in : _out) ?? (isIn ? now : (_in ?? now).add(const Duration(days: 1))),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (d == null) return;
    setState(() => isIn ? _in = d : _out = d);
  }

  Future<void> _submit() async {
    setState(() {
      _err['prop'] = _prop == null ? '請選擇房源' : null;
      _err['name'] = _name.text.trim().isEmpty ? '請輸入姓名' : null;
      _err['phone'] = _phone.text.trim().length < 8 ? '請輸入正確電話' : null;
      _err['in'] = _in == null ? '請選擇入住日' : null;
      _err['out'] = _out == null
          ? '請選擇退房日'
          : (_in != null && !_out!.isAfter(_in!) ? '退房日需晚於入住日' : null);
    });
    if (_err.values.any((e) => e != null)) return;
    if (ref.read(backendProvider) != null) {
      final ok = await runBackend(
        ref,
        (be) => be.addBooking(
          propId: _prop!.id,
          guest: _name.text.trim(),
          phone: _phone.text.trim(),
          checkIn: _in!,
          checkOut: _out!,
          guests: _guests.text.trim().isEmpty ? '1 成人' : _guests.text.trim(),
          code: _code.text.trim().isEmpty ? 'MANUAL01' : _code.text.trim(),
          src: _src,
        ),
        (m) => showToast(context, m),
      );
      if (!ok || !mounted) return;
    } else {
      ref.read(bookingsProvider.notifier).add(
          prop: _prop!,
          guest: _name.text.trim(),
          phone: _phone.text.trim(),
          checkIn: _fmt.format(_in!),
          checkOut: _fmt.format(_out!),
          guests: _guests.text.trim().isEmpty ? '1 成人' : _guests.text.trim(),
          code: _code.text.trim().isEmpty ? 'MANUAL01' : _code.text.trim(),
          src: _src,
        );
    }
    ref.read(bookTabProvider.notifier).set(BookTab.upcoming);
    context.go('/bookings');
    showToast(context, '訂房已新增');
  }

  @override
  Widget build(BuildContext context) {
    final props = ref.read(propsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '新增訂房', onBack: () => goBack(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
              children: [
                PickField(
                  label: '房源',
                  value: _prop?.name,
                  placeholder: '選擇房源',
                  error: _err['prop'],
                  onTap: () async {
                    final p = await showPickSheet<Property>(
                      context,
                      title: '選擇房源',
                      selected: _prop,
                      options: [for (final p in props) (p.name, p)],
                    );
                    if (p != null) setState(() => _prop = p);
                  },
                ),
                const SizedBox(height: 16),
                Field(label: '姓名', controller: _name, hint: '房客姓名', error: _err['name']),
                const SizedBox(height: 16),
                Field(label: '電話', controller: _phone, hint: '+886 ...', keyboard: TextInputType.phone, error: _err['phone']),
                const SizedBox(height: 16),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: PickField(
                      label: '入住',
                      value: _in == null ? null : _fmt.format(_in!),
                      placeholder: '選擇日期',
                      icon: Icons.calendar_today_outlined,
                      error: _err['in'],
                      onTap: () => _pickDate(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PickField(
                      label: '退房',
                      value: _out == null ? null : _fmt.format(_out!),
                      placeholder: '選擇日期',
                      icon: Icons.calendar_today_outlined,
                      error: _err['out'],
                      onTap: () => _pickDate(false),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Field(label: '人數', controller: _guests)),
                  const SizedBox(width: 12),
                  Expanded(child: Field(label: '確認碼', controller: _code, hint: '選填')),
                ]),
                const SizedBox(height: 16),
                PickField(
                  label: '來源平台',
                  value: _src,
                  placeholder: '選擇平台',
                  onTap: () async {
                    final s = await showPickSheet<String>(
                      context,
                      title: '來源平台',
                      selected: _src,
                      options: [for (final s in sources) (s, s)],
                    );
                    if (s != null) setState(() => _src = s);
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
            child: BigButton('確定新增', onTap: _submit),
          ),
        ]),
      ),
    );
  }
}
