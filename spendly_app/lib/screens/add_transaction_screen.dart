import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/transaction_service.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  String _type = 'expense';
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedCategory = 'Makanan';
  DateTime _selectedDate = DateTime.now();

  final List<String> _categories = ['Makanan', 'Transport', 'Belanja', 'Gaji', 'Tagihan', 'Lainnya'];

  void _submit() async {
    if (_amountController.text.isEmpty) return;

    final success = await Provider.of<TransactionService>(context, listen: false).addTransaction(
        _type,
        _selectedCategory,
        double.parse(_amountController.text),
        _noteController.text,
        DateFormat('yyyy-MM-dd').format(_selectedDate)
    );

    if (success && mounted) {
        Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Tambah Transaksi"),
          centerTitle: true,
      ),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  // Type Selector
                  Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                      child: Row(
                          children: [
                              Expanded(child: _typeButton("Pengeluaran", 'expense')),
                              Expanded(child: _typeButton("Pemasukan", 'income')),
                          ],
                      ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Nominal", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          prefixText: "Rp ",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Kategori", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) => setState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 20),
                  const Text("Tanggal", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  InkWell(
                      onTap: () async {
                          final picked = await showDatePicker(
                              context: context, 
                              initialDate: _selectedDate, 
                              firstDate: DateTime(2020), 
                              lastDate: DateTime(2030)
                          );
                          if(picked != null) setState(() => _selectedDate = picked);
                      },
                      child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(12)
                          ),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                  Text(DateFormat('dd MMMM yyyy').format(_selectedDate)),
                                  const Icon(Icons.calendar_today, size: 20)
                              ],
                          ),
                      ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Catatan (Opsional)", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                      controller: _noteController,
                      decoration: InputDecoration(
                          hintText: "Contoh: Beli kopi susu",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50)),
                          onPressed: _submit,
                          child: const Text("Simpan", style: TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                  )
              ],
          ),
      ),
    );
  }

  Widget _typeButton(String title, String val) {
      final isSelected = _type == val;
      return GestureDetector(
          onTap: () => setState(() => _type = val),
          child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)] : []
              ),
              alignment: Alignment.center,
              child: Text(title, style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? (_type == 'income' ? Colors.green : Colors.red) : Colors.grey
              )),
          ),
      );
  }
}
