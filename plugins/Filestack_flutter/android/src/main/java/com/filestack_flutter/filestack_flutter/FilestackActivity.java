
package com.filestack_flutter.filestack_flutter;

import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;
import io.flutter.plugin.common.BasicMessageChannel;

// import io.flutter.plugin.common.PluginRegistry.Registrar; // Deprecated, not needed for v2 embedding
import java.util.HashMap;
import java.util.Map;
import android.app.Activity;
import android.net.Uri;
import android.provider.ContactsContract;
import androidx.appcompat.app.AppCompatActivity;
import androidx.localbroadcastmanager.content.LocalBroadcastManager;
import androidx.core.content.ContextCompat;

import android.content.Context;
import android.os.Bundle;
import android.content.Intent;
import android.content.IntentFilter;
import java.util.*;

// Filestack imports - commented out until library is available
// import com.filestack.Config;
// import com.filestack.FileLink;
// import com.filestack.Policy;
// import com.filestack.Sources;
// import com.filestack.StorageOptions;
// import com.filestack.android.FsConstants;
// import com.filestack.android.FilestackPicker.Builder;
// import com.filestack.android.FilestackPicker;
// import com.filestack.android.FsActivity;
// import com.filestack.android.Selection;
// import com.filestack.android.Theme;
// import com.filestack.android.internal.Util;


public class FilestackActivity extends AppCompatActivity {
    public Activity activity;
    public Intent intent;

    public FilestackActivity(Activity activity) {
        this.activity = activity;
    }

    public void openPicker(MethodCall call, MethodChannel.Result result, HashMap<String, String> map) {
        // Filestack functionality temporarily disabled - library not available
        // TODO: Re-enable when filestack-android library is added
        result.error("FILESTACK_NOT_AVAILABLE", "Filestack Android SDK is not currently available. Please add the library manually.", null);
        
        /* Original code - uncomment when library is available
        List<String> mimeTypes = Arrays.asList("image/*", "video/*", "application/vnd.openxmlformats-officedocument.presentationml.presentation", "application/vnd.ms-powerpoint", "application/pdf");
        List<String> sources = Arrays.asList(
                Sources.DEVICE,
                Sources.CAMERA,
                Sources.FACEBOOK,
                Sources.INSTAGRAM,
                Sources.GOOGLE_DRIVE,
                Sources.DROPBOX,
                Sources.GOOGLE_PHOTOS,
                Sources.ONEDRIVE,
                Sources.AMAZON_DRIVE);

        String apiKey = String.format(
                        getResourceFromContext(activity, "com_filestack_api_key"));
        String encodedPolicy = map.get("policy");
        String signature = map.get("signature");
        String path = map.get("path");


        Config config = new Config(apiKey, encodedPolicy, signature);

        StorageOptions options = new StorageOptions.Builder()
                .location("S3")
                .container("usa-digital-signage-uploads")
                .path(path)
                .region("us-east-1")
                .build();

        FilestackPicker picker = new FilestackPicker.Builder()
                .config(config)
                .sources(sources)
                .storageOptions(options)
                .autoUploadEnabled(true)
                .mimeTypes(mimeTypes)
                .multipleFilesSelectionEnabled(true)
                .build();

        picker.launch(activity);
        */
    }
    
    private static String getResourceFromContext(Context context,String resName) {
        final int stringRes = context.getResources().getIdentifier(
                resName, "string", context.getPackageName());
        if (stringRes == 0) {
            throw new IllegalArgumentException(String.format(
                    "The 'R.string.%s' value it's not defined in your project's resources file.",
                    resName));
        }
        return context.getString(stringRes);
    }
}
