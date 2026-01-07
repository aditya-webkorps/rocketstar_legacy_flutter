import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/base/enums.dart';
import 'package:flutter/material.dart';

import 'package:path/path.dart';
import 'package:dio/dio.dart';

import 'package:boldcast_v3/api/headers.dart';

/// Provides methods to get the web based images.
///
/// Use `imageProvider` method to get the image from network.
///
/// Use `downloadImage` method to download the image to app's
///  documents directory.
class AppImages {
  // Stores the path for cached images
  static late String _cachePath;

  static late Dio dio;

  /// Sets the images cache path
  static set cachePath(String path) {
    dio = Dio();
    _cachePath = path;
  }

  /// Static method, which returns `NetworkImage` when
  ///  the image is not exists on cache directory and
  ///  `FileImage` when image is already cached.
  /// If the image is not exists, the function will
  ///  return the `NetworkImage` instance and start
  ///  downloading the image in background.
  static slideImageProvider(String? url) async {
    if (url == null || url.isEmpty) {
      return null;
    }

    ImageProvider image = AssetImage(boldcastLargeLogo);

    try {
      dio = Dio();
      Response response = await dio.get(
        url,
      );
      if (response.statusCode == HttpStatus.ok) {
        image = NetworkImage(
          url,
          headers: {'Authorization': ApiHeaders.authorization},
        );
      }
    } catch (e) {}

    return image;
  }

  /// Funtion does network request and saves the `response.bodyBytes`
  ///  into given `File` object.
  static Future<void> downloadImage(String? url, [File? imageFile]) async {
    // Check if the URL is empty
    if (url == null || url.isEmpty) {
      debugPrint('No URL specified.');
      return;
    }

    // Get the image body by GET request
    Response? response = await dio.get(
      url,
      options: Options(responseType: ResponseType.bytes),
    );

    // Check the response and response status
    if (response.statusCode == HttpStatus.ok) {
      File imageFile = _imageFileFromURL(url);

      // Write to local file
      imageFile.writeAsBytesSync(response.data);
    } else {
      debugPrint('Server responde with null body. URL = $url');
    }
  }

  /// Parses the `URL` and creates `File` object in image cache directory.
  static File _imageFileFromURL(String url) {
    // Get the file name
    String filename = url.split('/').last;

    // Create path string for cached image
    String cachedImagePath = join(_cachePath, filename);

    // Create File object
    File imageFile = File(cachedImagePath);

    return imageFile;
  }

  // Icons
  static const String boldcastLogoBlack = 'assets/icons/boldcastLogoBlack.png';
  static const String boldcastLogoWhite = 'assets/icons/boldcastLogoWhite.png';
  static const String logout = 'assets/icons/logout.png';
  static const String addGradient = 'assets/icons/gradient_add.png';
  static const String emptyCheckbox = 'assets/icons/empty_chechbox.png';
  static const String supportQuestion = 'assets/icons/support_question.png';
  static const String upload = 'assets/icons/upload.png';
  static const String folder = 'assets/icons/folder.png';
  static const String folderContent = 'assets/icons/folder_content.svg';
  static const String htmlContent = 'assets/icons/html_content.png';
  static const String file = 'assets/icons/file.png';
  static const String mov = 'assets/icons/mov.png';
  static const String mp4 = 'assets/icons/mp4.png';
  static const String pdf = 'assets/icons/pdf.png';
  static const String ppt = 'assets/icons/ppt.png';
  static const String pptx = 'assets/icons/pptx.png';
  static const String docx = 'assets/icons/doc.png';
  static const String delete = 'assets/icons/delete.png';
  static const String download = 'assets/icons/download.png';
  static const String collapse = 'assets/icons/collapse.png';
  static const String expand = 'assets/icons/expand.png';
  static const String devices = 'assets/icons/devices.png';
  static const String assignASchedule = 'assets/icons/assign_a_schedule.png';
  static const String createSchedule = 'assets/icons/create_schedule.png';
  static const String canva = 'assets/icons/canva.png';
  static const String playButton = 'assets/icons/play_button.png';
  static const String stopButton = 'assets/icons/stop_button.png';
  static const String tv = 'assets/icons/tv.png';
  static const String vertical = 'assets/icons/vertical.png';
  static const String horizontal = 'assets/icons/horizontal.png';
  static const String verticalBottomLeft =
      'assets/icons/verticalBottomLeft.png';
  static const String verticalBottomRight =
      'assets/icons/verticalBottomRight.png';
  static const String rocket = 'assets/icons/rocket.png';
  static const String deleteLight = 'assets/icons/delete_light.png';
  static const String settings = 'assets/icons/settings.png';
  static const String stopDevices = 'assets/icons/stop_devices.png';
  static const String qr = 'assets/icons/qr.png';
  static const String redirect = 'assets/icons/redirect.png';
  static const String virtualDevice = 'assets/icons/virtual_device.png';
  static const String info = 'assets/icons/info.png';
  static const String newFeatures = 'assets/icons/newFeatures.png';
  static const String urgent = 'assets/icons/urgent.png';
  static const String maintenance = 'assets/icons/maintenance.png';
  static const String tag = 'assets/icons/tag.png';
  static const String boldcastTV = 'assets/images/boldcast_TV.png';
  static const String stop = 'assets/icons/stop.png';
  static const String workspace = 'assets/icons/workspace.png';
  static const String logo = 'assets/icons/logo.png';
  static const String workspaceSettings = 'assets/icons/workspace_settings.png';
  static const String message = 'assets/icons/message.png';
  static const String recipients = 'assets/icons/recipients.png';
  static const String starUsers = 'assets/icons/star_users.png';
  static const String stream = 'assets/icons/stream.png';
  static const String videoRecord = 'assets/icons/video_record.png';
  static const String loginBg = 'assets/images/login_bg.png';
  static const String send = 'assets/icons/send.png';
  static const String boldcastLargeLogo =
      'assets/images/boldcast_large_logo.png';
  static const String virtualPlayer = 'assets/icons/virtual_player.png';
  static const String webPlayer = 'assets/icons/web_player.png';
  static const String physicalPlayer = 'assets/icons/physical_player.png';
  static const String mapMarker = 'assets/icons/map_marker.png';
  static const String pro = 'assets/icons/pro.png';
  static const String beta = 'assets/icons/beta.png';
  static const String logoutWhite = 'assets/icons/logout_white.png';

  /// Integrations
  static const String tableau = 'assets/icons/integrations/tableau.png';
  static const String grafana = 'assets/icons/integrations/grafana.png';
  static const String ssrs = 'assets/icons/integrations/ssrs.png';
  static const String aws = 'assets/icons/integrations/aws.png';
  static const String googleMaps = 'assets/icons/integrations/google_maps.png';
  static const String securedWebsite =
      'assets/icons/integrations/secured_website.png';
  static const String salesforce = 'assets/icons/integrations/salesforce.png';
  static const String googleWithBackground = 'assets/social/google.png';
  static const String apple = 'assets/social/apple.png';
  static const String microsoft = 'assets/social/microsoft.png';
  static const String twitter = 'assets/social/twitter.png';
  static const String trello = 'assets/icons/integrations/trello.png';
  static const String powerbi = 'assets/icons/integrations/powerbi.png';
  static const String asana = 'assets/icons/integrations/asana.png';
  static const String atlassian = 'assets/icons/integrations/atlassian.jpeg';
  static const String slack = 'assets/icons/integrations/slack.png';
  static const String microsoftTeams = 'assets/icons/integrations/teams.png';
  static const String facebook = 'assets/icons/integrations/facebook.png';
  static const String instagram = 'assets/icons/integrations/instagram.png';
  static const String google = 'assets/icons/integrations/google.png';
  static const String github = 'assets/icons/integrations/github.png';
}
