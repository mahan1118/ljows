import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../utils/utils.dart';

class TableHeader extends StatelessWidget {
  final List<String> columns;
  final List<double> widths;
  const TableHeader({super.key, required this.columns, required this.widths});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.headerRow,
    child: Row(children: List.generate(columns.length, (i) => SizedBox(
      width: widths[i],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Text(columns[i], textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    ))),
  );
}

class TableRowWidget extends StatelessWidget {
  final List<String> cells;
  final List<double> widths;
  final bool isEven;
  final bool isSelected;
  final VoidCallback? onTap;
  final List<Color?>? colors;

  const TableRowWidget({super.key, required this.cells, required this.widths,
      this.isEven = true, this.isSelected = false,
      this.onTap, this.colors});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      color: isSelected ? AppColors.blue.withOpacity(0.15)
          : isEven ? AppColors.rowEven : AppColors.rowOdd,
      child: Row(children: List.generate(cells.length, (i) => SizedBox(
        width: widths[i],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          child: Text(cells[i], textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12,
                color: colors?[i] ?? AppColors.text)),
        ),
      ))),
    ),
  );
}

class MainMenuButton extends StatelessWidget {
  final String number;
  final String label;
  final VoidCallback onTap;

  const MainMenuButton({super.key, required this.number,
      required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppColors.blue.withOpacity(0.3),
            blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        Container(
          width: 60,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: const BoxDecoration(
            color: AppColors.orange,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
          child: Center(child: Text(AppUtils.toPersian(number),
            style: const TextStyle(color: Colors.white,
                fontSize: 22, fontWeight: FontWeight.bold))),
        ),
        Expanded(child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: const BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              bottomLeft: Radius.circular(14),
            ),
          ),
          child: Center(child: Text(label,
            style: const TextStyle(color: AppColors.orange,
                fontSize: 20, fontWeight: FontWeight.bold))),
        )),
      ]),
    ),
  );
}

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const SearchField({super.key, required this.controller,
      this.hint = 'جستجو...'});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.blue,
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
    child: TextField(
      controller: controller,
      textDirection: TextDirection.rtl,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: const Icon(Icons.search, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.15),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    ),
  );
}

class DateRangeFilter extends StatelessWidget {
  final String fromDate, toDate;
  final VoidCallback onFromTap, onToTap, onConfirm;

  const DateRangeFilter({super.key, required this.fromDate,
      required this.toDate, required this.onFromTap,
      required this.onToTap, required this.onConfirm});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.blue,
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
    child: Row(children: [
      ElevatedButton(
        onPressed: onConfirm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.blue,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text('تایید', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      const SizedBox(width: 8),
      Expanded(child: GestureDetector(onTap: onToTap,
          child: _dateBox('تا تاریخ', toDate))),
      const SizedBox(width: 8),
      Expanded(child: GestureDetector(onTap: onFromTap,
          child: _dateBox('از تاریخ', fromDate))),
    ]),
  );

  Widget _dateBox(String label, String date) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.white30),
    ),
    child: Column(children: [
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
      Text(AppUtils.toPersian(date),
          style: const TextStyle(color: Colors.white,
              fontSize: 12, fontWeight: FontWeight.bold)),
    ]),
  );
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: AppColors.blue));
}

class EmptyView extends StatelessWidget {
  final String message;
  const EmptyView({super.key, this.message = 'داده‌ای یافت نشد'});
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.inbox_outlined, size: 60,
          color: AppColors.blue.withOpacity(0.3)),
      const SizedBox(height: 12),
      Text(message, style: const TextStyle(
          color: AppColors.textLight, fontSize: 15)),
    ],
  ));
}
