import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/integration_type.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_dialog.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import 'package:boldcast_v3/ui/widgets/integration_button/integration_button_styles.dart';
import 'package:flutter/material.dart';

class IntegrationButton extends StatelessWidget {
  final IntegrationType integration;
  final bool enabled;

  IntegrationButton({
    required this.integration,
    this.enabled = true,
  });

  final InterationButtonStyles _styles = InterationButtonStyles();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    _styles.buttonImagePaddingAll = _styles.buttonImagePaddingAllMin;

    if (screenWidth > screenHeight) {
      screenWidth = MediaQuery.of(context).size.height;
      screenHeight = MediaQuery.of(context).size.width;
    }
    if (AppModel().ui.deviceIsIpad) {
      _styles.buttonImagePaddingAll = _styles.buttonImagePaddingAllMax;
    }

    final double _buttonSize = screenWidth * _styles.buttonMaxWidthFactor;
    final BorderRadius _borderRadius = BorderRadius.circular(_buttonSize / 2);
    return Center(
      child: Padding(
        padding: _styles.buttonVerticalPadding,
        child: Stack(
          children: <Widget>[
            Column(
              children: [
                Center(
                  child: Container(
                    width: _buttonSize,
                    height: _buttonSize,
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: _borderRadius,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context)
                              .secondaryHeaderColor
                              .withOpacity(AppThemes.OPACITY_LOW),
                          blurRadius: _styles.buttonShadowBlurRadius,
                          offset: _styles.buttonShadowOffset,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: _borderRadius,
                      child: InkWell(
                        borderRadius: _borderRadius,
                        onTap: () {
                          if (integration.type == null) return;
                          // If resource is ClientToken type, show integration form.
                          if (AppModel()
                              .integrations
                              .resourseIsClientTokenType(integration)) {
                            Dialogs().showMainDialog(
                              expandedByHeight: false,
                              content: IntegrationForm(
                                child:
                                    IntegrationDialog(integration: integration),
                              ),
                            );
                          }
                          // If resource is OAuth type, try opening url.
                          else if (AppModel()
                              .integrations
                              .resourseIsOAuthType(integration)) {
                            AppModel()
                                .integrations
                                .processOAuthIntegrations(type: integration);
                          }
                        },
                        child: Padding(
                            padding:
                                EdgeInsets.all(_styles.buttonImagePaddingAll),
                            child: integration.image),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      top: DynamicSize.size(
                          screenWidth: screenWidth,
                          size: _styles.nameTopPadding)),
                  child: Text(
                    integration.name ?? '',
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
                        color: Theme.of(context).secondaryHeaderColor),
                  ),
                ),
              ],
            ),
            if (this.enabled)
              Positioned(
                top: _styles.checkIconTopPosition,
                right: _styles.checkIconRightPosition,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).indicatorColor,
                    borderRadius: _borderRadius,
                  ),
                  padding: _styles.checkIconPadding,
                  child: Icon(
                    Icons.check,
                    color: Colors.white,
                    size: _styles.checkIconSize,
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}
