import 'dart:convert';
import 'dart:typed_data';

/// Minimal OSC 1.0 argument model: only the types this app sends.
sealed class OscArg {
  const OscArg();
}

class OscInt extends OscArg {
  final int value;
  const OscInt(this.value);
}

class OscFloat extends OscArg {
  final double value;
  const OscFloat(this.value);
}

class OscBool extends OscArg {
  final bool value;
  const OscBool(this.value);
}

/// Encodes a single OSC message: padded address, type tag string, then
/// big-endian arguments (bool is encoded in the type tag only).
Uint8List encodeOscMessage(String address, List<OscArg> args) {
  final builder = BytesBuilder(copy: false);
  builder.add(_paddedString(address));

  final typeTag = StringBuffer(',');
  for (final arg in args) {
    typeTag.write(switch (arg) {
      OscInt() => 'i',
      OscFloat() => 'f',
      OscBool(value: true) => 'T',
      OscBool(value: false) => 'F',
    });
  }
  builder.add(_paddedString(typeTag.toString()));

  for (final arg in args) {
    switch (arg) {
      case OscInt(:final value):
        builder.add((ByteData(4)..setInt32(0, value, Endian.big)).buffer.asUint8List());
      case OscFloat(:final value):
        builder.add((ByteData(4)..setFloat32(0, value, Endian.big)).buffer.asUint8List());
      case OscBool():
        break;
    }
  }
  return builder.toBytes();
}

/// UTF-8 bytes + NUL terminator, padded with NULs to a 4-byte boundary.
Uint8List _paddedString(String s) {
  final bytes = utf8.encode(s);
  final total = (bytes.length + 4) & ~3;
  final out = Uint8List(total);
  out.setAll(0, bytes);
  return out;
}
