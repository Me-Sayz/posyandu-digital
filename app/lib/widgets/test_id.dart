import 'package:flutter/widgets.dart';

/// Memberi id pada elemen supaya bisa diketuk Maestro (E2E test).
/// Di Android menjadi `resource-id`, di iOS menjadi `accessibilityIdentifier`.
/// `container: true` wajib supaya id menempel ke elemen ini saja, bukan ke induknya.
/// `KeyedSubtree` dengan id sebagai key: jika baris daftar berpindah urutan, node
/// semantics dibuat ulang sehingga id di Android tidak tertinggal id lama.
class TestId extends StatelessWidget {
  const TestId(this.id, {super.key, required this.child});
  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
        key: ValueKey('test-id-$id'),
        child: Semantics(identifier: id, container: true, child: child),
      );
}
