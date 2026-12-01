import 'dart:typed_data';

import 'package:flutter_avif_platform_interface/flutter_avif_bridge.io.dart';
import 'package:flutter_avif_platform_interface/models/frame.pb.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('readFrame reads what the generated parser reads, pixels as a view',
      () {
    final Uint8List response = Frame(
      data: List<int>.generate(4 * 6, (i) => i),
      duration: 0.04,
      width: 2,
      height: 3,
    ).writeToBuffer();

    final Frame frame = FlutterAvifImpl.readFrame(response);

    expect(frame, Frame.fromBuffer(response));
    // A view: the pixels change with the response they were read from.
    final List<int> data = frame.data;
    expect(data, isA<Uint8List>());
    if (data is Uint8List) {
      response[data.offsetInBytes] = 99;
      expect(data.first, 99);
    }
  });

  test('readFrame skips fields it does not know', () {
    final Uint8List known = Frame(data: [7, 8], width: 1, height: 1)
        .writeToBuffer();
    // Field 9, varint 5: as a newer decoder might send.
    final Uint8List response = Uint8List.fromList([...known, 9 << 3, 5]);

    final Frame frame = FlutterAvifImpl.readFrame(response);

    expect(frame.data, [7, 8]);
    expect(frame.width, 1);
    expect(frame.height, 1);
  });
}
