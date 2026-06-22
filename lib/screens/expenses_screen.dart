import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/data_service.dart';
import '../models/data_models.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final DataService _dataService = DataService();

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Food';

  final List<String> _categories = ['Food', 'Transport', 'Accommodation', 'Utilities', 'Shopping', 'Other'];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String get _currencySymbol => _dataService.currencySymbol;
  String get _currencyCode => _dataService.selectedCurrency;

  void _onAddExpense() {
    if (!_formKey.currentState!.validate()) return;

    final String title = _titleController.text.trim();
    final double amount = double.tryParse(_amountController.text.trim()) ?? 0.0;

    setState(() {
      _dataService.addExpense(title, amount, _selectedCategory);
    });

    _titleController.clear();
    _amountController.clear();
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Expense added: $_currencySymbol$amount for $title',
          style: GoogleFonts.lexend(fontWeight: FontWeight.w500),
        ),
        backgroundColor: const Color(0xFF004A23),
      ),
    );
  }

  void _showCurrencyPicker() {
    final currencies = DataService.supportedCurrencies.keys.toList()..sort();
    final names = DataService.currencyNames;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Currency',
                    style: GoogleFonts.lexend(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF004A23),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: currencies.length,
                  itemBuilder: (context, index) {
                    final code = currencies[index];
                    final symbol = DataService.supportedCurrencies[code] ?? '';
                    final name = names[code] ?? code;
                    final isSelected = code == _currencyCode;

                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF004A23) : const Color(0xFFF3F3F6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          symbol,
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? Colors.white : const Color(0xFF1A1C1E),
                          ),
                        ),
                      ),
                      title: Text(
                        '$code — $name',
                        style: GoogleFonts.lexend(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF004A23) : const Color(0xFF1A1C1E),
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Color(0xFF004A23), size: 22)
                          : null,
                      onTap: () {
                        _dataService.setCurrency(code);
                        Navigator.of(context).pop();
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Currency changed to $code ($symbol)',
                              style: GoogleFonts.lexend(fontWeight: FontWeight.w500),
                            ),
                            backgroundColor: const Color(0xFF004A23),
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
      },
    );
  }

  void _showAddExpenseModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Add New Expense',
                          style: GoogleFonts.lexend(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF004A23),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 12),
                    // Title input
                    TextFormField(
                      controller: _titleController,
                      style: GoogleFonts.lexend(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Description',
                        hintText: 'e.g., Taxi to Haram',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Amount input with dynamic currency
                    TextFormField(
                      controller: _amountController,
                      style: GoogleFonts.lexend(fontSize: 15),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Amount ($_currencyCode)',
                        prefixText: '$_currencySymbol ',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an amount';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Category Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      ),
                      items: _categories.map((String cat) {
                        return DropdownMenuItem<String>(
                          value: cat,
                          child: Text(cat, style: GoogleFonts.lexend(fontSize: 15)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            _selectedCategory = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _onAddExpense,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF004A23),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Save Expense',
                        style: GoogleFonts.lexend(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF004A23);
    const Color primaryContainer = Color(0xFF006432);
    const Color surfaceBg = Color(0xFFF9F9FC);
    const Color surfaceCard = Colors.white;
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);
    const Color outlineVariant = Color(0xFFBFC9BD);

    final List<Expense> expensesList = _dataService.getExpenses();
    final double totalSpent = _dataService.getTotalExpenses();
    const double budget = 1200.00;
    final double percentUsed = (totalSpent / budget).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: AppBar(
        backgroundColor: surfaceCard,
        elevation: 0.5,
        title: Text(
          'Trip Expenses',
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: primaryGreen,
          ),
        ),
        actions: [
          // Currency selector button
          GestureDetector(
            onTap: _showCurrencyPicker,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: primaryGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryGreen.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.currency_exchange, color: primaryGreen, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    _currencyCode,
                    style: GoogleFonts.lexend(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.keyboard_arrow_down, color: primaryGreen, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: _showAddExpenseModal,
            icon: const Icon(Icons.add_circle_outline, color: primaryGreen),
            tooltip: 'Add Expense',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Budget card
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF004A23), Color(0xFF006432)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'TOTAL EXPENSES',
                      style: GoogleFonts.lexend(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF8ADE9F),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$_currencySymbol $_currencyCode',
                        style: GoogleFonts.lexend(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$_currencySymbol${totalSpent.toStringAsFixed(2)}',
                      style: GoogleFonts.lexend(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Budget: $_currencySymbol${budget.toStringAsFixed(0)}',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentUsed,
                    minHeight: 8,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFED65B)),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${(percentUsed * 100).toStringAsFixed(0)}% budget utilized',
                      style: GoogleFonts.lexend(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      'Remaining: $_currencySymbol${(budget - totalSpent).clamp(0.0, budget).toStringAsFixed(2)}',
                      style: GoogleFonts.lexend(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Transaction History list title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Expense Timeline',
                style: GoogleFonts.lexend(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              Text(
                '${expensesList.length} items',
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (expensesList.isEmpty)
            _buildEmptyState()
          else
            ...expensesList.asMap().entries.map(
              (entry) => _buildTransactionRow(entry.value, entry.key),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFC9BD).withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFE0F5E8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.receipt_long, color: Color(0xFF004A23), size: 36),
          ),
          const SizedBox(height: 20),
          Text(
            'No expenses yet',
            style: GoogleFonts.lexend(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1C1E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your spending by tapping the + button above.\nStay on top of your budget throughout your journey.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(
              fontSize: 14,
              color: const Color(0xFF3F4940).withOpacity(0.7),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _showAddExpenseModal,
            icon: const Icon(Icons.add, size: 18),
            label: Text(
              'Add Your First Expense',
              style: GoogleFonts.lexend(fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF004A23),
              side: const BorderSide(color: Color(0xFF004A23), width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionRow(Expense item, int index) {
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);
    const Color outlineVariant = Color(0xFFBFC9BD);

    IconData icon = Icons.receipt_long;
    Color iconBg = const Color(0xFFEEEEF0);
    Color iconColor = textVariant;

    switch (item.category.toLowerCase()) {
      case 'food':
        icon = Icons.restaurant;
        iconBg = const Color(0xFFFFF2CC);
        iconColor = const Color(0xFF745C00);
        break;
      case 'transport':
        icon = Icons.directions_bus;
        iconBg = const Color(0xFFE2F0D9);
        iconColor = const Color(0xFF385723);
        break;
      case 'accommodation':
        icon = Icons.hotel;
        iconBg = const Color(0xFFD9E1F2);
        iconColor = const Color(0xFF1F4E78);
        break;
      case 'utilities':
        icon = Icons.electrical_services;
        iconBg = const Color(0xFFF2DCDB);
        iconColor = const Color(0xFFC00000);
        break;
      case 'shopping':
        icon = Icons.local_mall;
        iconBg = const Color(0xFFE1D5E7);
        iconColor = const Color(0xFF7030A0);
        break;
    }

    return Dismissible(
      key: ValueKey('expense_${item.title}_${item.date}_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFBA1A1A),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 22),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Delete Expense', style: GoogleFonts.lexend(fontWeight: FontWeight.w700)),
            content: Text(
              'Remove "${item.title}" from your expenses?',
              style: GoogleFonts.lexend(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancel', style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFBA1A1A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('Delete', style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        _dataService.deleteExpense(index);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed: ${item.title}', style: GoogleFonts.lexend(fontWeight: FontWeight.w500)),
            backgroundColor: const Color(0xFF1A1C1E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: outlineVariant.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.lexend(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEEEF0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.category,
                          style: GoogleFonts.lexend(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: textVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.date,
                        style: GoogleFonts.lexend(
                          fontSize: 11,
                          color: textVariant.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              '-$_currencySymbol${item.amount.toStringAsFixed(2)}',
              style: GoogleFonts.lexend(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
