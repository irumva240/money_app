import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class MoneyScreen extends StatefulWidget {
  @override
  _MoneyScreenState createState() => _MoneyScreenState();
}

class _MoneyScreenState extends State<MoneyScreen> {
  double balance = 0;
  List<Map<String, dynamic>> transactions = [];

  final amountController = TextEditingController();
  final titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // 💾 LOAD DATA
  void loadData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      balance = prefs.getDouble("balance") ?? 0;

      String? data = prefs.getString("transactions");
      if (data != null) {
        transactions = List<Map<String, dynamic>>.from(jsonDecode(data));
      }
    });
  }

  // 💾 SAVE DATA
  void saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble("balance", balance);
    await prefs.setString("transactions", jsonEncode(transactions));
  }

  void addMoney(bool isIncome) {
    String title = titleController.text;
    double? amount = double.tryParse(amountController.text);

    if (title.isEmpty || amount == null) return;

    setState(() {
      if (isIncome) {
        balance += amount;
      } else {
        balance -= amount;
      }

      transactions.add({
        "title": title,
        "amount": amount,
        "type": isIncome ? "income" : "expense",
        "date": DateTime.now().toString(),
      });
    });

    saveData();

    titleController.clear();
    amountController.clear();
  }

  void logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Money App 💰"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),

      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [

            // 💰 BALANCE CARD
            Container(
              padding: EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.blue],
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Text("Total Balance",
                      style: TextStyle(color: Colors.white)),
                  SizedBox(height: 10),
                  Text("\$${balance.toStringAsFixed(2)}",
                      style: TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            SizedBox(height: 15),

            // 📝 INPUTS
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Title (Food, Salary...)",
              ),
            ),

            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Amount",
              ),
            ),

            SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => addMoney(true),
                  child: Text("Income"),
                ),
                ElevatedButton(
                  onPressed: () => addMoney(false),
                  child: Text("Expense"),
                ),
              ],
            ),

            SizedBox(height: 10),

            Divider(),

            // 📋 TRANSACTION LIST
            Expanded(
              child: ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final tx = transactions[index];

                  return Card(
                    child: ListTile(
                      leading: Icon(
                        tx["type"] == "income"
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: tx["type"] == "income"
                            ? Colors.green
                            : Colors.red,
                      ),
                      title: Text(tx["title"]),
                      subtitle: Text(tx["date"]),
                      trailing: Text(
                        "${tx["type"] == "income" ? "+" : "-"}\$${tx["amount"]}",
                        style: TextStyle(
                          color: tx["type"] == "income"
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}