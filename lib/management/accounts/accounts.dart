import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/billing/billing_info.dart';
import 'package:flutter/material.dart';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/utils/secure_storage.dart';
import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart' show UsersResponse;
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/account.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';

/// Contains actions specific for `Accounts`.
/// `Accounts` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Accounts {
  // The instance of BoldCastAPI.
  final BoldCastAPI _boldCastAPI = BoldCastAPI();

  // Accounts list.
  List<Account?> _accounts = [];

  static int? selectedAccountId;

  // Accounts getter.
  List<Account?> get accounts => _accounts;
  Account? get selectedAccount => _selectedAccount;

  static Account? _selectedAccount;

  // Accounts Stream.
  final BehaviorSubject<List<Account?>?> accountsStream =
      BehaviorSubject<List<Account?>?>();

  // Accounts Stream.
  final BehaviorSubject<List<Account?>?> receivedAccountsStream =
      BehaviorSubject<List<Account?>?>();

  // selected Account Billing Info Stream.
  final BehaviorSubject<BillingInfo?> billingInfoStream =
      BehaviorSubject<BillingInfo?>();

  Future getSelectedAccount() async {
    SharedPreferences? prefs = await SharedPreferences.getInstance();
    int? accountId = prefs.getInt(StorageKeys.CURRENT_ACCOUNT_ID);

    if (accountId != null) {
      _accounts.forEach((Account? _account) {
        if (_account?.id == accountId && _account?.id != null) {
          _selectedAccount = _account;
          getAccountBilling();
          selectedAccountId = _account?.id as int?;
          prefs.setInt(StorageKeys.CURRENT_ACCOUNT_ID, _account?.id as int);
          SecureStorage().write(
            StorageKeys.CURRENT_ACCOUNT_ID,
            _account!.id.toString(),
          );

          if (_account.workspaces.isNotEmpty) {
            prefs.setInt(StorageKeys.CURRENT_WORKSPACE_ID,
                _account.workspaces.first.id as int);
            SecureStorage().write(
              StorageKeys.CURRENT_WORKSPACE_ID,
              _account.workspaces.first.id.toString(),
            );
          }
        }
      });
    }
  }

  Future<List<Account?>?> getAccounts({
    bool firstAddAnEmptyStream = true,
  }) async {
    Completer<List<Account?>?> accountsCompleter = Completer<List<Account?>?>();

    // If adding empty stream is enable.
    if (firstAddAnEmptyStream) {
      // Add empty stream.
      accountsStream.sink.add(null);
    }
    // Get accounts list.
    UsersResponse<List?> response = await _boldCastAPI.accounts.getAccounts();

    // If response data is not null.
    if (response.response != null) {
      // Parse data to Account model.
      List<Account> accountsList =
          List.generate(response.response!.length, (int index) {
        return Account.fromMap(response.response![index]);
      });
      receivedAccountsStream.sink.add(accountsList);
      if (accountsList.isEmpty) {
        Navigator.of(AppKeys.navigatorKey.currentState!.overlay!.context)
            .pushNamedAndRemoveUntil(AppRoutes.accountSetup, (_) => false);
      }

      List<Account?> _sortedaccounts = [];
      Account? _selected;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? accountID = prefs.getInt(StorageKeys.CURRENT_ACCOUNT_ID);
      int? workspaceID = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
      bool accountIdNotFound = true;
      bool workspaceIdNotFound = true;

      if (accountID != null) {
        for (var _account in accountsList) {
          if (_account.id == accountID) {
            accountIdNotFound = false;
            accountID = _account.id as int?;
            selectedAccountId = _account.id as int?;
            break;
          }
        }
      }
      if (workspaceID != null) {
        List<Location?> _allWorkspaces = [];
        if (accountsList.isNotEmpty) {
          for (var _account in accountsList) {
            _allWorkspaces.addAll(_account.workspaces);
          }
        }

        for (Location? _workspace in _allWorkspaces) {
          if (_workspace?.id == workspaceID) {
            workspaceIdNotFound = false;
            break;
          }
        }
      }

      if (accountIdNotFound) {
        if (accountsList.isNotEmpty && accountsList.first.id != null) {
          prefs.setInt(
              StorageKeys.CURRENT_ACCOUNT_ID, accountsList.first.id as int);
          SecureStorage().write(
              StorageKeys.CURRENT_ACCOUNT_ID, accountsList.first.id.toString());
          accountID = accountsList.first.id as int?;
          selectedAccountId = accountsList.first.id as int?;
        }
        if (accountsList.isNotEmpty &&
            accountsList.first.workspaces.first.id != null) {
          prefs.setInt(StorageKeys.CURRENT_WORKSPACE_ID,
              accountsList.first.workspaces.first.id as int);

          SecureStorage().write(StorageKeys.CURRENT_WORKSPACE_ID,
              accountsList.first.workspaces.first.id.toString());
        }
      } else if (workspaceIdNotFound) {
        for (var item in accountsList) {
          if (item.id == accountID) {
            prefs.setInt(StorageKeys.CURRENT_WORKSPACE_ID,
                item.workspaces.first.id as int);

            SecureStorage().write(StorageKeys.CURRENT_WORKSPACE_ID,
                item.workspaces.first.id.toString());
          }
        }
      }

      for (var index = 0; index < accountsList.length; index++) {
        if (accountsList[index].id == accountID) {
          _selected = accountsList[index];
          _selectedAccount = accountsList[index];
          getAccountBilling();
          selectedAccountId = accountsList[index].id as int?;
        } else {
          _sortedaccounts.add(accountsList[index]);
        }
      }
      _sortedaccounts.insert(0, _selected);

      // Accounts list add to stream.
      accountsStream.sink.add(_sortedaccounts);
      accountsCompleter.complete(_sortedaccounts);
    }
    // If response have an error.
    else if (response.error?.message?.isNotEmpty ?? false) {
      if (response.error?.code == '401') {
        accountsCompleter.complete(null);
      } else {
        accountsCompleter.complete([]);
      }
      // Show message.
      Dialogs().showMessage(
          title: response.error!.message,
          close: () {
            if (response.error?.code == '401') {
              Future.delayed(Duration(milliseconds: 500), () async {
                Navigator.of(GlobalContext.context)
                    .pushNamedAndRemoveUntil(AppRoutes.auth, (route) => false);
                AppModel().auth.logout();
              });
            }
          });
    }

    return accountsCompleter.future;
  }

  Future<List<UserBasicWithGroup?>> getAccountUsers({
    required num? id,
  }) async {
    List<UserBasicWithGroup?>? _users = [];
    // Get accounts list.
    UsersResponse<List> response =
        await _boldCastAPI.accounts.getAccountUsers(id: id);

    // If response data is not null.
    if (response.response != null) {
      // Parse data to Account model.
      _users = List.generate(response.response!.length, (int index) {
        return UserBasicWithGroup.fromMap(response.response![index]);
      });
    }
    // If response have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return _users;
  }

  Future<BillingInfo?> getAccountBilling({int? accountId}) async {
    BillingInfo? info;

    accountId ??= _selectedAccount?.id as int?;

    if (accountId == null) return info;

    // Get accounts list.
    UsersResponse<Map> response =
        await _boldCastAPI.accounts.getBillingInfo(accountId: accountId);

    // If response data is not null.
    if (response.response != null) {
      // Parse data to Billing Info model.
      info = BillingInfo.fromMap(response.response as Map<String, dynamic>);

      billingInfoStream.sink.add(info);
    }
    // If response have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return info;
  }

  Future<Account?> getAccountWithId({required num accountId}) async {
    // Account object.
    Account? account;

    // Get account.
    UsersResponse<Map> response =
        await _boldCastAPI.accounts.getAccountWithId(id: accountId);

    // If response is not null.
    if (response.response != null) {
      // Get account.
      account = Account.fromMap(response.response as Map<String, dynamic>);
    }
    // If response have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return account;
  }

  Future<Account> updateAccount({
    required Account account,
    required Map<String, String> data,
  }) async {
    // Update workspace.
    UsersResponse<Map> response = await _boldCastAPI.accounts.updateAccount(
      data: data,
      accountId: account.id,
    );

    // If workspace is exists.
    if (response.response != null) {
      // Convert data.
      account = Account.fromMap(response.response as Map<String, dynamic>);
      await getAccounts();
    }
    // Check error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return account;
  }

  Future updateAccountLogo({
    required Account? account,
    required File? file,
  }) async {
    if (file == null) {
      return;
    }

    // Update workspace.
    UsersResponse<bool> response =
        await _boldCastAPI.accounts.updateAccountLogo(
      file: file,
      accountId: account!.id,
    );

    DefaultCacheManager().removeFile(
        '${BoldcastUrls().accountsUrl}${account.id}${BoldcastUrls().logo}');

    // Check error.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return;
  }
}
