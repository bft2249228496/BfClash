import 'package:material_ui/material_ui.dart';

class IpAddressText extends StatelessWidget {
  const IpAddressText({super.key, required this.address, required this.child});

  final String address;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: address,
      triggerMode: TooltipTriggerMode.longPress,
      preferBelow: false,
      excludeFromSemantics: true,
      child: FittedBox(
        alignment: Alignment.centerLeft,
        fit: BoxFit.scaleDown,
        child: child,
      ),
    );
  }
}
