package com.djgeo.majascan.g_scanner

import android.content.Context
import android.graphics.Rect
import android.view.ViewGroup
import com.google.zxing.Result
import com.journeyapps.barcodescanner.BarcodeCallback
import com.journeyapps.barcodescanner.BarcodeResult
import com.journeyapps.barcodescanner.DecoratedBarcodeView

/**
 * Updated to use com.journeyapps:zxing-android-embedded instead of me.dm7.barcodescanner.zxing
 */
class ScanInteractorImpl(private val mCallback: ScanCallbackInterface?) : ScanInteractor {

    private var mBarcodeView: DecoratedBarcodeView? = null

    interface ScanCallbackInterface {
        fun receiveResult(result: String)
    }

    override fun initScan(previewContainer: ViewGroup) {
        mBarcodeView = DecoratedBarcodeView(previewContainer.context)
        mBarcodeView?.decodeContinuous(object : BarcodeCallback {
            override fun barcodeResult(result: BarcodeResult?) {
                result?.text?.let {
                    mCallback?.receiveResult(it)
                }
            }

            override fun possibleResultPoints(resultPoints: MutableList<com.google.zxing.ResultPoint>?) {
                // Optional: handle possible result points
            }
        })
        previewContainer.addView(mBarcodeView)
    }

    override fun startPreview() {
        mBarcodeView?.resume()
    }

    override fun stopPreview() {
        mBarcodeView?.pause()
    }

    override fun openFlash() {
        mBarcodeView?.setTorchOn()
    }

    override fun closeFlash() {
        mBarcodeView?.setTorchOff()
    }
}
