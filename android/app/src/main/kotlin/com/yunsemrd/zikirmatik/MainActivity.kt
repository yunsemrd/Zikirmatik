package com.yunsemrd.zikirmatik

import android.Manifest
import android.annotation.SuppressLint
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val konumKanali = "zikirmatik/konum"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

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
    }

    private val aktifKonumTemizlikleri = mutableSetOf<() -> Unit>()

    override fun onDestroy() {
        for (temizlik in aktifKonumTemizlikleri.toList()) {
            temizlik()
        }
        aktifKonumTemizlikleri.clear()
        super.onDestroy()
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

    private fun inceKonumIzniVarMi(): Boolean =
        ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED

    private fun konumIzniVarMi(): Boolean {
        val kaba = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED
        return inceKonumIzniVarMi() || kaba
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

        if (inceKonumIzniVarMi()) {
            try {
                if (yonetici.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                    saglayicilar.add(LocationManager.GPS_PROVIDER)
                }
            } catch (_: Exception) {
            }
        }
        try {
            if (yonetici.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                saglayicilar.add(LocationManager.NETWORK_PROVIDER)
            }
        } catch (_: Exception) {
        }

        if (saglayicilar.isEmpty()) {
            result.success(sonBilinenKonum())
            return
        }

        val anaThread = Looper.getMainLooper()
        val handler = Handler(anaThread)
        var bitti = false
        var temizlik: (() -> Unit)? = null

        val dinleyici = object : LocationListener {
            override fun onLocationChanged(konum: Location) {
                if (bitti) return
                bitti = true
                temizlik?.let { aktifKonumTemizlikleri.remove(it) }
                try {
                    yonetici.removeUpdates(this)
                } catch (_: Exception) {
                }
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

        val iptalEt: () -> Unit = {
            bitti = true
            handler.removeCallbacksAndMessages(null)
            try {
                yonetici.removeUpdates(dinleyici)
            } catch (_: Exception) {
            }
        }
        temizlik = iptalEt

        var kayitliSaglayiciVar = false
        for (saglayici in saglayicilar) {
            try {
                yonetici.requestLocationUpdates(
                    saglayici,
                    0L,
                    0f,
                    dinleyici,
                    anaThread,
                )
                kayitliSaglayiciVar = true
            } catch (_: Exception) {
            }
        }

        if (!kayitliSaglayiciVar) {
            if (!bitti) {
                bitti = true
                try {
                    yonetici.removeUpdates(dinleyici)
                } catch (_: Exception) {
                }
                result.success(sonBilinenKonum())
            }
            return
        }

        if (bitti) return
        aktifKonumTemizlikleri.add(iptalEt)

        handler.postDelayed({
            if (bitti) return@postDelayed
            bitti = true
            aktifKonumTemizlikleri.remove(iptalEt)
            try {
                yonetici.removeUpdates(dinleyici)
            } catch (_: Exception) {
            }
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

    private companion object {
        const val KONUM_ZAMAN_ASIMI_MS = 12_000L
    }
}
