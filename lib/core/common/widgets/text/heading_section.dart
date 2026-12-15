import 'package:flutter/material.dart';

class EAppHeadingSection extends StatelessWidget {
  final String btnText;
  final VoidCallback? onpressed;
  final String title;
  final bool showActionBtn;
  final Color? clr;

  const EAppHeadingSection({
    super.key,
    this.btnText = "View All",
    this.onpressed,
    required this.title,
    this.showActionBtn = true,
    this.clr = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall!.apply(color: clr),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        showActionBtn
            ? TextButton(onPressed: onpressed, child: Text(btnText))
            : const SizedBox()
      ],
    );
  }
}
