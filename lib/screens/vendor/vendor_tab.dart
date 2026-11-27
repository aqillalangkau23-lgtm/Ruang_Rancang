import 'package:flutter/material.dart';
import '../../config/status.dart';
import '../../data/vendor_data.dart';
import '../../models/permintaan_vendor.dart';
import '../../services/vendor_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/lencana_status.dart';
import 'permintaan_vendor_screen.dart';
import 'vendor_detail_screen.dart';
import 'vendor_form_screen.dart';

/// Tab Vendor Konstruksi: cari, saring per kategori, minta rekomendasi admin, buka detail.
class VendorTab extends StatefulWidget {
  const VendorTab({super.key});

  @override
  State<VendorTab> createState() => _VendorTabState();
}

class _VendorTabState extends State<VendorTab> {
  String _kategori = 'Semua';
  String _cari = '';

  List<Vendor> get _hasil {
    final q = _cari.trim().toLowerCase();
    final list = DataVendor.semua.where((v) {
      if (_kategori != 'Semua' && v.jenis != _kategori) return false;
      if (q.isEmpty) return true;
      return v.nama.toLowerCase().contains(q) ||
          v.jenisLengkap.toLowerCase().contains(q) ||
          v.kota.toLowerCase().contains(q) ||
          v.area.toLowerCase().contains(q) ||
          v.layanan.any((l) => l.toLowerCase().contains(q));
    }).toList();
    list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  void _bukaFormRekomendasiAdmin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const VendorFormScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasil;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER & IKON RIWAYAT DENGAN BADGE STATUS AKTIF
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 12, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vendor Konstruksi',
                          style: AppTheme.heading(28)
                              .copyWith(color: AppColors.primary)),
                      const SizedBox(height: 4),
                      const Text(
                          'Kontraktor dan tukang terkurasi untuk mewujudkan desainmu.',
                          style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: AppColors.textMuted)),
                    ],
                  ),
                ),
                StreamBuilder<List<PermintaanVendor>>(
                  stream: VendorService.milikSaya(),
                  builder: (context, snap) {
                    final adaAktif = (snap.data ?? []).any(
                          (p) =>
                      p.status == StatusPermintaanVendor.baru ||
                          p.status == StatusPermintaanVendor.diteruskan ||
                          p.status == StatusPermintaanVendor.dihubungi,
                    );
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          tooltip: 'Permintaan vendor saya',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PermintaanVendorScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.receipt_long_outlined,
                              color: AppColors.primary),
                        ),
                        if (adaAktif)
                          Positioned(
                            right: 10,
                            top: 10,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.terakota,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // KOLOM PENCARIAN
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: TextField(
              onChanged: (v) => setState(() => _cari = v),
              decoration: const InputDecoration(
                hintText: 'Cari vendor, jenis pekerjaan, atau kota',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),

          // FILTER KATEGORI
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final k in ['Semua', ...DataVendor.kategori]) ...[
                  ChipPilihan(k,
                      terpilih: _kategori == k,
                      onTap: () => setState(() => _kategori = k)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),

          // JUMLAH HASIL
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Text('${hasil.length} vendor ditemukan',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textMuted)),
          ),

          // BANNER REKOMENDASI ADMIN DI ATAS + DAFTAR VENDOR
          Expanded(
            child: hasil.isEmpty
                ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Belum ada vendor yang cocok dengan pencarianmu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  _KartuRekomendasiAdmin(
                    onTap: _bukaFormRekomendasiAdmin,
                  ),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
              itemCount: hasil.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                if (i == 0) {
                  return _KartuRekomendasiAdmin(
                    onTap: _bukaFormRekomendasiAdmin,
                  );
                }
                return _KartuVendor(v: hasil[i - 1]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRekomendasiAdmin extends StatelessWidget {
  final VoidCallback onTap;
  const _KartuRekomendasiAdmin({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.sageMuda,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.support_agent_outlined,
                  size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bingung pilih vendor yang pas?',
                    style: AppTheme.heading(14)
                        .copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Ceritakan kebutuhanmu, admin akan pilihkan vendor terkurasi.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Minta Bantuan',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuVendor extends StatelessWidget {
  final Vendor v;
  const _KartuVendor({required this.v});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => VendorDetailScreen(vendor: v))),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            AvatarVendor(v: v, ukuran: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.nama,
                      style: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${v.jenisLengkap} · ${v.kota}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.star_rounded,
                        size: 16, color: AppColors.coklatMuda),
                    const SizedBox(width: 3),
                    Text(v.rating.toString().replaceAll('.', ','),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 10),
                    Text('${v.proyek} proyek',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ]),
                  const SizedBox(height: 4),
                  Text(v.harga,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak berinisial berwarna (pengganti logo vendor).
class AvatarVendor extends StatelessWidget {
  final Vendor v;
  final double ukuran;
  const AvatarVendor({super.key, required this.v, required this.ukuran});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: v.warna,
        borderRadius: BorderRadius.circular(ukuran * 0.25),
      ),
      child: Text(v.inisial,
          style: AppTheme.heading(ukuran * 0.38).copyWith(
              color: AppColors.surface, fontWeight: FontWeight.w700)),
    );
  }
}