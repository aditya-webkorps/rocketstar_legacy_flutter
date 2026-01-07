package com.filestack_flutter.filestack_flutter;

import java.util.*;
import io.flutter.plugin.common.*;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;

import android.app.Activity;
import androidx.appcompat.app.AppCompatActivity;
import androidx.localbroadcastmanager.content.LocalBroadcastManager;

import android.content.Intent;
import android.content.IntentFilter;
import io.flutter.plugin.common.PluginRegistry;

// Filestack imports - commented out until library is available
// import com.filestack.Config;
// import com.filestack.FileLink;
// import com.filestack.android.FsConstants;
// import com.filestack.android.FilestackPicker.Builder;
// import com.filestack.android.FilestackPicker;
// import com.filestack.android.FsActivity;
// import com.filestack.android.Selection;
// import com.filestack.android.Theme;
// import com.filestack.android.internal.Util;


public class FilestackFlutterPlugin implements MethodCallHandler, FlutterPlugin, ActivityAware {
  private MethodChannel channel;
  private FilestackActivity filestackActivity;
  private LocalBroadcastManager localBroadcastManager;
  private Activity activity;
  private UploadStatusReceiver receiver;

  // Legacy registration removed - using new embedding API only

  // New embedding API
  @Override
  public void onAttachedToEngine(FlutterPluginBinding binding) {
    channel = new MethodChannel(binding.getBinaryMessenger(), "filestack_flutter");
    channel.setMethodCallHandler(this);
  }

  @Override
  public void onDetachedFromEngine(FlutterPluginBinding binding) {
    channel.setMethodCallHandler(null);
    channel = null;
  }

  @Override
  public void onAttachedToActivity(ActivityPluginBinding binding) {
    activity = binding.getActivity();
    filestackActivity = new FilestackActivity(activity);
    localBroadcastManager = LocalBroadcastManager.getInstance(activity);
  }

  @Override
  public void onDetachedFromActivityForConfigChanges() {
    onDetachedFromActivity();
  }

  @Override
  public void onReattachedToActivityForConfigChanges(ActivityPluginBinding binding) {
    onAttachedToActivity(binding);
  }

  @Override
  public void onDetachedFromActivity() {
    if (receiver != null && localBroadcastManager != null) {
      localBroadcastManager.unregisterReceiver(receiver);
      receiver = null;
    }
    activity = null;
    filestackActivity = null;
    localBroadcastManager = null;
  }

  @Override
  public void onMethodCall(MethodCall call, Result result) {
    if (call.method.equals("launchFilestack")) {
        if (filestackActivity == null || localBroadcastManager == null) {
          result.error("NOT_INITIALIZED", "Filestack plugin not properly initialized", null);
          return;
        }

        if(receiver != null){
          localBroadcastManager.unregisterReceiver(receiver);
        }
       
        HashMap<String, String> map = (HashMap<String, String>)call.arguments;
        filestackActivity.openPicker(call, result, map);
        receiver = new  UploadStatusReceiver(result, channel);
        // Filestack functionality temporarily disabled
        // TODO: Re-enable when filestack-android library is added
        // IntentFilter intentFilter = new IntentFilter(FsConstants.BROADCAST_UPLOAD);
        // localBroadcastManager.registerReceiver(receiver, intentFilter);
    }  else {
      result.notImplemented();
    }
  }
}
