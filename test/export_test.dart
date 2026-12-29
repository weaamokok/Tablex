import 'dart:convert';
import 'dart:typed_data';

import 'package:excel_plus/excel_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tablex/tablex.dart';

typedef _Item = Map<String, Object?>;

final _columns = <TablexColumnBase<_Item>>[
  TablexColumn<_Item, Object?>(
    title: 'Name',
    fieldKey: 'name',
    valueGetter: (item) => item['name'],
  ),
  TablexColumn<_Item, Object?>(
    title: 'Qty',
    fieldKey: 'qty',
    type: TablexColumnType.number,
    valueGetter: (item) => item['qty'],
  ),
  TablexColumn<_Item, Object?>(
    title: 'Price',
    fieldKey: 'price',
    valueGetter: (item) => item['price'],
  ),
  TablexColumn<_Item, Object?>(
    title: 'Active',
    fieldKey: 'active',
    valueGetter: (item) => item['active'],
  ),
  TablexColumn<_Item, Object?>(
    title: 'Note',
    fieldKey: 'note',
    valueGetter: (item) => item['note'],
  ),
];

TablexRow<_Item> _row(_Item item) => TablexRow(data: item, cells: item);

TablexController<_Item> _controllerWithRows() {
  final controller = TablexController<_Item>();
  addTearDown(controller.dispose);
  controller.replaceRows([
    {
      'name': 'Widget & <Co>',
      'qty': 3,
      'price': 9.5,
      'active': true,
      'note': null,
    },
    {
      'name': 'مرحبا',
      'qty': -7,
      'price': 0.25,
      'active': false,
      'note': '=1+1',
    },
  ], rowBuilder: _row);
  return controller;
}

List<Map<String, String>> _import(Uint8List bytes, {int sheetIndex = 0}) {
  final controller = TablexController<_Item>();
  addTearDown(controller.dispose);
  final imported = <Map<String, String>>[];
  controller.importFromExcel(bytes, sheetIndex: sheetIndex, (map) {
    imported.add(map);
    return TablexRow(data: map, cells: map);
  });
  expect(controller.rowCount, imported.length);
  return imported;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Excel', () {
    test('export then import preserves headers and every cell type', () {
      final bytes = _controllerWithRows().exportToExcel(_columns);

      expect(_import(bytes), [
        {
          'Name': 'Widget & <Co>',
          'Qty': '3',
          'Price': '9.5',
          'Active': 'true',
          'Note': '',
        },
        {
          'Name': 'مرحبا',
          'Qty': '-7',
          'Price': '0.25',
          'Active': 'false',
          'Note': '=1+1',
        },
      ]);
    });

    test('a custom sheet name replaces the default sheet', () {
      final bytes = _controllerWithRows().exportToExcel(
        _columns,
        sheetName: 'Stock',
      );

      expect(_import(bytes), hasLength(2));
      expect(() => _import(bytes, sheetIndex: 1), throwsRangeError);
    });

    test('exporting with no selection yields a header-only workbook', () {
      final bytes = _controllerWithRows().exportSelectedToExcel(_columns);

      expect(_import(bytes), isEmpty);
    });

    test('importing formulas yields their results, not their source', () {
      final workbook = Excel.createExcel();
      workbook[workbook.getDefaultSheet()!]
        ..appendRow([TextCellValue('Text'), TextCellValue('Number')])
        ..appendRow([
          FormulaCellValue('CONCAT("r","es")', cachedValue: 'res'),
          FormulaCellValue('SUM(40,2)', cachedValue: '42'),
        ]);

      expect(_import(Uint8List.fromList(workbook.encode()!)), [
        {'Text': 'res', 'Number': '42'},
      ]);
    });
  });

  group('PDF', () {
    test('export produces a PDF document', () async {
      final controller = TablexController<_Item>();
      addTearDown(controller.dispose);
      controller.replaceRows([
        {'name': 'Widget', 'qty': 3},
      ], rowBuilder: _row);

      final bytes = await controller.exportToPdf(_columns);

      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });
}
