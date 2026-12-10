import 'package:flutter/widgets.dart';

/// Memberi id pada elemen supaya bisa diketuk Maestro (E2E test).
/// Di Android menjadi `resource-id`, di iOS menjadi `accessibilityIdentifier`.
/// `container: true` wajib supaya id menempel ke elemen ini saja, bukan ke induknya.
class TestId extends StatelessWidget {
  const TestId(this.id, {super.key, required this.child});
  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(identifier: id, container: true, child: child);
}
