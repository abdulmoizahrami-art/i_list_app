import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';

/// Owns a [ScrollController] and requests the next page near the end of the list.
class LoadMoreScope extends StatefulWidget {
  const LoadMoreScope({
    super.key,
    required this.hasMore,
    required this.onLoadMore,
    required this.builder,
  });

  final bool hasMore;
  final VoidCallback onLoadMore;
  final Widget Function(ScrollController controller) builder;

  @override
  State<LoadMoreScope> createState() => _LoadMoreScopeState();
}

class _LoadMoreScopeState extends State<LoadMoreScope> {
  final _controller = ScrollController();
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    _scheduleFill();
  }

  @override
  void didUpdateWidget(covariant LoadMoreScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasMore) {
      _scheduleFill();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    if (position.pixels >=
        position.maxScrollExtent - AppPagination.loadMoreExtent) {
      _requestMore();
    }
  }

  void _scheduleFill() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.hasMore || !_controller.hasClients) return;
      if (_controller.position.maxScrollExtent <=
          AppPagination.loadMoreExtent) {
        _requestMore();
      }
    });
  }

  void _requestMore() {
    if (!widget.hasMore || _requesting) return;
    _requesting = true;
    widget.onLoadMore();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requesting = false;
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

List<T> takeVisibleItems<T>(List<T> items, int visibleCount) {
  if (visibleCount >= items.length) return items;
  return items.sublist(0, visibleCount);
}
