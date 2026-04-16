import 'package:flutter/material.dart';
import '../models/transaction.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaction> transactions = [];

  double get balance {
    double total = 0;
    for (var tx in transactions) {
      total += tx.isIncome ? tx.amount : -tx.amount;
    }
    return total;
  }

  void addTransaction(String title, double amount, bool isIncome) {
    setState(() {
      transactions.add(Transaction(
        id: DateTime.now().toString(),
        title: title,
        amount: amount,
        date: DateTime.now(),
        isIncome: isIncome,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Money App")),
      body: Column(
        children: [
          Text("Balance: \$${balance.toStringAsFixed(2)}",
              style: TextStyle(fontSize: 24)),

          ElevatedButton(
            onPressed: () {
              addTransaction("Salary", 500, true);
            },
            child: Text("Add Income"),
          ),

          ElevatedButton(
            onPressed: () {
              addTransaction("Food", 50, false);
            },
            child: Text("Add Expense"),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (ctx, index) {
                final tx = transactions[index];
                return ListTile(
                  title: Text(tx.title),
                  subtitle: Text(tx.date.toString()),
                  trailing: Text(
                    (tx.isIncome ? "+" : "-") + tx.amount.toString(),
                    style: TextStyle(
                      color: tx.isIncome ? Colors.green : Colors.red,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}