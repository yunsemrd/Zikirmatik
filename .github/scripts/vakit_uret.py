#!/usr/bin/env python3
"""81 il merkezi için yıllık Diyanet namaz vakti paketini (tr_{yil}.json.gz) üretir."""

from __future__ import annotations

import argparse
import calendar
import datetime as dt
import gzip
import json
import os
import re
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path

RELEASES_API_URL = (
    "https://api.github.com/repos/karademirmustafa/ezanvakti-imsakiyem-api/releases"
)
RELEASES_SAYFA_BOYUTU = 100
RELEASES_MAKSIMUM_SAYFA = 10
IMSAKIYEM_YEARLY_URL = (
    "https://ezanvakti.imsakiyem.com/api/prayer-times/{ilce_id}/yearly"
)
USER_AGENT = "Zikirmatik-Vakit-Uret/1.0"
SAAT_REGEX = re.compile(r"^([01]\d|2[0-3]):[0-5]\d$")
BOSLUK_VEYA_PARANTEZ_REGEX = re.compile(r"[\s(]")


def varsayilan_yil() -> int:
    tr_simdi = dt.datetime.now(dt.timezone(dt.timedelta(hours=3)))
    if tr_simdi.month == 12 and tr_simdi.day >= 25:
        return tr_simdi.year + 1
    return tr_simdi.year


def diyanet_ilce_idlerini_oku(dart_kaynak: Path) -> list[int]:
    metin = dart_kaynak.read_text(encoding="utf-8")
    eslesme = re.search(
        r"diyanetIlceKodlari\s*=\s*\{(.*?)\};",
        metin,
        re.DOTALL,
    )
    if not eslesme:
        raise RuntimeError(
            f"{dart_kaynak} içinde diyanetIlceKodlari haritası bulunamadı."
        )

    ciftler = re.findall(r'"[A-Z]+"\s*:\s*(\d+)', eslesme.group(1))
    id_seti = sorted({int(kod) for kod in ciftler})
    if len(id_seti) != 81:
        raise RuntimeError(
            f"Beklenen 81 ilçe kodu yerine {len(id_seti)} benzersiz kod bulundu."
        )
    return id_seti


def temiz_saat(deger: object) -> str:
    metin = str(deger or "").strip()
    if not metin:
        return ""
    kesim = BOSLUK_VEYA_PARANTEZ_REGEX.search(metin)
    if kesim:
        return metin[: kesim.start()].strip()
    return metin


def beklenen_tarihler(yil: int) -> list[str]:
    gun_sayisi = 366 if calendar.isleap(yil) else 365
    baslangic = dt.date(yil, 1, 1)
    return [
        (baslangic + dt.timedelta(days=i)).isoformat()
        for i in range(gun_sayisi)
    ]


def _github_headers() -> dict[str, str]:
    headers = {
        "User-Agent": USER_AGENT,
        "Accept": "application/vnd.github+json",
    }
    token = os.environ.get("GITHUB_TOKEN", "").strip()
    if token:
        headers["Authorization"] = f"Bearer {token}"
    return headers


def _http_get_bytes(
    url: str,
    *,
    headers: dict[str, str],
    timeout: int = 20,
) -> bytes:
    istek = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(istek, timeout=timeout) as yanit:
        return yanit.read()


def _kayit_ayristir(
    kayit: dict[str, object],
    *,
    hedef_yil_prefix: str,
) -> list[str] | None:
    ham_tarih = str(kayit.get("date") or "").strip()
    if len(ham_tarih) < 10:
        return None
    iso = ham_tarih[:10]
    if not iso.startswith(hedef_yil_prefix):
        return None
    try:
        dt.date.fromisoformat(iso)
    except ValueError:
        return None

    times = kayit.get("times")
    if not isinstance(times, dict):
        return None

    vakitler = [
        temiz_saat(times.get("imsak")),
        temiz_saat(times.get("gunes")),
        temiz_saat(times.get("ogle")),
        temiz_saat(times.get("ikindi")),
        temiz_saat(times.get("aksam")),
        temiz_saat(times.get("yatsi")),
    ]
    if not all(SAAT_REGEX.match(saat) for saat in vakitler):
        return None
    return [iso, *vakitler]


def kaynaktan_acik_veri_seti(
    yil: int,
    ilce_idleri: list[int],
) -> dict[str, list[list[str]]] | None:
    asset_adi = f"prayer-times.{yil}.json"
    print(f"[Kaynak 1] Releases taranıyor ({asset_adi})...", file=sys.stderr)
    releases: list[object] = []
    try:
        for sayfa in range(1, RELEASES_MAKSIMUM_SAYFA + 1):
            ham_rels = _http_get_bytes(
                f"{RELEASES_API_URL}?per_page={RELEASES_SAYFA_BOYUTU}&page={sayfa}",
                headers=_github_headers(),
                timeout=20,
            )
            sayfa_verisi = json.loads(ham_rels.decode("utf-8"))
            if not isinstance(sayfa_verisi, list):
                if sayfa == 1:
                    return None
                break
            releases.extend(sayfa_verisi)
            if len(sayfa_verisi) < RELEASES_SAYFA_BOYUTU:
                break
    except Exception as exc:
        print(f"[Kaynak 1] Release listesi alınamadı: {exc}", file=sys.stderr)
        return None

    indirme_url = None
    for release in releases:
        if not isinstance(release, dict):
            continue
        if release.get("draft") or release.get("prerelease"):
            continue
        for asset in release.get("assets") or []:
            if isinstance(asset, dict) and asset.get("name") == asset_adi:
                indirme_url = asset.get("browser_download_url")
                if indirme_url:
                    break
        if indirme_url:
            break

    if not indirme_url:
        print(f"[Kaynak 1] {asset_adi} asset'i bulunamadı.", file=sys.stderr)
        return None

    print(f"[Kaynak 1] İndiriliyor: {indirme_url}", file=sys.stderr)
    hedef_id_seti = {str(ilce_id) for ilce_id in ilce_idleri}
    hedef_yil_prefix = f"{yil:04d}-"
    sonuc: dict[str, list[list[str]]] = {ilce_id: [] for ilce_id in hedef_id_seti}

    tmp_path: str | None = None
    try:
        with tempfile.NamedTemporaryFile(
            prefix="imsakiyem_dataset_",
            suffix=".json",
            delete=False,
        ) as tmp_file:
            tmp_path = tmp_file.name
            istek = urllib.request.Request(
                str(indirme_url),
                headers={"User-Agent": USER_AGENT},
            )
            with urllib.request.urlopen(istek, timeout=120) as yanit:
                while True:
                    parca = yanit.read(1024 * 1024)
                    if not parca:
                        break
                    tmp_file.write(parca)

        with open(tmp_path, "r", encoding="utf-8") as dosya:
            decoded = json.load(dosya)
    except Exception as exc:
        print(f"[Kaynak 1] Veri seti indirilemedi/okunamadı: {exc}", file=sys.stderr)
        return None
    finally:
        if tmp_path and os.path.exists(tmp_path):
            try:
                os.remove(tmp_path)
            except OSError:
                pass

    kayitlar = decoded.get("data") if isinstance(decoded, dict) else decoded
    if not isinstance(kayitlar, list):
        print("[Kaynak 1] Beklenmeyen JSON şeması.", file=sys.stderr)
        return None

    for kayit in kayitlar:
        if not isinstance(kayit, dict):
            continue
        ilce_str = str(kayit.get("district_id") or "").strip()
        if ilce_str not in hedef_id_seti:
            continue
        satir = _kayit_ayristir(kayit, hedef_yil_prefix=hedef_yil_prefix)
        if satir is not None:
            sonuc[ilce_str].append(satir)

    return sonuc


def _yearly_ilce_cek(ilce_id: int, yil: int) -> list[list[str]]:
    url = IMSAKIYEM_YEARLY_URL.format(ilce_id=ilce_id)
    hedef_yil_prefix = f"{yil:04d}-"
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Zikirmatik/1.0",
        "Accept": "application/json",
    }

    son_hata: Exception | None = None
    for deneme in range(1, 4):
        try:
            istek = urllib.request.Request(url, headers=headers)
            with urllib.request.urlopen(istek, timeout=20) as yanit:
                ham = yanit.read().decode("utf-8")
            decoded = json.loads(ham)
            if not isinstance(decoded, dict) or (
                "success" in decoded and decoded.get("success") is not True
            ):
                raise RuntimeError(f"Geçersiz API yanıtı (ilçe={ilce_id})")
            data = decoded.get("data")
            if not isinstance(data, list) or not data:
                raise RuntimeError(f"Boş veri listesi (ilçe={ilce_id})")

            satirlar: list[list[str]] = []
            for kayit in data:
                if not isinstance(kayit, dict):
                    continue
                satir = _kayit_ayristir(kayit, hedef_yil_prefix=hedef_yil_prefix)
                if satir is not None:
                    satirlar.append(satir)
            return satirlar
        except urllib.error.HTTPError as exc:
            son_hata = exc
            if exc.code == 429 and deneme < 3:
                retry_ham = (exc.headers.get("Retry-After") or "").strip()
                bekle = 60
                if retry_ham.isdigit():
                    bekle = max(1, min(300, int(retry_ham)))
                print(
                    f"[Kaynak 2] İlçe {ilce_id} HTTP 429, {bekle}s bekleniyor...",
                    file=sys.stderr,
                )
                time.sleep(bekle)
                continue
            if 500 <= exc.code < 600 and deneme < 3:
                time.sleep(2 * deneme)
                continue
            raise
        except Exception as exc:
            son_hata = exc
            if deneme < 3:
                time.sleep(2 * deneme)
                continue
            raise

    raise RuntimeError(f"İlçe {ilce_id} alınamadı: {son_hata}")


def kaynaktan_yearly_api(
    yil: int,
    ilce_idleri: list[int],
    *,
    mevcut: dict[str, list[list[str]]] | None = None,
) -> dict[str, list[list[str]]]:
    sonuc = {str(ilce_id): list((mevcut or {}).get(str(ilce_id), [])) for ilce_id in ilce_idleri}
    beklenen_gun_sayisi = 366 if calendar.isleap(yil) else 365

    eksikler = [
        ilce_id
        for ilce_id in ilce_idleri
        if len({satir[0] for satir in sonuc[str(ilce_id)]}) != beklenen_gun_sayisi
    ]
    print(
        f"[Kaynak 2] /yearly API üzerinden {len(eksikler)} ilçe çekiliyor...",
        file=sys.stderr,
    )
    for indeks, ilce_id in enumerate(eksikler):
        if indeks > 0:
            time.sleep(0.3)
        sonuc[str(ilce_id)] = _yearly_ilce_cek(ilce_id, yil)
    return sonuc


def dogrula_ve_normalize_et(
    ham_iller: dict[str, list[list[str]]],
    *,
    yil: int,
    ilce_idleri: list[int],
) -> dict[str, list[list[str]]]:
    beklenen = beklenen_tarihler(yil)
    beklenen_seti = set(beklenen)
    sirali_id_str = [str(ilce_id) for ilce_id in sorted(ilce_idleri)]

    eksik_iller = [ilce_str for ilce_str in sirali_id_str if ilce_str not in ham_iller]
    if eksik_iller:
        raise ValueError(
            f"Eksik ilçe ID'leri ({len(eksik_iller)}): {', '.join(eksik_iller[:10])}"
        )

    temiz_iller: dict[str, list[list[str]]] = {}
    for ilce_str in sirali_id_str:
        gun_haritasi: dict[str, list[str]] = {}
        for satir in ham_iller[ilce_str]:
            if not isinstance(satir, list) or len(satir) != 7:
                raise ValueError(f"İlçe {ilce_str} içinde geçersiz satır: {satir!r}")
            iso = satir[0]
            if iso not in beklenen_seti:
                raise ValueError(
                    f"İlçe {ilce_str} için hedef yıl ({yil}) dışı tarih: {iso}"
                )
            if not all(SAAT_REGEX.match(saat) for saat in satir[1:]):
                raise ValueError(
                    f"İlçe {ilce_str} {iso} için geçersiz saat formatı: {satir[1:]}"
                )
            dakikalar = [
                int(saat[:2]) * 60 + int(saat[3:]) for saat in satir[1:]
            ]
            if not all(dakikalar[i] < dakikalar[i + 1] for i in range(5)):
                raise ValueError(
                    f"İlçe {ilce_str} {iso} için kronolojik sıra hatası: {satir[1:]}"
                )
            onceki = gun_haritasi.get(iso)
            if onceki is not None and onceki != satir:
                raise ValueError(
                    f"İlçe {ilce_str} {iso} için çakışan yinelenen kayıt."
                )
            gun_haritasi[iso] = list(satir)

        sirali_tarihler = sorted(gun_haritasi.keys())
        if sirali_tarihler != beklenen:
            eksik = sorted(beklenen_seti - set(sirali_tarihler))
            fazla = sorted(set(sirali_tarihler) - beklenen_seti)
            raise ValueError(
                f"İlçe {ilce_str} gün doğrulaması başarısız "
                f"(bulunan={len(sirali_tarihler)}, beklenen={len(beklenen)}, "
                f"eksik={eksik[:3]}, fazla={fazla[:3]})."
            )

        temiz_iller[ilce_str] = [gun_haritasi[iso] for iso in beklenen]

    return temiz_iller


def gzip_yaz(
    cikti_yolu: Path,
    *,
    yil: int,
    iller: dict[str, list[list[str]]],
) -> None:
    paket = {
        "yil": yil,
        "timezone": "Europe/Istanbul",
        "kaynak": "Diyanet",
        "iller": iller,
    }
    json_bytes = json.dumps(
        paket,
        ensure_ascii=False,
        separators=(",", ":"),
    ).encode("utf-8")

    cikti_yolu.parent.mkdir(parents=True, exist_ok=True)
    gecici_yol = cikti_yolu.with_name(f"{cikti_yolu.name}.tmp")
    try:
        with open(gecici_yol, "wb") as ham_dosya:
            with gzip.GzipFile(
                filename="",
                mode="wb",
                compresslevel=9,
                fileobj=ham_dosya,
                mtime=0,
            ) as gz_dosya:
                gz_dosya.write(json_bytes)
        os.replace(gecici_yol, cikti_yolu)
    except Exception:
        if gecici_yol.exists():
            try:
                gecici_yol.unlink()
            except OSError:
                pass
        raise


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="81 il için yıllık namaz vakti paketi (tr_{yil}.json.gz) üretir."
    )
    parser.add_argument(
        "--year",
        type=int,
        default=varsayilan_yil(),
        help="Hedef yıl (varsayılan: Türkiye saatiyle güncel yıl).",
    )
    parser.add_argument(
        "--output",
        type=str,
        default=None,
        help="Çıktı dosya yolu (varsayılan: tr_{year}.json.gz).",
    )
    parser.add_argument(
        "--dart-source",
        type=str,
        default=str(
            Path(__file__).resolve().parents[2] / "lib" / "prayer_service.dart"
        ),
        help="diyanetIlceKodlari haritasını içeren Dart dosyası.",
    )
    parser.add_argument(
        "--skip-dataset",
        action="store_true",
        help="GitHub açık veri setini atlayıp doğrudan /yearly API kullan.",
    )

    args = parser.parse_args(argv)
    yil = args.year
    if yil < 2020 or yil > 2100:
        print(f"Geçersiz yıl: {yil}", file=sys.stderr)
        return 1

    cikti_yolu = Path(args.output or f"tr_{yil}.json.gz")
    dart_kaynak = Path(args.dart_source)

    try:
        ilce_idleri = diyanet_ilce_idlerini_oku(dart_kaynak)
        print(
            f"Hedef yıl: {yil}, ilçe sayısı: {len(ilce_idleri)}",
            file=sys.stderr,
        )

        ham_iller: dict[str, list[list[str]]] | None = None
        if not args.skip_dataset:
            ham_iller = kaynaktan_acik_veri_seti(yil, ilce_idleri)

        temiz_iller: dict[str, list[list[str]]] | None = None
        if ham_iller is not None:
            try:
                temiz_iller = dogrula_ve_normalize_et(
                    ham_iller,
                    yil=yil,
                    ilce_idleri=ilce_idleri,
                )
            except ValueError as exc:
                print(
                    f"[Kaynak 1] Kalite doğrulaması tamamlanamadı ({exc}); "
                    "/yearly API yedeğine geçiliyor...",
                    file=sys.stderr,
                )

        if temiz_iller is None:
            api_iller = kaynaktan_yearly_api(
                yil,
                ilce_idleri,
                mevcut=ham_iller,
            )
            temiz_iller = dogrula_ve_normalize_et(
                api_iller,
                yil=yil,
                ilce_idleri=ilce_idleri,
            )

        gzip_yaz(cikti_yolu, yil=yil, iller=temiz_iller)
        boyut_kb = cikti_yolu.stat().st_size / 1024.0
        print(
            f"Başarılı: {cikti_yolu} ({boyut_kb:.1f} KB, 81 il, {yil})",
            file=sys.stderr,
        )
        return 0
    except Exception as exc:
        print(f"HATA: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
