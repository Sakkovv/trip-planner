import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_exception.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'meal.dart';
import 'meal_detail_screen.dart';
import 'meals_notifier.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) unawaited(context.read<MealsNotifier>().load());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) unawaited(context.read<MealsNotifier>().load(value));
    });
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() => 'Нет соединения с сетью. Проверьте интернет.',
    UnauthorizedException() => 'Ошибка авторизации (401).',
    NotFoundException() => 'Ничего не найдено (404).',
    ClientException(:final statusCode) => 'Ошибка запроса ($statusCode).',
    ServerException(:final statusCode) =>
      'Сервер временно недоступен ($statusCode).',
    BadResponseException(:final message) => 'Некорректные данные: $message',
  };

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<MealsNotifier>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchCtrl,
            decoration: const InputDecoration(
              hintText: 'Поиск блюд по API (например, Pasta, Beef)...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: _onSearchChanged,
            onSubmitted: (v) => unawaited(notifier.load(v)),
          ),
        ),
        if (notifier.isFromCache)
          MaterialBanner(
            content: Text(
              'Офлайн-режим: показаны кэшированные данные (${notifier.cachedAt?.toLocal()})',
            ),
            actions: [
              TextButton(
                onPressed: () => unawaited(notifier.load()),
                child: const Text('Обновить'),
              ),
            ],
          ),
        Expanded(child: _buildBody(notifier)),
      ],
    );
  }

  Widget _buildBody(MealsNotifier notifier) {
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
        message: 'Блюда по запросу не найдены',
        actionLabel: 'Сбросить поиск',
        onAction: () {
          _searchCtrl.clear();
          unawaited(notifier.load(''));
        },
      );
    }
    return RefreshIndicator(
      onRefresh: () => notifier.load(),
      child: _MealsResponsiveList(items: notifier.items),
    );
  }
}

class _MealsResponsiveList extends StatelessWidget {
  const _MealsResponsiveList({required this.items});
  final List<Meal> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.6,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => _MealCard(meal: items[i]),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: items.length,
          itemBuilder: (_, i) => _MealCard(meal: items[i]),
        );
      },
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal});
  final Meal meal;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(meal.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${meal.area} · ${meal.category} · ~${meal.estimatedMinutes} мин',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal))),
      ),
    );
  }
}
