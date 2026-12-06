import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppVersionText extends StatelessWidget {
  final Color? textColor;
  const AppVersionText({super.key, this.textColor});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final info = snapshot.data!;

        return Text('App Version ${info.version} (${info.buildNumber})', style: TextStyle(fontSize: 12, color: textColor ?? Colors.black54));
      },
    );
  }
}
