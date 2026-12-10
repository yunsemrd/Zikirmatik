package com.yunsemrd.zikirmatik

import android.Manifest
import android.annotation.SuppressLint
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val konumKanali = "zikirmatik/konum"
    private val guncellemeKanali = "zikirmatik/guncelleme"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Google Play Services gerektirmeyen konum kanalı (GPS + ağ).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            konumKanali,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "servisEtkin" -> result.success(konumServisiEtkinMi())
                "sonKonum" -> result.success(sonBilinenKonum())
                "guncelKonum" -> guncelKonum(result)
                else -> result.notImplemented()
            }
        }

        // F-Droid derlemesinde uygulama içi güncelleyici hiç kaydedilmez.
        if (BuildConfig.FLAVOR != "fdroid") {
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                guncellemeKanali,
            ).setMethodCallHandler { call, result ->
                when (call.method) {
                    "apkKur" -> {
                        val yol = call.argument<String>("yol")
                        if (yol.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            result.success(apkKur(File(yol)))
                        } catch (hata: Exception) {
                            result.error("apk_kurulamadi", hata.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
        }
    }

    private val konumYoneticisi: LocationManager
        get() = getSystemService(LOCATION_SERVICE) as LocationManager

    private fun konumServisiEtkinMi(): Boolean {
        return try {
            val yonetici = konumYoneticisi
            yonetici.isProviderEnabled(LocationManager.GPS_PROVIDER) ||
                yonetici.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
        } catch (_: Exception) {
            false
        }
    }

    private fun konumIzniVarMi(): Boolean {
        val ince = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED
        val kaba = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED
        return ince || kaba
    }

    @SuppressLint("MissingPermission")
    private fun sonBilinenKonum(): Map<String, Any>? {
        if (!konumIzniVarMi()) return null

        val yonetici = konumYoneticisi
        var enIyi: Location? = null

        for (saglayici in listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
            LocationManager.PASSIVE_PROVIDER,
        )) {
            val konum = try {
                yonetici.getLastKnownLocation(saglayici)
            } catch (_: Exception) {
                null
            } ?: continue

            val mevcut = enIyi
            if (mevcut == null || konum.time > mevcut.time) {
                enIyi = konum
            }
        }

        return enIyi?.konumaCevir()
    }

    @SuppressLint("MissingPermission")
    private fun guncelKonum(result: MethodChannel.Result) {
        if (!konumIzniVarMi()) {
            result.error("konum_izni_yok", "Konum izni verilmedi.", null)
            return
        }

        val yonetici = konumYoneticisi
        val saglayicilar = mutableListOf<String>()

        try {
            if (yonetici.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                saglayicilar.add(LocationManager.GPS_PROVIDER)
            }
            if (yonetici.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                saglayicilar.add(LocationManager.NETWORK_PROVIDER)
            }
        } catch (_: Exception) {
            // Sağlayıcı sorgulanamıyorsa aşağıdaki boş liste kontrolü devreye girer.
        }

        if (saglayicilar.isEmpty()) {
            // Sağlayıcılar kapalıysa son bilinen konum varsa onu kullan.
            result.success(sonBilinenKonum())
            return
        }

        val anaThread = Looper.getMainLooper()
        val handler = Handler(anaThread)
        var bitti = false

        val dinleyici = object : LocationListener {
            override fun onLocationChanged(konum: Location) {
                if (bitti) return
                bitti = true
                yonetici.removeUpdates(this)
                handler.removeCallbacksAndMessages(null)
                result.success(konum.konumaCevir())
            }

            override fun onProviderEnabled(saglayici: String) {}

            override fun onProviderDisabled(saglayici: String) {}

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(
                saglayici: String?,
                durum: Int,
                ekstra: Bundle?,
            ) {}
        }

        try {
            for (saglayici in saglayicilar) {
                yonetici.requestLocationUpdates(
                    saglayici,
                    0L,
                    0f,
                    dinleyici,
                    anaThread,
                )
            }
        } catch (_: Exception) {
            if (!bitti) {
                bitti = true
                yonetici.removeUpdates(dinleyici)
                result.success(sonBilinenKonum())
            }
            return
        }

        handler.postDelayed({
            if (bitti) return@postDelayed
            bitti = true
            yonetici.removeUpdates(dinleyici)
            // 12 saniyede taze ölçüm gelmediyse son bilinen konuma düş.
            result.success(sonBilinenKonum())
        }, KONUM_ZAMAN_ASIMI_MS)
    }

    private fun Location.konumaCevir(): Map<String, Any> = mapOf(
        "lat" to latitude,
        "lon" to longitude,
        "dogruluk" to accuracy.toDouble(),
        "zaman" to time,
        "saglayici" to (provider ?: ""),
    )

    private fun apkKur(dosya: File): Boolean {
        if (!dosya.exists()) return false

        if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            val ayar = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName"),
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(ayar)
            return false
        }

        val uri = FileProvider.getUriForFile(
            this,
            "$packageName.fileprovider",
            dosya,
        )
        val kurulum = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(kurulum)
        return true
    }

    private companion object {
        const val KONUM_ZAMAN_ASIMI_MS = 12_000L
    }
}
