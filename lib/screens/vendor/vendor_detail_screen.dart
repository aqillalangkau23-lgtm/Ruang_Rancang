import 'package:flutter/material.dart';
import '../../config/status.dart';
import '../../data/vendor_data.dart';
import '../../models/permintaan_vendor.dart';
import '../../services/vendor_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gambar_proyek.dart';
import 'permintaan_detail_screen.dart';
import 'vendor_form_screen.dart';
import 'vendor_tab.dart';

/// Profil lengkap satu vendor + tombol Hubungi Vendor.
class VendorDetailScreen extends StatelessWidget {
  final Vendor vendor;
  const VendorDetailScreen({super.key, required this.vendor});

  Widget _stat(String nilai, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: [
        Text(nilai,
            style:
            const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        Text(label,
            style: const TextStyle(
                fontSize: 11.5, color: AppColors.textMuted)),
      ]),
    ),
  );

  Widget _judul(String t) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(t, style: AppTheme.heading(18)),
  );

  Widget _baris(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textMuted)),
        const SizedBox(width: 16),
        Flexible(
          child: Text(v,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );

  Widget _langkahAlur(String nomor, String teks) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            nomor,
            style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Colors.white),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(
                fontSize: 12, height: 1.45, color: AppColors.textDark),
          ),
        ),
      ],
    ),
  );

  void _bukaPortofolio(BuildContext context, List<String> daftar, int awal) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) {
        final ctrl = PageController(initialPage: awal);
        return StatefulBuilder(
          builder: (ctx, setState) {
            int aktif = awal;
            if (ctrl.hasClients && ctrl.page != null) {
              aktif = ctrl.page!.round();
            }
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Portofolio ${aktif + 1} / ${daftar.length}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: PageView.builder(
                        controller: ctrl,
                        itemCount: daftar.length,
                        onPageChanged: (i) => setState(() => aktif = i),
                        itemBuilder: (_, i) => InteractiveViewer(
                          child: GambarProyek(daftar[i], cacheWidth: 900),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = vendor;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(height: 190, color: AppColors.primary),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircleAvatar(
                          backgroundColor: AppColors.surface,
                          child: IconButton(
                            tooltip: 'Kembali',
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back,
                                color: AppColors.textDark),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: -38,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(26)),
                        child: AvatarVendor(v: v, ukuran: 84),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.nama, style: AppTheme.heading(24)),
                      const SizedBox(height: 4),
                      Text('${v.jenisLengkap} · ${v.kota}',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textMuted)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                                color: AppColors.sageMuda,
                                borderRadius: BorderRadius.circular(14)),
                            child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified_outlined,
                                      size: 15, color: AppColors.primary),
                                  SizedBox(width: 6),
                                  Text('Terverifikasi RuangRancang',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.primary)),
                                ]),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Text('Gratis Konsultasi Awal',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textDark)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(children: [
                        _stat(v.rating.toString().replaceAll('.', ','), 'Rating'),
                        const SizedBox(width: 10),
                        _stat('${v.proyek}', 'Proyek'),
                        const SizedBox(width: 10),
                        _stat(v.respon, 'Respons'),
                      ]),
                      _judul('Tentang'),
                      Text(v.tentang,
                          style: const TextStyle(fontSize: 13, height: 1.65)),
                      _judul('Layanan'),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final l in v.layanan)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child:
                            Text(l, style: const TextStyle(fontSize: 12.5)),
                          ),
                      ]),
                      if (v.portofolio.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _judul('Portofolio'),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 10),
                              child: Text('Ketuk foto untuk memperbesar',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted)),
                            ),
                          ],
                        ),
                        Row(children: [
                          for (var i = 0; i < v.portofolio.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    _bukaPortofolio(context, v.portofolio, i),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: GambarProyek(v.portofolio[i],
                                        cacheWidth: 300),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ]),
                      ],
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(children: [
                          _baris('Estimasi biaya', v.harga),
                          _baris('Area layanan', v.area),
                          _baris('Jam kerja', v.jamKerja),
                          const Divider(height: 20, color: AppColors.border),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                                'Biaya hanya perkiraan. Harga pasti ditentukan vendor setelah survei lokasi.',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.5,
                                    color: AppColors.textMuted)),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.sageMuda,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Alur Pengajuan Lewat RuangRancang',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary),
                            ),
                            const SizedBox(height: 4),
                            _langkahAlur('1',
                                'Isi ringkasan kebutuhan proyek & lokasi (gratis).'),
                            _langkahAlur('2',
                                'Admin meninjau & meneruskan brief ke vendor maksimal 1×24 jam.'),
                            _langkahAlur('3',
                                'Vendor menghubungimu langsung via WhatsApp untuk survei & RAB.'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<List<PermintaanVendor>>(
            stream: VendorService.milikSaya(),
            builder: (context, snap) {
              PermintaanVendor? aktifVendorIni;
              for (final p in (snap.data ?? const <PermintaanVendor>[])) {
                final masihAktif = p.status == StatusPermintaanVendor.baru ||
                    p.status == StatusPermintaanVendor.diteruskan ||
                    p.status == StatusPermintaanVendor.dihubungi;
                if (masihAktif && p.vendorDipilih == v.id) {
                  aktifVendorIni = p;
                  break;
                }
              }

              return Container(
                padding: EdgeInsets.fromLTRB(20, 12, 20,
                    12 + MediaQuery.of(context).padding.bottom * 0.5),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (aktifVendorIni != null) ...[
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PermintaanDetailScreen(
                              permintaanId: aktifVendorIni!.id),
                        ),
                      ),
                      icon: const Icon(Icons.receipt_long_outlined, size: 19),
                      label: const Text('Lihat Status Permintaan Aktif'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                        'Kamu sudah memiliki pengajuan yang sedang diproses untuk vendor ini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11.5, color: AppColors.textMuted)),
                  ] else ...[
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => VendorFormScreen(vendor: v))),
                      icon: const Icon(Icons.send_outlined, size: 19),
                      label: const Text('Hubungi Vendor'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                        'Kontak vendor dibagikan setelah admin meneruskan permintaanmu.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11.5, color: AppColors.textMuted)),
                  ],
                ]),
              );
            },
          ),
        ],
      ),
    );
  }
}