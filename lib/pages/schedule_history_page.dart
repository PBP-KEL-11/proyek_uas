
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/schedule_api.dart';
import '../authentication/services/api_client.dart' as auth;
import '../models/schedule.dart';
import '../theme/tanamin_palette.dart';

class CareHistoryPage extends StatefulWidget {
  const CareHistoryPage({super.key});

  @override
  State<CareHistoryPage> createState() => _CareHistoryPageState();
}

class _CareHistoryPageState extends State<CareHistoryPage> {
  late final ScheduleApi _scheduleApi;
  late final ScrollController _scrollController;

  final List<ScheduleTask> _logs = [];

  int _nextOffset = 0;

  bool _hasMore = true;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;

  Object? _initialError;
  Object? _loadMoreError;

  @override
  void initState() {
    super.initState();

    _scheduleApi = ScheduleApi(
      context.read<auth.ApiClient>(),
    );

    _scrollController = ScrollController()
      ..addListener(_onScroll);

    _loadInitialLogs();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  // ==========================================
  // PARSE API RESPONSE
  // ==========================================

  List<ScheduleTask> _parseLogs(dynamic rawLogs) {
    if (rawLogs is! List) {
      throw const FormatException(
        'Data logs dari API tidak valid.',
      );
    }

    return rawLogs.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'Format item riwayat tidak valid.',
        );
      }

      return ScheduleTask.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // ==========================================
  // INITIAL LOAD
  // ==========================================

  Future<void> _loadInitialLogs() async {
    try {
      final response = await _scheduleApi.getCareLogs(
        offset: 0,
      );

      final newLogs = _parseLogs(response['logs']);

      if (!mounted) return;

      setState(() {
        _logs
          ..clear()
          ..addAll(newLogs);

        _nextOffset =
            (response['next_offset'] as num?)?.toInt() ??
                newLogs.length;

        _hasMore = response['has_more'] == true;
        _initialError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _initialError = e;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isInitialLoading = false;
        });

        _checkIfMoreIsNeeded();
      }
    }
  }

  // ==========================================
  // INFINITE SCROLL
  // ==========================================

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 180) {
      _loadMoreLogs();
    }
  }

  // Memastikan halaman otomatis memuat data berikutnya
  // jika halaman pertama belum memenuhi tinggi layar.
  void _checkIfMoreIsNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_scrollController.hasClients ||
          !_hasMore ||
          _isLoadingMore ||
          _isInitialLoading) {
        return;
      }

      if (_scrollController.position.extentAfter < 180) {
        _loadMoreLogs();
      }
    });
  }

  Future<void> _loadMoreLogs() async {
    if (_isLoadingMore ||
        !_hasMore ||
        _isInitialLoading ||
        _initialError != null) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });

    try {
      final response = await _scheduleApi.getCareLogs(
        offset: _nextOffset,
      );

      final newLogs = _parseLogs(response['logs']);

      if (!mounted) return;

      setState(() {
        _logs.addAll(newLogs);

        _nextOffset =
            (response['next_offset'] as num?)?.toInt() ??
                (_nextOffset + newLogs.length);

        _hasMore = response['has_more'] == true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadMoreError = e;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });

        // Kalau masih ada halaman berikutnya dan
        // konten belum memenuhi layar, muat lagi.
        if (_hasMore && _loadMoreError == null) {
          _checkIfMoreIsNeeded();
        }
      }
    }
  }

  // ==========================================
  // RETRY
  // ==========================================

  Future<void> _retryInitial() async {
    setState(() {
      _isInitialLoading = true;
      _initialError = null;
      _logs.clear();
      _nextOffset = 0;
      _hasMore = true;
    });

    await _loadInitialLogs();
  }

  // ==========================================
  // DATE FORMATTING
  // ==========================================

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    final local = date.toLocal();

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF2E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.history,
                size: 32,
                color: TanaminColors.forest,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada riwayat perawatan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: TanaminColors.deepForest,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Aktivitas perawatan tanaman yang sudah '
              'diselesaikan akan muncul di sini.',
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget _buildInitialError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat riwayat perawatan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _retryInitial,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // LOG ITEM
  // ==========================================
  
  Widget _buildLogItem(ScheduleTask log) {
    final completedAt = log.completedAt?.toLocal();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Nama tanaman dan jenis perawatan.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.plantName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  log.taskTypeLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Tanggal dan waktu.
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatDate(completedAt ?? log.dueDate),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                completedAt == null
                    ? 'Selesai'
                    : _formatTime(completedAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  // ==========================================
  // PAGINATION FOOTER
  // ==========================================

  Widget _buildPaginationFooter() {
    if (_loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 20,
        ),
        child: Center(
          child: TextButton.icon(
            onPressed: _loadMoreLogs,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Gagal memuat. Coba lagi'),
          ),
        ),
      );
    }

    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: SizedBox(
            width: 23,
            height: 23,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: TanaminColors.forest,
            ),
          ),
        ),
      );
    }

    // Tidak ada tombol atau indikator ketika belum loading.
    return const SizedBox(height: 24);
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: TanaminColors.deepForest,
          ),
          tooltip: 'Kembali',
        ),

        title: const Text(
          'Riwayat Perawatan',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: TanaminColors.deepForest,
          ),
        ),
      ),

      body: _isInitialLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: TanaminColors.forest,
              ),
            )
          : _initialError != null
              ? _buildInitialError()
              : _logs.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        20, 8, 20, 24,
                      ),

                      // Footer hanya tersedia selama backend
                      // menyatakan masih ada halaman berikutnya.
                      itemCount: _logs.length +
                          (_hasMore ? 1 : 0),

                      itemBuilder: (context, index) {
                        if (index >= _logs.length) {
                          return _buildPaginationFooter();
                        }

                        return Column(
                          children: [
                            _buildLogItem(_logs[index]),

                            if (index < _logs.length - 1)
                              const Divider(
                                height: 1,
                                thickness: 0.7,
                                color: Color(0xFFECEFEA),
                                indent: 59,
                              ),
                          ],
                        );
                      },
                    ),
    );
  }
}
