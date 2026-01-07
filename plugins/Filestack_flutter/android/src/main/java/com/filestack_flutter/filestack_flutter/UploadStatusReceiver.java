package com.filestack_flutter.filestack_flutter;

import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import java.util.HashMap;
import java.util.Map;

// Filestack imports - commented out until library is available
// import com.filestack.FileLink;
// import com.filestack.android.FsConstants;
// import com.filestack.android.Selection;
// import com.filestack.Config;

import java.util.Locale;

public class UploadStatusReceiver extends BroadcastReceiver  {
    private Result result;
    private MethodChannel channel;

    public UploadStatusReceiver(Result result, MethodChannel channel) {
        this.result = result;
        this.channel = channel;
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        // Filestack functionality temporarily disabled - library not available
        // TODO: Re-enable when filestack-android library is added
        
        /* Original code - uncomment when library is available
        String status = intent.getStringExtra(FsConstants.EXTRA_STATUS);
        Selection selection = intent.getParcelableExtra(FsConstants.EXTRA_SELECTION);
        FileLink fileLink = (FileLink) intent.getSerializableExtra(FsConstants.EXTRA_FILE_LINK);
        String handle = fileLink != null ? fileLink.getHandle() : "n/a";
        Config config = fileLink.getConfig();
        System.out.println("-------- UploadStatusReceiver ------ onReceive ---");
        System.out.println( status);
        System.out.println( selection.getName());
        System.out.println( selection.getPath());
        System.out.println( selection.getUri());
        System.out.println( selection.getSize());
        System.out.println( selection.getMimeType());
        System.out.println( selection.getProvider());
        System.out.println( fileLink);
        System.out.println( handle);
        
        System.out.println("______ return url _____");
        System.out.println(config.getReturnUrl());
        System.out.println("-------- UploadStatusReceiver ------ onReceive --- END ---");


        HashMap<String, String> data = new HashMap<String, String>();


        data.put("name", selection.getName());
        data.put("path", selection.getPath());
        // data.put("uri", selection.getUri());
        // data.put("size", selection.getSize());
        data.put("mimeType", selection.getMimeType());
        data.put("provider", selection.getProvider());
        data.put("handle", handle);

        channel.invokeMethod("uploadStatusReceiver", data);
        */
    }
}
