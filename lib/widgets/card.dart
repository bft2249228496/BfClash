import 'package:bfclash/common/common.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'fade_box.dart';
import 'text.dart';

class TelemetryDotGridPainter extends CustomPainter {
  const TelemetryDotGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..color = color;
    const step = 11.0;
    for (var x = step * 0.5; x < size.width; x += step) {
      for (var y = step * 0.5; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 0.95, paint);
      }
    }
  }

  @override
  bool shouldRepaint(TelemetryDotGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

class Info {
  final String label;
  final IconData? iconData;

  const Info({required this.label, this.iconData});
}

class InfoHeader extends StatelessWidget {
  final Info info;
  final List<Widget> actions;
  final EdgeInsets? padding;

  const InfoHeader({
    super.key,
    required this.info,
    this.padding,
    List<Widget>? actions,
  }) : actions = actions ?? const [];

  @override
  Widget build(BuildContext context) {
    EdgeInsetsGeometry nextPadding = (padding ?? baseInfoEdgeInsets);
    if (actions.isNotEmpty) {
      nextPadding = nextPadding.subtract(EdgeInsets.symmetric(vertical: 8.mAp));
    }
    return Padding(
      padding: nextPadding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 1,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Builder(
                  builder: (context) {
                    final accent = BfClashAccent.of(context);
                    final enabled = accent.enabled;
                    final colors = Theme.of(context).colorScheme;
                    final iconWidget = info.iconData != null
                        ? (accent.isTelemetry && !enabled
                              ? Container(
                                  width: 22,
                                  height: 22,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Icon(
                                    info.iconData,
                                    size: 14,
                                    color: colors.primary,
                                  ),
                                )
                              : Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Icon(
                                    info.iconData,
                                    color: enabled
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                ))
                        : const SizedBox.shrink();
                    final labelWidget = enabled
                        ? GradientText(
                            info.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                            gradient: LinearGradient(colors: accent.accent!),
                          )
                        : Text(
                            info.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: accent.isTelemetry
                                      ? FontWeight.w600
                                      : null,
                                  letterSpacing: accent.isTelemetry
                                      ? 0.25
                                      : null,
                                ),
                          );
                    return Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          iconWidget,
                          Flexible(
                            flex: 1,
                            child: TooltipText(text: labelWidget),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (actions.isNotEmpty)
            SizedBox(
              height: globalState.measure.titleSmallHeight + 16.ap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [...actions],
              ),
            ),
        ],
      ),
    );
  }
}

class CommonCard extends StatelessWidget {
  const CommonCard({
    super.key,
    bool? isSelected,
    this.type = CommonCardType.plain,
    this.onPressed,
    this.selectWidget,
    this.radius,
    this.padding,
    this.enterAnimated = false,
    this.info,
    this.onLongPress,
    this.shape,
    this.isError = false,
    this.enterActionsOnRight = false,
    this.skipTraversal = false,
    this.showTopStrip = false,
    required this.child,
  }) : isSelected = isSelected ?? false;

  final bool enterAnimated;
  final bool enterActionsOnRight;
  final bool skipTraversal;
  final bool showTopStrip;
  final bool isSelected;
  final bool isError;
  final void Function()? onPressed;
  final void Function()? onLongPress;
  final Widget? selectWidget;
  final Widget child;
  final EdgeInsets? padding;
  final Info? info;
  final CommonCardType type;
  final double? radius;
  final OutlinedBorder? shape;

  BorderSide _buildBorderSide(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    if (isError) {
      if (type == CommonCardType.filled) {
        return BorderSide(color: colorScheme.error);
      }
      final hoverColor = isSelected
          ? colorScheme.error.opacity80
          : colorScheme.error.opacity38;
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.pressed)) {
        return BorderSide(color: hoverColor);
      }
      return BorderSide(
        color: isSelected
            ? colorScheme.error.opacity60
            : colorScheme.error.opacity30,
      );
    }
    final isTelemetry = BfClashAccent.of(context).isTelemetry;
    if (type == CommonCardType.filled) {
      if (!isTelemetry) {
        return BorderSide.none;
      }
      return BorderSide(
        color: isSelected
            ? colorScheme.primary
            : colorScheme.outlineVariant.withValues(alpha: 0.75),
      );
    }
    final hoverColor = isSelected
        ? colorScheme.primary.opacity80
        : colorScheme.primary.opacity60;
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.pressed)) {
      return BorderSide(color: hoverColor);
    }
    return BorderSide(
      color: isSelected
          ? colorScheme.primary
          : isTelemetry
          ? colorScheme.outlineVariant
          : colorScheme.surfaceContainerHighest,
      width: isSelected && isTelemetry ? 1.25 : 1.0,
    );
  }

  Color? _buildBackgroundColor(BuildContext context) {
    final colorScheme = context.colorScheme;
    if (type == CommonCardType.filled) {
      if (isSelected) {
        return colorScheme.secondaryContainer.opacity80;
      }
      return colorScheme.surfaceContainerHigh;
    }
    if (isSelected) {
      final accent = BfClashAccent.of(context);
      return system.isDesktop || accent.isTelemetry
          ? Color.alphaBlend(
              colorScheme.primary.withValues(alpha: 0.11),
              colorScheme.surfaceContainerLow,
            )
          : colorScheme.secondaryContainer;
    }
    return colorScheme.surfaceContainerLow;
  }

  Color? _buildForegroundColor(BuildContext context) {
    final colorScheme = context.colorScheme;
    if (isError) {
      return colorScheme.error;
    }
    if (type == CommonCardType.filled) {
      if (isSelected) {
        return colorScheme.onSecondaryContainer;
      }
      return colorScheme.onSurfaceVariant;
    }
    if (isSelected) {
      return BfClashAccent.of(context).isTelemetry
          ? colorScheme.onSurface
          : colorScheme.onSecondaryContainer;
    }
    return colorScheme.onSurfaceVariant;
  }

  Color? _buildIconColor(BuildContext context) {
    final colorScheme = context.colorScheme;
    if (isError) {
      return colorScheme.error;
    }
    return colorScheme.primary;
  }

  double _effectiveRadius(BuildContext context) {
    if (BfClashAccent.of(context).isTelemetry) {
      return 10.0;
    }
    return radius ?? AppCorner.md;
  }

  Widget _buildButton(
    BuildContext context,
    Widget childWidget,
    FocusNode? focusNode,
  ) {
    final effectiveShape = shape ?? AppShape.all(_effectiveRadius(context));
    return switch (type == CommonCardType.filled) {
      true => FilledButton(
        focusNode: focusNode,
        onLongPress: onLongPress,
        clipBehavior: Clip.antiAlias,
        style:
            FilledButton.styleFrom(
              padding: padding ?? EdgeInsets.zero,
              shape: effectiveShape,
              iconSize: 20,
              iconColor: _buildIconColor(context),
              foregroundColor: _buildForegroundColor(context),
              side: BorderSide.none,
              elevation: 0,
            ).copyWith(
              backgroundColor: WidgetStatePropertyAll(
                _buildBackgroundColor(context),
              ),
              side: WidgetStateProperty.resolveWith(
                (states) => _buildBorderSide(context, states),
              ),
            ),
        onPressed: onPressed,
        child: childWidget,
      ),
      false => OutlinedButton(
        focusNode: focusNode,
        onLongPress: onLongPress,
        clipBehavior: Clip.antiAlias,
        style:
            OutlinedButton.styleFrom(
              padding: padding ?? EdgeInsets.zero,
              shape: effectiveShape,
              iconSize: 20,
              iconColor: _buildIconColor(context),
              backgroundColor: _buildBackgroundColor(context),
              foregroundColor: _buildForegroundColor(context),
              elevation: 0,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => _buildBorderSide(context, states),
              ),
            ),
        onPressed: onPressed,
        child: childWidget,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    var childWidget = child;

    if (info != null) {
      childWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InfoHeader(
            padding: baseInfoEdgeInsets.copyWith(bottom: 0),
            info: info!,
          ),
          Flexible(flex: 1, child: child),
        ],
      );
    }

    final topStripColor = BfClashAccent.of(context).topStripColor;
    if (topStripColor != null &&
        (isSelected || showTopStrip) &&
        type != CommonCardType.filled) {
      childWidget = Stack(
        children: [
          childWidget,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(height: 2.5, color: topStripColor),
            ),
          ),
        ],
      );
    }

    if (selectWidget != null && isSelected) {
      final List<Widget> children = [];
      children.add(childWidget);
      children.add(Positioned.fill(child: selectWidget!));
      childWidget = Stack(children: children);
    }

    final button = skipTraversal
        ? _SkipTraversalScope(
            builder: (focusNode) =>
                _buildButton(context, childWidget, focusNode),
          )
        : _buildButton(context, childWidget, null);
    final card = !enterActionsOnRight
        ? button
        : Focus(
            canRequestFocus: false,
            onKeyEvent: (_, event) {
              if (event is! KeyDownEvent ||
                  event.logicalKey != LogicalKeyboardKey.arrowRight) {
                return KeyEventResult.ignored;
              }
              final focusNode = FocusManager.instance.primaryFocus;
              final context = focusNode?.context;
              if (focusNode == null ||
                  context == null ||
                  context.findAncestorWidgetOfExactType<IconButton>() != null) {
                return KeyEventResult.ignored;
              }
              return focusNode.nextFocus()
                  ? KeyEventResult.handled
                  : KeyEventResult.ignored;
            },
            child: button,
          );

    final decoratedCard =
        Theme.brightnessOf(context) == Brightness.light &&
            BfClashAccent.of(context).isTelemetry &&
            type == CommonCardType.plain
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_effectiveRadius(context)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: card,
          )
        : card;

    return switch (enterAnimated) {
      true => FadeScaleEnterBox(child: decoratedCard),
      false => decoratedCard,
    };
  }
}

class _SkipTraversalFocusNode extends FocusNode {
  @override
  bool get skipTraversal => true;
}

class _SkipTraversalScope extends StatefulWidget {
  const _SkipTraversalScope({required this.builder});

  final Widget Function(FocusNode focusNode) builder;

  @override
  State<_SkipTraversalScope> createState() => _SkipTraversalScopeState();
}

class _SkipTraversalScopeState extends State<_SkipTraversalScope> {
  final FocusNode _focusNode = _SkipTraversalFocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(_focusNode);
  }
}

class SelectIcon extends StatelessWidget {
  const SelectIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.inversePrimary,
      shape: AppShape.circle,
      child: Container(
        padding: const EdgeInsets.all(4),
        child: const Icon(Icons.check, size: 16),
      ),
    );
  }
}

class SettingsBlock extends StatelessWidget {
  final String title;
  final List<Widget> settings;

  const SettingsBlock({super.key, required this.title, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          InfoHeader(info: Info(label: title)),
          Card(
            color: context.colorScheme.surfaceContainer,
            child: Column(children: settings),
          ),
        ],
      ),
    );
  }
}
