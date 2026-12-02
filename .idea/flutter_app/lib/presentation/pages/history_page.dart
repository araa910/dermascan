import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubit/history_cubit.dart';
import 'result_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<HistoryCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('dd MMM yyyy HH:mm', 'id_ID');

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pemeriksaan')),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state is HistoryLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is HistoryError) {
            return Center(child: Text(state.message));
          }
          final items = (state as HistoryLoaded).items;
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada riwayat pemeriksaan.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final item = items[i];
              final path = item.imagePath;
              return ListTile(
                leading: SizedBox(
                  width: 56,
                  height: 56,
                  child: path != null && File(path).existsSync()
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(File(path), fit: BoxFit.cover),
                        )
                      : const Icon(Icons.image_not_supported),
                ),
                title: Text(item.result.diseaseName),
                subtitle: Text(
                  '${item.result.confidence.toStringAsFixed(1)}%  |  '
                  '${format.format(item.createdAt)}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => context.read<HistoryCubit>().delete(item.id),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ResultPage(result: item.result, imagePath: item.imagePath),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
