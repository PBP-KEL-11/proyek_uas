import 'package:flutter/material.dart';
import 'package:proyek_uas/api/api_health.dart';

class ApiCheckPage extends StatefulWidget {
  const ApiCheckPage({super.key});

  @override
  State<ApiCheckPage> createState() => _ApiCheckPageState();
}

class _ApiCheckPageState extends State<ApiCheckPage> {
  final ApiHealthChecker _checker = ApiHealthChecker();

  bool _loading = false;
  List<CheckResult> _results = const [];
  String? _fatalError;

  @override
  void initState() {
    super.initState();
    _runChecks();
  }

  @override
  void dispose() {
    _checker.close();
    super.dispose();
  }

  Future<void> _runChecks() async {
    setState(() {
      _loading = true;
      _fatalError = null;
    });

    try {
      final results = await _checker.checkAll();
      if (!mounted) return;
      setState(() => _results = results);
    } catch (e) {
      if (!mounted) return;
      setState(() => _fatalError = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reachable = _results.where((r) => r.reachable).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek API'),
        actions: [
          IconButton(
            tooltip: 'Cek ulang',
            onPressed: _loading ? null : _runChecks,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _runChecks,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _baseUrlCard(context),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_fatalError != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Gagal menjalankan pengecekan: $_fatalError'),
                ),
              ),
            if (!_loading && _results.isNotEmpty) ...[
              _summaryBanner(context, reachable, _results.length),
              const SizedBox(height: 12),
              ..._results.map((r) => _resultTile(context, r)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _baseUrlCard(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.link),
        title: const Text('Base URL'),
        subtitle: Text(_checker.baseUrl),
      ),
    );
  }

  Widget _summaryBanner(BuildContext context, int reachable, int total) {
    final allReachable = reachable == total;
    final color = allReachable ? Colors.green : Colors.orange;
    return Card(
      color: color.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              allReachable ? Icons.check_circle : Icons.warning_amber_rounded,
              color: color.shade700,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                allReachable
                    ? 'Semua endpoint merespons ($reachable/$total).'
                    : 'Hanya $reachable/$total endpoint yang merespons.',
                style: TextStyle(
                  color: color.shade900,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultTile(BuildContext context, CheckResult result) {
    final Color color;
    final IconData icon;
    final String status;

    if (result.ok) {
      color = Colors.green;
      icon = Icons.check_circle;
      status = 'OK';
    } else if (result.reachable) {
      color = Colors.orange;
      icon = Icons.info;
      status = 'OK (butuh login / ${result.statusCode})';
    } else {
      color = Colors.red;
      icon = Icons.cancel;
      status = 'GAGAL';
    }

    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(result.endpoint.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.endpoint.path),
            const SizedBox(height: 4),
            Text(result.message),
            Text('${result.latency.inMilliseconds} ms'),
          ],
        ),
        trailing: Text(
          status,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
