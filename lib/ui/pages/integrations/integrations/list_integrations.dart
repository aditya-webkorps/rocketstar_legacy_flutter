import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/integration_type.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/list_integration_styles.dart';
import 'package:boldcast_v3/ui/widgets/integration_button/integration_button.dart';
import 'package:flutter/material.dart';

class ListNewIntegrations extends StatefulWidget {
  @override
  _ListNewIntegrationsPageState createState() =>
      _ListNewIntegrationsPageState();
}

class _ListNewIntegrationsPageState extends State<ListNewIntegrations> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  final ListIntegrationStyles _styles = ListIntegrationStyles();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<IntegrationType?>>(
        stream: AppModel().integrations.integrationTypesStream,
        builder: (context, snapshot) {
          return Column(
            children: [
              Container(
                padding: _styles.headerPadding,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      locals.newIntegration,
                      style: Theme.of(context).primaryTextTheme.headlineLarge
                    ),
                    Icon(
                      CustomIcons.integrations,
                      color: Theme.of(context).primaryColorDark,
                    )
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  itemCount: snapshot.data?.length ?? 0,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _styles.crossAxisCount,
                    childAspectRatio: MediaQuery.of(context).size.width >
                            MediaQuery.of(context).size.height
                        ? _styles.childAspectRatioMax
                        : AppModel().ui.deviceIsIpad
                            ? _styles.childIpadAspectRatioMin
                            : _styles.childAspectRatioMin,
                  ),
                  itemBuilder: (_, int index) => IntegrationButton(
                    integration: snapshot.data![index]!,
                    enabled: false,
                  ),
                ),
              ),
            ],
          );
        });
  }
}
