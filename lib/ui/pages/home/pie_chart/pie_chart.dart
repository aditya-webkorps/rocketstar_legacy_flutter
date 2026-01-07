import 'package:boldcast_v3/base/themes.dart';
import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';

class PieOutsideLabelChart extends StatelessWidget {
  final Map<String, double> data;

  PieOutsideLabelChart(this.data);

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: ValueKey(data),
      padding: const EdgeInsets.only(left: 18.0, top: 10, bottom: 10),
      child: PieChart(
        dataMap: data,
        colorList: AppThemes.pieChartColors,
        legendOptions: const LegendOptions(
            showLegends: true,
            showLegendsInRow: false,
            legendPosition: LegendPosition.right),
        chartValuesOptions: ChartValuesOptions(
          showChartValuesOutside: true,
          showChartValuesInPercentage: true,
        ),
      ),
    );
  }
}
