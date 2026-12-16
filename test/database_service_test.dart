import 'package:flutter_test/flutter_test.dart';
import 'package:recito/models/receipt.dart';
import 'package:recito/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseService dbService;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    dbService = DatabaseService(
      databaseFactoryOverride: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    await dbService.database;
  });

  tearDown(() async {
    await dbService.close();
  });

  group('DatabaseService CRUD', () {
    test('inserts, reads by id, and lists receipts newest first', () async {
      final older = await dbService.insertReceipt(
        Receipt(
          merchant: 'Shell Station',
          total: 250.0,
          currency: 'MAD',
          category: ReceiptCategory.transport,
          date: DateTime(2026, 12, 5),
        ),
      );
      final newer = await dbService.insertReceipt(
        Receipt(
          merchant: 'Marjane',
          total: 120.50,
          currency: 'MAD',
          category: ReceiptCategory.food,
          date: DateTime(2026, 12, 15),
          notes: 'Weekly groceries',
        ),
      );

      expect(older.id, isNotNull);
      expect(newer.id, isNotNull);

      final fetched = await dbService.getReceiptById(newer.id!);
      expect(fetched, isNotNull);
      expect(fetched!.merchant, 'Marjane');
      expect(fetched.total, closeTo(120.50, 0.001));
      expect(fetched.category, ReceiptCategory.food);
      expect(fetched.notes, 'Weekly groceries');

      final all = await dbService.getAllReceipts();
      expect(all.length, 2);
      expect(all.first.merchant, 'Marjane');
      expect(all.last.merchant, 'Shell Station');
    });

    test('filters receipts by month accurately', () async {
      await dbService.insertReceipt(
        Receipt(
          merchant: 'November Cafe',
          total: 30.0,
          currency: 'MAD',
          category: ReceiptCategory.food,
          date: DateTime(2026, 11, 28),
        ),
      );
      await dbService.insertReceipt(
        Receipt(
          merchant: 'December Electric',
          total: 410.0,
          currency: 'MAD',
          category: ReceiptCategory.bills,
          date: DateTime(2026, 12, 2),
        ),
      );

      final dec = await dbService.getReceiptsForMonth(2026, 12);
      expect(dec.length, 1);
      expect(dec.first.merchant, 'December Electric');

      final nov = await dbService.getReceiptsForMonth(2026, 11);
      expect(nov.length, 1);
      expect(nov.first.merchant, 'November Cafe');
    });

    test('updates and deletes receipts', () async {
      final inserted = await dbService.insertReceipt(
        Receipt(
          merchant: 'Old Name',
          total: 50.0,
          currency: 'USD',
          category: ReceiptCategory.other,
          date: DateTime(2026, 12, 10),
        ),
      );

      final updatedRows = await dbService.updateReceipt(
        inserted.copyWith(
          merchant: 'Updated Store',
          total: 75.25,
          category: ReceiptCategory.shopping,
        ),
      );
      expect(updatedRows, 1);

      final afterUpdate = await dbService.getReceiptById(inserted.id!);
      expect(afterUpdate!.merchant, 'Updated Store');
      expect(afterUpdate.total, closeTo(75.25, 0.001));
      expect(afterUpdate.category, ReceiptCategory.shopping);

      final deletedRows = await dbService.deleteReceipt(inserted.id!);
      expect(deletedRows, 1);
      expect(await dbService.getReceiptById(inserted.id!), isNull);
    });

    test('searches receipts by merchant and notes case-insensitively', () async {
      await dbService.insertReceipt(
        Receipt(
          merchant: 'Paul Bakery',
          total: 45.0,
          currency: 'MAD',
          category: ReceiptCategory.food,
          date: DateTime(2026, 12, 11),
          notes: 'Team breakfast',
        ),
      );
      await dbService.insertReceipt(
        Receipt(
          merchant: 'Tramway Casa',
          total: 14.0,
          currency: 'MAD',
          category: ReceiptCategory.transport,
          date: DateTime(2026, 12, 11),
        ),
      );

      final byMerchant = await dbService.searchReceipts('paul', year: 2026, month: 12);
      expect(byMerchant.length, 1);
      expect(byMerchant.first.merchant, 'Paul Bakery');

      final byNotes = await dbService.searchReceipts('BREAKFAST', year: 2026, month: 12);
      expect(byNotes.length, 1);
      expect(byNotes.first.merchant, 'Paul Bakery');
    });
  });
}
