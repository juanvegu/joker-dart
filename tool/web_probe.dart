// Compiled by CI to check that every package supports JavaScript and WASM.
// ignore_for_file: depend_on_referenced_packages
import 'package:dio/dio.dart';
import 'package:joker_dio/joker_dio.dart';
import 'package:joker_http/joker_http.dart';

Future<void> main() async {
  Joker.start();
  Joker.stubText(text: 'ok');
  final url = Uri.parse('https://api.test.com');
  print((await createHttpClient().get(url)).body);
  final dio = Dio()..interceptors.add(JokerDioInterceptor());
  print((await dio.getUri<String>(url)).data);
  Joker.stop();
}
