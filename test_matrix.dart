
import 'package:vector_math/vector_math_64.dart';

void main() {
  final a = Matrix4.identity();
  final b = Matrix4.identity();
  print('a: $a');
  print('a.runtimeType: ${a.runtimeType}');
  print('a.setFrom? ${a is Matrix4}');
  // print('a.copyFrom?');
  // a.copyFrom(b);
  // print('a.copyFrom b: $a');
  print('a.setFrom?');
  a.setFrom(b);
  print('a.setFrom b: $a');
  print('a.multiply?');
  a.multiply(b);
  print('a.multiply b: $a');
}
