import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_exception.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'trip.dart';
import 'trip_form_screen.dart';
import 'trips_notifier.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) unawaited(context.read<TripsNotifier>().load());
    });
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() => 'Нет соединения при загрузке поездок.',
    UnauthorizedException() => 'Ошибка авторизации (401).',
    NotFoundException() => 'Список поездок не найден (404).',
    ClientException(:final statusCode) => 'Ошибка запроса ($statusCode).',
    ServerException(:final statusCode) => 'Ошибка сервера ($statusCode).',
    BadResponseException(:final message) => 'Ошибка формата: $message',
  };

  Future<void> _openForm([Trip? trip]) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute(builder: (_) => TripFormScreen(initialTrip: trip)),
    );
    if (saved != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Сохранено: ${saved.countryName}')),
      );
    }
  }

  Future<void> _confirmDelete(Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить поездку?'),
        content: Text('Удалить "${trip.countryName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<TripsNotifier>().deleteTrip(trip.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<TripsNotifier>();
    return Scaffold(
      body: _buildBody(notifier),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(TripsNotifier notifier) {
    if (notifier.isLoading && notifier.items.isEmpty) {
      return const LoadingView();
    }
    final error = notifier.error;
    if (error != null && notifier.items.isEmpty) {
      return ErrorView(
        message: _errorMessage(error),
        onRetry: () => unawaited(notifier.load()),
      );
    }
    if (notifier.items.isEmpty) {
      return EmptyView(
        message: 'У вас пока нет запланированных поездок',
        actionLabel: 'Добавить первую',
        onAction: () => _openForm(),
      );
    }
    return RefreshIndicator(
      onRefresh: () => notifier.load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: notifier.items.length,
        itemBuilder: (_, i) {
          final trip = notifier.items[i];
          return Card(
            child: ListTile(
              title: Text(trip.countryName),
              subtitle: Text(
                '${trip.status.toUpperCase()} · ${trip.durationDays} дн. · \$${trip.budget.toStringAsFixed(0)}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(trip),
              ),
              onTap: () => _openForm(trip),
            ),
          );
        },
      ),
    );
  }
}
