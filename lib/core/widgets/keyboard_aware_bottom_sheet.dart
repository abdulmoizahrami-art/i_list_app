import 'package:flutter/material.dart';

import 'package:ilist/core/constants/app_constants.dart';

class KeyboardAwareBottomSheet extends StatefulWidget {
  const KeyboardAwareBottomSheet({
    super.key,
    this.footer,
    this.title,
    this.backgroundColor,
    this.showHandle = true,
    this.handleWidth = 42,
    this.handleTopPadding = AppSpacing.sm,
    this.handleColor,
    this.maxHeightFactor = 0.82,
    this.fitContent = false,
    this.sheetMargin = EdgeInsets.zero,
    this.borderRadius,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 20),
    this.footerPadding = const EdgeInsets.fromLTRB(
      20,
      AppSpacing.md,
      20,
      AppSpacing.md,
    ),
    this.scrollController,
    this.scrollPhysics,
    required this.child,
  });

  final Widget? footer;
  final Widget? title;
  final Color? backgroundColor;
  final bool showHandle;
  final double handleWidth;
  final double handleTopPadding;
  final Color? handleColor;
  final double maxHeightFactor;
  final bool fitContent;
  final EdgeInsets sheetMargin;
  final BorderRadius? borderRadius;
  final EdgeInsets contentPadding;
  final EdgeInsets footerPadding;
  final ScrollController? scrollController;
  final ScrollPhysics? scrollPhysics;
  final Widget child;

  @override
  State<KeyboardAwareBottomSheet> createState() =>
      _KeyboardAwareBottomSheetState();
}

class _KeyboardAwareBottomSheetState extends State<KeyboardAwareBottomSheet> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.scrollController ?? ScrollController();
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);

    final keyboardInset = mediaQuery.viewInsets.bottom;
    final availableHeight = (mediaQuery.size.height - keyboardInset)
        .clamp(0.0, mediaQuery.size.height)
        .toDouble();

    final sheetHeight =
        availableHeight * widget.maxHeightFactor.clamp(0.0, 1.0);

    final scrollView = SingleChildScrollView(
      controller: _controller,
      physics: widget.scrollPhysics,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        widget.contentPadding.left,
        0,
        widget.contentPadding.right,
        widget.footer == null ? AppSpacing.xl : AppSpacing.sm,
      ),
      child: widget.child,
    );

    final sheet = Padding(
      padding: widget.sheetMargin,
      child: Material(
        color: widget.backgroundColor ?? theme.colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius:
            widget.borderRadius ??
            const BorderRadius.vertical(top: Radius.circular(AppRadii.pill)),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            mainAxisSize: widget.fitContent
                ? MainAxisSize.min
                : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showHandle)
                Padding(
                  padding: EdgeInsets.only(top: widget.handleTopPadding),
                  child: Center(
                    child: Container(
                      width: widget.handleWidth,
                      height: 5,
                      decoration: BoxDecoration(
                        color:
                            widget.handleColor ??
                            theme.colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.35,
                            ),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),

              if (widget.title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: DefaultTextStyle(
                    style: theme.textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFamily: theme.textTheme.titleLarge?.fontFamily,
                    ),
                    textAlign: TextAlign.center,
                    child: widget.title!,
                  ),
                ),

              if (widget.fitContent)
                Flexible(fit: FlexFit.loose, child: scrollView)
              else
                Expanded(child: scrollView),

              if (widget.footer != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    widget.footerPadding.left,
                    widget.footerPadding.top,
                    widget.footerPadding.right,
                    widget.footerPadding.bottom,
                  ),
                  child: widget.footer,
                ),
            ],
          ),
        ),
      ),
    );

    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: widget.fitContent
            ? ConstrainedBox(
                constraints: BoxConstraints(maxHeight: sheetHeight),
                child: SizedBox(width: double.infinity, child: sheet),
              )
            : SizedBox(
                height: sheetHeight,
                width: double.infinity,
                child: sheet,
              ),
      ),
    );
  }
}
