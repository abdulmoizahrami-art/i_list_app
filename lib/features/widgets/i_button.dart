import 'package:ilist/ilist.dart';

class IButton extends StatelessWidget {
  const IButton({
    super.key,
    this.borderRadiud,
    required this.text,
    this.onTap,
    this.width,
    this.height,
  });

  final double? borderRadiud;
  final String text;
  final Function()? onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    //
    return FilledButton(
      onPressed: onTap,
      style: ButtonStyle(
        fixedSize: WidgetStatePropertyAll(Size(width ?? 200, height ?? 60)),
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.primary,
        ),
        
        shape: WidgetStatePropertyAll(
          OutlinedBorder.lerp(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadiud ?? 24),
            ),
            0.5,
          ),
        ),
      ),
      child: Text(text, style: TextStyle(fontSize: 18)),
    );
    //
  }
}
