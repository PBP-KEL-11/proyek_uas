import 'package:http/http.dart' as http;
import 'session_http_native.dart'
    if (dart.library.js_interop) 'session_http_web.dart' as platform;

final http.Client sessionHttp = platform.createSessionClient();
