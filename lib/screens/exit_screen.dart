import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

class ExitScreen extends StatelessWidget {
  const ExitScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Great Job!",
              style: AppTheme.titleStyle.copyWith(fontSize: 48),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            
            SizedBox(height: 40),
            
            Icon(
              Icons.star_rounded,
              size: 120,
              color: Colors.yellow,
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .rotate(begin: -0.1, end: 0.1, duration: 1.seconds),

            SizedBox(height: 60),

            BouncyButton(
              text: "Play Again",
              onPressed: () => Navigator.pop(context),
              color: AppTheme.mint,
            ),
            
            SizedBox(height: 20),
            
            TextButton(
              onPressed: () => SystemNavigator.pop(),
              child: Text(
                "Exit App",
                style: TextStyle(fontSize: 20, color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
