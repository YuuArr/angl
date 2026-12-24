import 'dart:math';
import 'dart:ui';

import 'package:angl/features/aim/object_picker.dart';
import 'package:flutter_test/flutter_test.dart';

ObjectBox _box(
  double l,
  double t,
  double r,
  double b, {
  int? id,
  String? label,
}) => ObjectBox(rect: Rect.fromLTRB(l, t, r, b), trackingId: id, label: label);

void main() {
  group('pickObject', () {
    test('ignores boxes that are tiny or cover almost the whole frame', () {
      expect(pickObject([_box(0.5, 0.5, 0.52, 0.52)]), isNull);
      expect(pickObject([_box(0, 0, 0.95, 0.95)]), isNull);
    });

    test('prefers the larger, more central object', () {
      final big = _box(0.3, 0.3, 0.6, 0.7);
      final small = _box(0.8, 0.05, 0.9, 0.15);
      expect(pickObject([small, big]), same(big));
    });

    test('keeps the object it is already tracking', () {
      final tracked = _box(0.7, 0.7, 0.8, 0.8, id: 7);
      final bigger = _box(0.3, 0.3, 0.6, 0.7, id: 9);
      expect(pickObject([bigger, tracked], trackingId: 7), same(tracked));
    });
  });

  group('ObjectPicker', () {
    test('reports the centre of the chosen box with its label', () {
      final picker = ObjectPicker()
        ..feed([_box(0.2, 0.4, 0.4, 0.8, label: 'Plant')]);
      expect(picker.center!.x, closeTo(0.3, 1e-9));
      expect(picker.center!.y, closeTo(0.6, 1e-9));
      expect(picker.label, 'Tanaman');
    });

    test('smooths jumps between frames', () {
      final picker = ObjectPicker()
        ..feed([_box(0.2, 0.2, 0.4, 0.4, id: 1)])
        ..feed([_box(0.4, 0.2, 0.6, 0.4, id: 1)]);
      expect(picker.center!.x, closeTo(0.4, 1e-9));
    });

    test('a new object replaces the old one without smoothing', () {
      final picker = ObjectPicker()
        ..feed([_box(0.1, 0.1, 0.3, 0.3, id: 1)])
        ..feed([_box(0.6, 0.6, 0.8, 0.8, id: 2)]);
      expect(picker.center, const Point(0.7, 0.7));
    });

    test('survives a few missed frames, then lets go', () {
      final picker = ObjectPicker()..feed([_box(0.2, 0.2, 0.4, 0.4)]);
      for (var i = 0; i < ObjectPicker.missTolerance; i++) {
        picker.feed(const []);
        expect(picker.center, isNotNull);
      }
      picker.feed(const []);
      expect(picker.center, isNull);
      expect(picker.label, isNull);
    });
  });

  test('labels are translated, unknown ones become a plain "Objek"', () {
    expect(objectLabelText('Food'), 'Makanan');
    expect(objectLabelText('Home good'), 'Barang');
    expect(objectLabelText('Fashion good'), 'Pakaian');
    expect(objectLabelText('Place'), 'Tempat');
    expect(objectLabelText('Something else'), 'Objek');
    expect(objectLabelText(null), 'Objek');
  });
}
