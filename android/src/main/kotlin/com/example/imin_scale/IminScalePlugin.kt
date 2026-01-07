package com.example.imin_scale

import android.os.Handler
import android.os.Looper
import android.util.Log
import com.imin.scalelibrary.ScaleManager
import com.imin.scalelibrary.ScaleResult
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result


/** IminScalePlugin */
class IminScalePlugin :
    FlutterPlugin,
    MethodCallHandler {
    // The MethodChannel that will the communication between Flutter and native Android
    //
    // This local reference serves to register the plugin with the Flutter Engine and unregister it
    // when the Flutter Engine is detached from the Activity
    private val mainHandler = Handler(Looper.getMainLooper())
    private lateinit var channel: MethodChannel
    private var serviceMethodChannel: MethodChannel? = null
    private var resultMethodChannel: MethodChannel? = null
    private var serviceConnected: Boolean = false
    private var context: android.content.Context? = null
    private var scaleManager: ScaleManager? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "imin_scale")
        serviceMethodChannel =
            MethodChannel(flutterPluginBinding.binaryMessenger, "imin_scale_service")
        resultMethodChannel =
            MethodChannel(flutterPluginBinding.binaryMessenger, "imin_scale_result")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(
        call: MethodCall,
        result: Result
    ) {
        if (scaleManager == null && context != null) {
            scaleManager = ScaleManager.getInstance(context)
        }

        when (call.method) {
            "getPlatformVersion" -> {
                result.success("Android ${android.os.Build.VERSION.RELEASE}")
            }

            "connectService" -> {
                if (scaleManager != null && !serviceConnected) {
                    scaleManager!!.connectService(object : ScaleManager.ScaleServiceConnection {
                        override fun onServiceConnected() {
                            serviceConnected = true
                            serviceMethodChannel?.invokeMethod("onServiceConnected", null)
                        }

                        override fun onServiceDisconnect() {
                            serviceConnected = false
                            serviceMethodChannel?.invokeMethod("onServiceDisconnect", null)
                        }
                    })
                    result.success(true)
                } else if (serviceConnected) {
                    result.success(true)
                } else {
                    result.success(false)
                }
            }


            "getData" -> {
                if (scaleManager != null && serviceConnected) {
                    scaleManager!!.getData(object : ScaleResult() {
                        override fun getResult(net: Int, tare: Int, isStable: Boolean) {
                            val resultMap: HashMap<String, Any> = HashMap()
                            resultMap["net"] = net
                            resultMap["tare"] = tare
                            resultMap["isStable"] = isStable
                            mainHandler.post {
                                resultMethodChannel?.invokeMethod("getResult", resultMap)
                            }
                        }

                        override fun getStatus(
                            isLightWeight: Boolean,
                            overload: Boolean,
                            clearZeroErr: Boolean,
                            calibrationErr: Boolean
                        ) {
                            val statusMap: HashMap<String, Boolean?> = HashMap()
                            statusMap["isLightWeight"] = isLightWeight
                            statusMap["overload"] = overload
                            statusMap["clearZeroErr"] = clearZeroErr
                            statusMap["calibrationErr"] = calibrationErr
                            mainHandler.post {
                                resultMethodChannel?.invokeMethod("getStatus", statusMap)
                            }
                        }

                        override fun getPrice(
                            net: Int,
                            tare: Int,
                            unit: Int,
                            unitPrice: String?,
                            totalPrice: String?,
                            isStable: Boolean,
                            isLightWeight: Boolean
                        ) {
                            val priceMap: HashMap<String, Any> = HashMap()
                            priceMap["net"] = net
                            priceMap["tare"] = tare
                            priceMap["unit"] = unit
                            priceMap["unitPrice"] = unitPrice ?: ""
                            priceMap["totalPrice"] = totalPrice ?: ""
                            priceMap["isStable"] = isStable
                            priceMap["isLightWeight"] = isLightWeight
                            mainHandler.post {
                                resultMethodChannel?.invokeMethod("getPrice", priceMap)
                            }
                        }
                    })
                    result.success(true)
                } else {
                    result.success(false)
                }
            }

            "disconnectService" -> {
                if (scaleManager != null) {
                    try {
                        scaleManager!!.cancelGetData()
                    } catch (e: Throwable) {
                        Log.e("ScaleManager", "cancelGetData: failed ${e.message}")
                    }
                    try {
                        scaleManager!!.disconnectService()
                        result.success(true)
                    } catch (e: Throwable) {
                        Log.e("ScaleManager", "disconnectService: failed")
                        result.success(false)
                    }
                } else {
                    result.success(false)
                }
            }

            "cancelGetData" -> {
                if (scaleManager != null) {
                    try {
                        scaleManager!!.cancelGetData()
                        result.success(true)
                    } catch (e: Throwable) {
                        Log.e("ScaleManager", "cancelGetData: failed ${e.message}")
                        result.success(false)
                    }
                } else {
                    result.success(false)
                }
            }

            else -> {
                result.notImplemented()
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        context = null
        scaleManager = null
    }
}
