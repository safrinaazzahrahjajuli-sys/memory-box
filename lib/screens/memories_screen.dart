import 'package:flutter/material.dart';
import '../models/memory.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/memory_card.dart';
import 'memory_detail_screen.dart';
import 'memory_form_screen.dart';

/// Halaman Kenangan: galeri grid, pencarian judul, filter kategori, serta filter bulan/tahun.
class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  int? _selectedMonth;
  int? _selectedYear;

  @override
  Widget build(BuildContext context) {
    final state = MemoryBoxScope.of(context);
    final allMemories = state.memories;

    final years = allMemories.map((m) => m.tanggal.year).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    final filtered = allMemories.where((m) {
      final matchesSearch = _searchQuery.trim().isEmpty ||
          m.judul.toLowerCase().contains(_searchQuery.trim().toLowerCase());
      final matchesCategory =
          _selectedCategory == 'Semua' || m.kategori == _selectedCategory;
      final matchesMonth =
          _selectedMonth == null || m.tanggal.month == _selectedMonth;
      final matchesYear =
          _selectedYear == null || m.tanggal.year == _selectedYear;
      return matchesSearch && matchesCategory && matchesMonth && matchesYear;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kenangan'),
        actions: [
          if (_selectedMonth != null || _selectedYear != null)
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedMonth = null;
                  _selectedYear = null;
                });
              },
              child: const Text('Reset Tanggal'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const MemoryFormScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Cari judul kenangan...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
              ),
            ),
          ),

          // Filter Kategori
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CategoryChip(
                    label: 'Semua',
                    selected: _selectedCategory == 'Semua',
                    onTap: () => setState(() => _selectedCategory = 'Semua'),
                  ),
                ),
                ...MemoryCategories.all.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CategoryChip(
                      label: cat,
                      selected: _selectedCategory == cat,
                      onTap: () => setState(() => _selectedCategory = cat),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter Bulan & Tahun
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int?>(
                        isExpanded: true,
                        value: _selectedMonth,
                        hint: const Text('Semua Bulan', style: TextStyle(fontSize: 13)),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Semua Bulan', style: TextStyle(fontSize: 13)),
                          ),
                          for (int m = 1; m <= 12; m++)
                            DropdownMenuItem<int?>(
                              value: m,
                              child: Text(
                                DateFormatter.monthName(m),
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                        ],
                        onChanged: (val) => setState(() => _selectedMonth = val),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int?>(
                        isExpanded: true,
                        value: _selectedYear,
                        hint: const Text('Semua Tahun', style: TextStyle(fontSize: 13)),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Semua Tahun', style: TextStyle(fontSize: 13)),
                          ),
                          ...years.map(
                            (y) => DropdownMenuItem<int?>(
                              value: y,
                              child: Text('$y', style: const TextStyle(fontSize: 13)),
                            ),
                          ),
                        ],
                        onChanged: (val) => setState(() => _selectedYear = val),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.collections_bookmark_outlined,
                    title: allMemories.isEmpty
                        ? 'Kotak Kenangan Masih Kosong'
                        : 'Tidak Ada Hasil Cocok',
                    subtitle: allMemories.isEmpty
                        ? 'Tambahkan foto dan cerita pertamamu untuk memulai jurnal kenangan.'
                        : 'Coba ubah kata kunci pencarian atau filter kategori/tanggal.',
                    actionLabel:
                        allMemories.isEmpty ? 'Tambah Kenangan' : null,
                    onAction: allMemories.isEmpty
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const MemoryFormScreen(),
                              ),
                            );
                          }
                        : null,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.76,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final memory = filtered[index];
                      return MemoryCard(
                        memory: memory,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  MemoryDetailScreen(memoryId: memory.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
