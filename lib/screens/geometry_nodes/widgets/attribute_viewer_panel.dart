import 'package:flutter/material.dart';
import '../core/geometry_context.dart';

class AttributeViewerPanel extends StatelessWidget {
  final GeoMesh? mesh;
  final GeoPoints? points;

  const AttributeViewerPanel({super.key, this.mesh, this.points});

  @override
  Widget build(BuildContext context) {
    // Flatten attributes into a table
    final rows = <DataRow>[];

    // Determine count
    int count = 0;
    if (mesh != null) count = mesh!.vertexCount;
    if (points != null) count = points!.count;

    // Only show first 100 rows for performance
    final limit = count > 100 ? 100 : count;

    // Collect columns
    // Default columns: Index, Position
    final columns = <DataColumn>[
      const DataColumn(label: Text('Index')),
      const DataColumn(label: Text('Position')),
    ];

    // Additional attributes
    final attributes = mesh?.attributes ?? points?.attributes ?? {};
    for (final key in attributes.keys) {
      columns.add(DataColumn(label: Text(key)));
    }

    for (int i = 0; i < limit; i++) {
      final cells = <DataCell>[DataCell(Text('$i'))];

      // Position
      if (mesh != null) {
        final v = mesh!.getVertex(i);
        cells.add(
          DataCell(
            Text(
              '(${v.x.toStringAsFixed(2)}, ${v.y.toStringAsFixed(2)}, ${v.z.toStringAsFixed(2)})',
            ),
          ),
        );
      } else if (points != null) {
        final v = points!.positions[i];
        cells.add(
          DataCell(
            Text(
              '(${v.x.toStringAsFixed(2)}, ${v.y.toStringAsFixed(2)}, ${v.z.toStringAsFixed(2)})',
            ),
          ),
        );
      } else {
        cells.add(const DataCell(Text('-')));
      }

      // Attributes
      attributes.forEach((key, value) {
        String valStr = '-';
        if (value is List && i < value.length) {
          valStr = value[i].toString();
        }
        cells.add(DataCell(Text(valStr)));
      });

      rows.add(DataRow(cells: cells));
    }

    return Container(
      color: const Color(0xFF1E1E1E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Spreadsheet',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: columns,
                  rows: rows,
                  headingTextStyle: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  dataTextStyle: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
