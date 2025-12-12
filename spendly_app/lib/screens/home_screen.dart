import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:feather_icons/feather_icons.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/transaction_service.dart';
import '../models/transaction.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardTab(),
    const HistoryTab(),
    const ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => 
      Provider.of<TransactionService>(context, listen: false).fetchTransactions()
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_currentIndex]),
      floatingActionButton: _currentIndex == 0 ? FloatingActionButton(
        backgroundColor: const Color(0xFF4CAF50),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen()));
        },
      ) : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF4CAF50),
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(FeatherIcons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(FeatherIcons.list), label: "History"),
          BottomNavigationBarItem(icon: Icon(FeatherIcons.user), label: "Profil"),
        ],
      ),
    );
  }
}

// --- TAB 1: DASHBOARD ---
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context).user;
    final transactionService = Provider.of<TransactionService>(context);
    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
                Text("Welcome back, ${user?.name ?? 'User'}", 
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Icon(FeatherIcons.bell)
            ],
          ),
          const SizedBox(height: 20),
          // Main Balance Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(24)
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    const Text("Total Balance", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text(currencyFormat.format(transactionService.totalBalance), 
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                ],
            ),
          ),
          const SizedBox(height: 20),
          // Summary Row
          Row(
            children: [
                Expanded(
                    child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                const CircleAvatar(backgroundColor: Color(0xFFC8E6C9), radius: 14, 
                                    child: Icon(FeatherIcons.arrowDown, color: Color(0xFF4CAF50), size: 16)),
                                const SizedBox(height: 8),
                                const Text("Income", style: TextStyle(color: Colors.grey)),
                                Text(currencyFormat.format(transactionService.totalIncome), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
                            ],
                        ),
                    ),
                ),
                const SizedBox(width: 16),
                Expanded(
                    child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                const CircleAvatar(backgroundColor: Color(0xFFFFEBEE), radius: 14, 
                                    child: Icon(FeatherIcons.arrowUp, color: Colors.red, size: 16)),
                                const SizedBox(height: 8),
                                const Text("Expenses", style: TextStyle(color: Colors.grey)),
                                Text(currencyFormat.format(transactionService.totalExpense), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
                            ],
                        ),
                    ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
                Text("Recent Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("See All", style: TextStyle(color: Color(0xFF4CAF50))),
            ],
          ),
          const SizedBox(height: 16),
          // List Transaksi Terbaru (Limit 5)
          ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactionService.transactions.take(5).length,
              itemBuilder: (context, index) {
                  final tx = transactionService.transactions[index];
                  return TransactionCard(transaction: tx);
              },
          )
        ],
      ),
    );
  }
}

// --- TAB 2: HISTORY ---
class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final transactionService = Provider.of<TransactionService>(context);
    
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const Text("Riwayat Transaksi", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
           const SizedBox(height: 20),
           Expanded(
               child: transactionService.isLoading 
               ? const Center(child: CircularProgressIndicator()) 
               : ListView.builder(
                   itemCount: transactionService.transactions.length,
                   itemBuilder: (context, index) {
                       return TransactionCard(transaction: transactionService.transactions[index], allowDelete: true);
                   },
               ),
           )
        ],
      ),
    );
  }
}

// --- TAB 3: PROFILE ---
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
            const CircleAvatar(radius: 50, backgroundColor: Color(0xFFC8E6C9), child: Icon(FeatherIcons.user, size: 50, color: Color(0xFF4CAF50))),
            const SizedBox(height: 20),
            Text(authService.user?.name ?? "", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(authService.user?.email ?? "", style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 40),
            SizedBox(
                width: 200,
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () {
                        authService.logout();
                        Navigator.of(context).pushReplacementNamed('/login');
                    },
                    child: const Text("Logout", style: TextStyle(color: Colors.white)),
                ),
            )
        ],
      ),
    );
  }
}

// --- WIDGET: TRANSACTION CARD ---
class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final bool allowDelete;

  const TransactionCard({super.key, required this.transaction, this.allowDelete = false});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    final isIncome = transaction.type == 'income';
    
    return Dismissible(
      key: Key(transaction.id.toString()),
      direction: allowDelete ? DismissDirection.endToStart : DismissDirection.none,
      confirmDismiss: (direction) async {
        return await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
                title: const Text("Hapus Transaksi?"),
                content: const Text("Tindakan ini tidak dapat dibatalkan."),
                actions: [
                    TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Batal")),
                    TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
                ],
            )
        );
      },
      onDismissed: (direction) {
          Provider.of<TransactionService>(context, listen: false).deleteTransaction(transaction.id);
      },
      background: Container(
          color: Colors.red,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: ListTile(
            leading: CircleAvatar(
                backgroundColor: isIncome ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                child: Icon(
                    isIncome ? FeatherIcons.arrowDownLeft : FeatherIcons.shoppingBag,
                    color: isIncome ? const Color(0xFF4CAF50) : Colors.red,
                    size: 20,
                ),
            ),
            title: Text(transaction.category, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${transaction.note} • ${transaction.date}", maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Text(
                "${isIncome ? '+' : '-'} ${currencyFormat.format(transaction.amount)}",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isIncome ? const Color(0xFF4CAF50) : Colors.red,
                    fontSize: 16
                ),
            ),
        ),
      ),
    );
  }
}
