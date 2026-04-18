import 'package:flutter/material.dart';
import 'package:solution_4_setting/models/slide.dart';

class SlideItem extends StatelessWidget {
  final int currentIndex;
  const SlideItem(this.currentIndex, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: AssetImage(slideList[currentIndex].imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 40),
        Text(slideList[currentIndex].title),
        const SizedBox(height: 10),
        Text(slideList[currentIndex].description),
      ],
    );
  }
}
