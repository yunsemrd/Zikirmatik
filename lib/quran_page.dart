import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class QuranPage extends StatefulWidget {
  final String pdfAsset;
  final String baslik;

  const QuranPage({
    super.key,
    required this.pdfAsset,
    required this.baslik,
  });

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  late PdfViewerController _pdfController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentPage = 1;
  int _totalPages = 0;
  final TextEditingController _pageInputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final Map<String, int> sureListesi = {
    'Fatiha': 65,
    'Bakara': 67,
    'Âl-i İmran': 123,
    'Nisa': 150,
    'Maide': 180,
    'En\'am': 203,
    'A\'raf': 228,
    'Enfal': 256,
    'Tevbe': 267,
    'Yunus': 288,
    'Hud': 302,
    'Yusuf': 318,
    'Ra\'d': 331,
    'İbrahim': 338,
    'Hicr': 344,
    'Nahl': 351,
    'İsra': 365,
    'Kehf': 379,
    'Meryem': 393,
    'Taha': 403,
    'Enbiya': 416,
    'Hac': 427,
    'Mü\'minun': 437,
    'Nur': 447,
    'Furkan': 458,
    'Şuara': 466,
    'Neml': 479,
    'Kasas': 489,
    'Ankebut': 500,
    'Rum': 509,
    'Lokman': 517,
    'Secde': 522,
    'Ahzab': 525,
    'Sebe': 536,
    'Fatır': 543,
    'Yasin': 549,
    'Saffat': 555,
    'Sad': 565,
    'Zümer': 572,
    'Mü\'min': 581,
    'Fussilet': 591,
    'Şura': 598,
    'Zuhruf': 604,
    'Duhan': 612,
    'Casiye': 616,
    'Ahkaf': 620,
    'Muhammed': 625,
    'Fetih': 630,
    'Hucurat': 635,
    'Kaf': 638,
    'Zariyat': 642,
    'Tur': 646,
    'Necm': 650,
    'Kamer': 654,
    'Rahman': 658,
    'Vakıa': 662,
    'Hadid': 666,
    'Mücadele': 671,
    'Haşr': 675,
    'Mümtehine': 680,
    'Saff': 684,
    'Cuma': 686,
    'Münafikun': 688,
    'Teğabün': 690,
    'Talak': 693,
    'Tahrim': 695,
    'Mülk': 697,
    'Kalem': 700,
    'Hakka': 704,
    'Mearic': 707,
    'Nuh': 710,
    'Cin': 713,
    'Müzzemmil': 716,
    'Müddessir': 718,
    'Kıyamet': 721,
    'İnsan': 723,
    'Mürselat': 726,
    'Nebe': 729,
    'Naziat': 731,
    'Abese': 734,
    'Tekvir': 736,
    'İnfitar': 738,
    'Mutaffifin': 739,
    'İnşikak': 741,
    'Büruc': 743,
    'Tarık': 745,
    'A\'la': 746,
    'Ğaşiye': 747,
    'Fecr': 748,
    'Beled': 750,
    'Şems': 751,
    'Leyl': 752,
    'Duha': 753,
    'İnşirah': 754,
    'Tin': 755,
    'Alak': 756,
    'Kadir': 758,
    'Beyyine': 759,
    'Zilzal': 760,
    'Adiyat': 761,
    'Karia': 762,
    'Tekasür': 763,
    'Asr': 764,
    'Hümeze': 764,
    'Fil': 765,
    'Kureyş': 765,
    'Maun': 766,
    'Kevser': 766,
    'Kafirun': 767,
    'Nasr': 767,
    'Tebbet': 768,
    'İhlas': 768,
    'Felak': 769,
    'Nas': 769,
  };

  @override
  void initState() {
    super.initState();
    _pdfController = PdfViewerController();
    _pageInputController.text = '1';
  }

  @override
  void dispose() {
    _pageInputController.dispose();
    _pdfController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (page < 1 || page > _totalPages) return;
    _pdfController.jumpToPage(page);
    _pageInputController.text = '$page';
  }

  void _handlePageInput(String value) {
    final page = int.tryParse(value.trim());
    if (page != null && page >= 1 && page <= _totalPages) {
      _goToPage(page);
    } else {
      _pageInputController.text = '$_currentPage';
    }
    FocusScope.of(context).unfocus();
  }

  /// Mevcut sayfaya göre drawer'daki sureyi bulup listeyi oraya kaydırır.
  void _scrollToCurrentSurah() {
    if (!_scrollController.hasClients) return;

    // Şu anki sayfanın hangi sure aralığında olduğunu bul
    int targetIndex = 0;
    final entries = sureListesi.entries.toList();
    for (int i = 0; i < entries.length; i++) {
      if (_currentPage >= entries[i].value) {
        targetIndex = i;
      } else {
        break;
      }
    }

    // Her bir liste öğesinin yaklaşık yüksekliği (ListTile default ~48px)
    const itemHeight = 48.0;
    final offset = targetIndex * itemHeight;

    // Taşmayı önle
    final maxScroll = _scrollController.position.maxScrollExtent;
    final safeOffset = offset.clamp(0.0, maxScroll);

    _scrollController.animateTo(
      safeOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  /// Sure seçildiğinde hem sayfayı aç hem drawer'ı kapat.
  void _onSureSelected(int sayfaNo) {
    _goToPage(sayfaNo);
    Navigator.pop(context); // drawer'ı kapat
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[950],
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(widget.baslik,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          // Sayfa göstergesi
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Text(
                'Sayfa: $_currentPage / $_totalPages',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
          // Direkt sureleri açan buton
          IconButton(
            icon: const Icon(Icons.format_list_bulleted, color: Colors.white),
            tooltip: 'Sureler',
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
              // Drawer açıldıktan sonra mevcut sureye kaydır
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scrollToCurrentSurah();
              });
            },
          ),
        ],
      ),
      // ---------- SAĞ DRAWER (SURE LİSTESİ) ----------
      endDrawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.55,
        child: Container(
          color: Colors.black,
          child: Column(
            children: [
              Container(
                height: 70,
                width: double.infinity,
                color: Colors.yellow[300],
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 20, top: 20),
                child: const Text('Sureler',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.zero,
                  itemCount: sureListesi.length,
                  itemBuilder: (context, index) {
                    final sureAdi = sureListesi.keys.elementAt(index);
                    final sayfaNo = sureListesi[sureAdi]!;
                    return ListTile(
                      title: Text(sureAdi,
                          style: const TextStyle(color: Colors.white, fontSize: 14)),
                      trailing: Text('$sayfaNo',
                          style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                              fontWeight: FontWeight.bold)),
                      onTap: () => _onSureSelected(sayfaNo),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // PDF Görüntüleyici (tek sayfa modu - kasma yok)
          Expanded(
            child: SfPdfViewer.asset(
              widget.pdfAsset,
              controller: _pdfController,
              initialPageNumber: 65,
              pageLayoutMode: PdfPageLayoutMode.single,
              canShowScrollHead: false,
              enableDocumentLinkAnnotation: false,
              onDocumentLoaded: (PdfDocumentLoadedDetails details) {
                setState(() {
                  _totalPages = details.document.pages.count;
                  _pageInputController.text = '$_currentPage';
                });
              },
              onPageChanged: (PdfPageChangedDetails details) {
                setState(() {
                  _currentPage = details.newPageNumber;
                  _pageInputController.text = '$_currentPage';
                });
              },
            ),
          ),

          // ALT GEZİNTİ ÇUBUĞU
          Container(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(204),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0x80FFD600), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.yellow),
                  onPressed: () => _goToPage(_currentPage - 1),
                ),
                SizedBox(
                  width: 80,
                  height: 40,
                  child: TextField(
                    controller: _pageInputController,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: '$_currentPage',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey[850],
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                            color: Colors.yellow, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                            color: Colors.yellowAccent, width: 2),
                      ),
                      contentPadding: const EdgeInsets.only(bottom: 2),
                    ),
                    onSubmitted: _handlePageInput,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios,
                      color: Colors.yellow),
                  onPressed: () => _goToPage(_currentPage + 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}