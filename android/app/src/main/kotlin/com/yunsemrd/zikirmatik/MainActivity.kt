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
                "konumIptal" -> {
                    aktifKonumIslemleriniIptalEt(true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private val aktifKonumTemizlikleri = mutableSetOf<(Boolean) -> Unit>()

    private fun aktifKonumIslemleriniIptalEt(iptalYanitiVer: Boolean) {
        for (temizlik in aktifKonumTemizlikleri.toList()) {
            temizlik(iptalYanitiVer)
        }
        aktifKonumTemizlikleri.clear()
    }

    override fun onDestroy() {
        aktifKonumIslemleriniIptalEt(false)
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

    private fun koordinatGecerliMi(konum: Location): Boolean =
        konum.latitude.isFinite() &&
            konum.longitude.isFinite() &&
            konum.latitude in -90.0..90.0 &&
            konum.longitude in -180.0..180.0

    private fun dogrulukYeterliMi(konum: Location, maksDogrulukM: Float): Boolean {
        if (!konum.hasAccuracy()) return true
        return konum.accuracy.isFinite() &&
            konum.accuracy >= 0f &&
            konum.accuracy <= maksDogrulukM
    }

    private fun konumTazeMi(konum: Location, simdiMs: Long): Boolean {
        if (konum.time <= 0L) return false
        val yasMs = simdiMs - konum.time
        return yasMs >= -SON_KONUM_GELECEK_TOLERANS_MS && yasMs <= SON_KONUM_MAKS_YAS_MS
    }

    private fun konumTazeVeYeterliMi(konum: Location, simdiMs: Long): Boolean =
        koordinatGecerliMi(konum) &&
            konumTazeMi(konum, simdiMs) &&
            dogrulukYeterliMi(konum, SON_KONUM_MAKS_DOGRULUK_M)

    private fun konumDahaIyiMi(aday: Location, mevcut: Location): Boolean {
        val zamanFarkiMs = aday.time - mevcut.time
        if (zamanFarkiMs > KONUM_ANLAMLI_TAZELIK_MS) return true
        if (zamanFarkiMs < -KONUM_ANLAMLI_TAZELIK_MS) return false
        val adayDogruluk = if (aday.hasAccuracy()) aday.accuracy else Float.MAX_VALUE
        val mevcutDogruluk = if (mevcut.hasAccuracy()) mevcut.accuracy else Float.MAX_VALUE
        return adayDogruluk < mevcutDogruluk
    }

    @SuppressLint("MissingPermission")
    private fun sonBilinenKonum(): Map<String, Any>? {
        if (!konumIzniVarMi()) return null

        val yonetici = konumYoneticisi
        val simdiMs = System.currentTimeMillis()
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

            if (!konumTazeVeYeterliMi(konum, simdiMs)) continue

            val mevcut = enIyi
            if (mevcut == null || konumDahaIyiMi(konum, mevcut)) {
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
        val inceIzin = inceKonumIzniVarMi()

        if (inceIzin) {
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

        val hedefDogrulukM = if (inceIzin) IYI_KONUM_DOGRULUK_M else SON_KONUM_MAKS_DOGRULUK_M
        val anaThread = Looper.getMainLooper()
        val handler = Handler(anaThread)
        val kalanSaglayicilar = mutableSetOf<String>()
        var enIyiAnlik: Location? = null
        var bitti = false
        var temizlik: ((Boolean) -> Unit)? = null

        val dinleyici = object : LocationListener {
            override fun onLocationChanged(konum: Location) {
                if (bitti) return
                val simdiMs = System.currentTimeMillis()
                if (!koordinatGecerliMi(konum)) return
                if (konum.time > 0L && !konumTazeMi(konum, simdiMs)) return
                if (!dogrulukYeterliMi(konum, SON_KONUM_MAKS_DOGRULUK_M)) return

                val mevcut = enIyiAnlik
                if (mevcut == null || konumDahaIyiMi(konum, mevcut)) {
                    enIyiAnlik = konum
                }

                if (dogrulukYeterliMi(konum, hedefDogrulukM)) {
                    bitti = true
                    temizlik?.let { aktifKonumTemizlikleri.remove(it) }
                    handler.removeCallbacksAndMessages(null)
                    try {
                        yonetici.removeUpdates(this)
                    } catch (_: Exception) {
                    }
                    try {
                        result.success(konum.konumaCevir())
                    } catch (_: Exception) {
                    }
                }
            }

            override fun onProviderEnabled(saglayici: String) {
                if (bitti) return
                if (saglayici in saglayicilar) {
                    kalanSaglayicilar.add(saglayici)
                }
            }

            override fun onProviderDisabled(saglayici: String) {
                if (bitti) return
                kalanSaglayicilar.remove(saglayici)
                if (kalanSaglayicilar.isEmpty()) {
                    bitti = true
                    temizlik?.let { aktifKonumTemizlikleri.remove(it) }
                    handler.removeCallbacksAndMessages(null)
                    try {
                        yonetici.removeUpdates(this)
                    } catch (_: Exception) {
                    }
                    try {
                        result.error(
                            "konum_saglayici_kapali",
                            "Konum sağlayıcısı kapatıldı.",
                            null,
                        )
                    } catch (_: Exception) {
                    }
                }
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(
                saglayici: String?,
                durum: Int,
                ekstra: Bundle?,
            ) {}
        }

        val iptalEt: (Boolean) -> Unit = { iptalYanitiVer ->
            if (!bitti) {
                bitti = true
                handler.removeCallbacksAndMessages(null)
                try {
                    yonetici.removeUpdates(dinleyici)
                } catch (_: Exception) {
                }
                if (iptalYanitiVer) {
                    try {
                        result.success(null)
                    } catch (_: Exception) {
                    }
                }
            }
        }
        temizlik = iptalEt

        for (saglayici in saglayicilar) {
            try {
                yonetici.requestLocationUpdates(
                    saglayici,
                    0L,
                    0f,
                    dinleyici,
                    anaThread,
                )
                kalanSaglayicilar.add(saglayici)
            } catch (_: Exception) {
            }
        }

        if (kalanSaglayicilar.isEmpty()) {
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
            val sonuc = enIyiAnlik?.konumaCevir() ?: sonBilinenKonum()
            try {
                result.success(sonuc)
            } catch (_: Exception) {
            }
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
        const val SON_KONUM_MAKS_YAS_MS = 3_600_000L
        const val SON_KONUM_GELECEK_TOLERANS_MS = 60_000L
        const val KONUM_ANLAMLI_TAZELIK_MS = 120_000L
        const val SON_KONUM_MAKS_DOGRULUK_M = 5_000f
        const val IYI_KONUM_DOGRULUK_M = 150f
    }
}
