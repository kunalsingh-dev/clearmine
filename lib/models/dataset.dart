import 'dart:io';
import 'package:csv/csv.dart';

/// A very small, teaching-friendly representation of a tabular dataset.
///
/// We deliberately keep this simple (a List<String> of headers + a
/// List<List<dynamic>> of rows) instead of pulling in a heavy dataframe
/// library — a student reading this file should be able to follow every
/// line, the same way they'd read a Weka ARFF loader.
class Dataset {
  final List<String> columns;   // column names, e.g. ["sepal_len", "species"]
  final List<List<dynamic>> rows; // each row is one example

  Dataset({required this.columns, required this.rows});

  /// Loads a CSV file from disk and builds a Dataset from it.
  /// Assumes the FIRST row of the file is the header row.
  static Future<Dataset> fromCsvFile(String path) async {
    final raw = await File(path).readAsString();
    final table = const CsvToListConverter().convert(raw, eol: '\n');

    final header = table.first.map((e) => e.toString().trim()).toList();
    final dataRows = table.skip(1).toList();

    return Dataset(columns: header, rows: dataRows);
  }

  /// Returns every value in one column, by column name.
  List<dynamic> column(String name) {
    final idx = columns.indexOf(name);
    return rows.map((r) => r[idx]).toList();
  }

  /// A column is treated as numeric if every value in it parses as a double.
  bool isNumericColumn(String name) {
    final values = column(name);
    return values.every((v) => double.tryParse(v.toString()) != null);
  }

  int get columnCount => columns.length;
  int get rowCount => rows.length;
}
