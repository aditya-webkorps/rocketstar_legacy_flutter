import 'package:boldcast_v3/base/base.dart';
import 'package:flutter/material.dart';

class ProBadge extends StatelessWidget {
  const ProBadge();
  
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        height: 15,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          image: DecorationImage(
            alignment: Alignment.topLeft,
            image: AssetImage(AppImages.pro),
          ),
        ),
      ),
    );
  }
}

class BetaBadge extends StatelessWidget {
  const BetaBadge();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topRight,
      child: Container(
        height: 15,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          image: DecorationImage(
            alignment: Alignment.topRight,
            image: AssetImage(AppImages.beta),
          ),
        ),
      ),
    );
  }
}

class StarBadge extends StatelessWidget {
  const StarBadge();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius:
              const BorderRadius.only(bottomRight: Radius.circular(7)),
          color: Theme.of(context).primaryColorDark,
        ),
        child: Icon(
          Icons.star,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      ),
    );
  }
}
