import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:flutter/material.dart';

mixin DropdownGenerator {
  ///
  /// [resourcesToDropdown] function gets  `List<OAuthResource?>?` resources and returns
  /// List of Dropdowns as type `List<DropdownMenuItem<String>>`.
  ///
  List<DropdownMenuItem<String>> resourcesToDropdown({
    List<OAuthResource?>? resources,
  }) {
    List<DropdownMenuItem<String>> dropdownItems = [];
    List<int> hashkeys = [];

    for (OAuthResource? _resource in resources ?? []) {
      if (_resource?.id != null) {
        DropdownMenuItem<String> _button = DropdownMenuItem<String>(
          child: Text(_resource?.name ?? _resource!.id!),
          value: _resource?.id,
        );
        if (!hashkeys.contains(_button.hashCode)) {
          hashkeys.add(_button.hashCode);
          dropdownItems.add(_button);
        }
      }
    }

    return dropdownItems;
  }

  ///
  /// [identifiersToDropdown] function gets identifiers and returns
  /// List of Dropdowns as type `List<DropdownMenuItem<String>>`.
  ///
  List<DropdownMenuItem<String>> identifiersToDropdown({
    List<String?>? identifiers,
  }) {
    List<DropdownMenuItem<String>> _oauthDropdownItems = [];

    for (var item in identifiers ?? []) {
      if (item?.isNotEmpty ?? false) {
        _oauthDropdownItems.add(DropdownMenuItem<String>(
          child: Text(item),
          value: item,
        ));
      }
    }

    return _oauthDropdownItems;
  }

  ///
  /// [keyValueToDropdown] function gets identifiers as type Map and returns
  /// List of Dropdowns as type `List<DropdownMenuItem<String>>`.
  ///
  List<DropdownMenuItem<String>> mapToDropdown({Map? identifiers}) {
    List<DropdownMenuItem<String>> _oauthDropdownItems = [];

    for (var item in identifiers?.values.toList() ?? []) {
      int? index = identifiers?.values.toList().indexOf(item);
      if (index != null && (item?.isNotEmpty ?? false)) {
        _oauthDropdownItems.add(DropdownMenuItem<String>(
          child: Text(item),
          value: identifiers?.keys.toList()[index].toString(),
        ));
      }
    }

    return _oauthDropdownItems;
  }

  ///
  /// [integrationsToDropdown] function gets integrations and returns
  /// List of Dropdowns as type `List<DropdownMenuItem<String>>`.
  ///
  List<DropdownMenuItem<String>> integrationsToDropdown({
    List<WorkspaceIntegration?>? integrations,
    SlideTypeFull? type,
    Map? field,
  }) {
    List<DropdownMenuItem<String>> _oauthDropdownItems = [];

    for (WorkspaceIntegration? item in integrations ?? []) {
      if ((item?.id?.toString().isNotEmpty ?? false) &&
          item?.type == field?['key']) {
        _oauthDropdownItems.add(DropdownMenuItem<String>(
          child: Text(item?.name ?? ''),
          value: item?.id.toString(),
        ));
      }
    }

    return _oauthDropdownItems;
  }

  ///
  /// [integrationsToDropdown] function gets integrations and returns
  /// List of Dropdowns as type `List<DropdownMenuItem<String>>`.
  ///
  List<DropdownMenuItem<String>> connectionsToDropdown({
    List<WorkspaceIntegration?>? integrations,
  }) {
    List<DropdownMenuItem<String>> _oauthDropdownItems = [];

    for (WorkspaceIntegration? item in integrations ?? []) {
      if (item?.id?.toString().isNotEmpty ?? false) {
        _oauthDropdownItems.add(DropdownMenuItem<String>(
          child: Text(item?.name ?? ''),
          value: item?.id.toString(),
        ));
      }
    }

    return _oauthDropdownItems;
  }
}
