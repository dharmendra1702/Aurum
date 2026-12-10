import 'package:flutter_test/flutter_test.dart';
import 'package:aurum/models/models.dart';
import 'package:aurum/services/csv_import.dart';

void main() {
  test('parses an Aurum export', () {
    const csv = 'Date,Type,Amount,Account,To Account,Category,Note\n'
        '2026-12-01 09:30,expense,250.5,"HDFC","","Food","Lunch, with team"\n'
        '2026-12-02 10:00,income,50000,"HDFC","","Salary",""\n'
        '2026-12-03 10:00,transfer,1000,"HDFC","Cash","",""\n'
        'bad,expense,1,A,,,\n';
    final rows = CsvImport.parse(csv);
    expect(rows.length, 3);
    expect(rows[0].type, TxType.expense);
    expect(rows[0].amount, 250.5);
    expect(rows[0].note, 'Lunch, with team');
    expect(rows[1].type, TxType.income);
    expect(rows[2].toAccount, 'Cash');
  });

  test('undoes the formula guard and ignores junk', () {
    const csv = 'Date,Type,Amount,Account,To Account,Category,Note\n'
        '2026-12-01,expense,10,A,,,\'=SUM(1)\n';
    expect(CsvImport.parse(csv).single.note, '=SUM(1)');
    expect(CsvImport.parse('nothing'), isEmpty);
    expect(CsvImport.parse('a,b\n1,2'), isEmpty);
  });
}
