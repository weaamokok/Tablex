import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../controller/controller.dart';
import '../model/column.dart';
import '../model/enums.dart';
import '../model/query.dart';
import '../model/response.dart';
import '../model/row.dart';
import '../theme/grid_theme.dart';
import '../theme/grid_theme_data.dart';
import '../../i18n/strings.g.dart';
import 'core/body.dart';
import 'core/column_group_header.dart';
import 'core/footer_row.dart';
import 'core/frozen_panel.dart';
import 'core/header_row.dart';
import 'pagination/pagination_footer.dart';
import 'tablex_types.dart';
import 'toolbar/_file_save.dart';

export 'tablex_types.dart';

part '_tablex_state_mixin.dart';
part '_tablex_state.dart';
part '_selection_summary_header.dart';

// ============================================================================
// Variant enum (package-private)
// ============================================================================

enum _TablexVariant { static_, lazyPaged, infinite, select }

// ============================================================================
// Main Tablex widget
// ============================================================================

/// Low-level data grid widget with four named constructors.
///
/// For most use cases prefer [TablexConsumer], which wraps this widget with
/// a controller lifecycle, themed border, filter bar, and selection summary
/// bar. Use [Tablex] directly when you need a bare grid embedded inside a
/// custom layout.
///
/// ## Constructors
///
/// | Constructor | When to use |
/// |---|---|
/// | [Tablex.static] | In-memory list, client-side sort |
/// | [Tablex.lazyPaged] | Server-side pagination with page cache |
/// | [Tablex.infinite] | Infinite scroll — appends batches as the user scrolls |
/// | [Tablex.select] | Picker / combobox pattern — always single or multi select |
class Tablex<T> extends StatefulWidget {
  // --------------------------------------------------------------------------
  // Static constructor
  // --------------------------------------------------------------------------
  // ignore: prefer_const_constructors_in_immutables

  /// Renders [rows] from an in-memory list.
  ///
  /// Sorting is handled client-side by the widget — no network call required.
  /// Best for small, fully-loaded datasets (< ~500 rows).
  const Tablex.static({
    super.key,
    required this._columns,
    required List<T> rows,
    required this._rowBuilder,
    this._controller,
    this._density = TablexDensity.comfortable,
    this._selectionMode = TablexSelectionMode.none,
    this._initialSelection,
    this._onRowTap,
    this._onRowDoubleTap,
    this._onSelectionChanged,
    this._enableColumnResize = true,
    this._showHeader = true,
    this._columnGroups,
    this._noDataWidget,
    TablexThemeData? theme,
    this._showSelectionSummary = false,
    this._selectionActions,
    this._includeClearSelectionAction = true,
    this._selectionSummaryBuilder,
    this._onExportSelectedCsv,
    this._onExportSelectedExcel,
    this._onExportSelectedPdf,
  }) : _variant = _TablexVariant.static_,
       _staticRows = rows,
       _loadingBuilder = null,
       _errorBuilder = null,
       _themeOverride = theme,
       _fetchTask = null,
       _fetchWithSorting = false,
       _fetchWithFiltering = false,
       _fetchSize = 50,
       _windowPages = 1,
       _initialPageSize = 25,
       _paginationKey = null,
       _enablePageJump = false,
       _footerBuilder = null,
       _pageSizeSelectorBuilder = null,
       _hideEmptyColumns = false;

  // --------------------------------------------------------------------------
  // Lazy paged constructor
  // --------------------------------------------------------------------------
  // ignore: prefer_const_constructors_in_immutables

  /// Server-side paginated grid with an in-memory page cache.
  ///
  /// [fetchTask] is called whenever the page, page size, sort, or filters
  /// change. Previously fetched pages are cached (up to 10) and reused on
  /// back-navigation without a network call.
  ///
  /// Set [fetchWithSorting] / [fetchWithFiltering] to `false` to opt out of
  /// automatic query propagation for those axes. [hideEmptyColumns] collapses
  /// columns whose values are all empty for the current page.
  const Tablex.lazyPaged({
    super.key,
    required this._columns,
    required TablexFetchTask<T> this._fetchTask,
    required this._rowBuilder,
    this._controller,
    this._density = TablexDensity.comfortable,
    this._selectionMode = TablexSelectionMode.none,
    this._onRowTap,
    this._onRowDoubleTap,
    this._onSelectionChanged,
    this._enableColumnResize = true,
    this._showHeader = true,
    this._fetchWithSorting = true,
    this._fetchWithFiltering = true,
    this._hideEmptyColumns = false,
    this._initialPageSize = 25,
    this._columnGroups,
    this._noDataWidget,
    this._loadingBuilder,
    this._errorBuilder,
    this._paginationKey,
    this._enablePageJump = false,
    this._footerBuilder,
    this._pageSizeSelectorBuilder,
    TablexThemeData? theme,
    this._showSelectionSummary = false,
    this._selectionActions,
    this._includeClearSelectionAction = true,
    this._selectionSummaryBuilder,
    this._onExportSelectedCsv,
    this._onExportSelectedExcel,
    this._onExportSelectedPdf,
  }) : _variant = _TablexVariant.lazyPaged,
       _themeOverride = theme,
       _staticRows = null,
       _initialSelection = null,
       _fetchSize = 50,
       _windowPages = 1;

  // --------------------------------------------------------------------------
  // Infinite scroll constructor
  // --------------------------------------------------------------------------
  // ignore: prefer_const_constructors_in_immutables

  /// Appends batches of rows as the user scrolls toward the bottom.
  ///
  /// [fetchTask] is called with an incrementing page number each time the
  /// scroll position nears the end. [fetchSize] controls how many rows are
  /// requested per batch. When the sort changes, all rows are cleared and
  /// fetching restarts from page 1.
  const Tablex.infinite({
    super.key,
    required this._columns,
    required TablexFetchTask<T> this._fetchTask,
    required this._rowBuilder,
    this._controller,
    this._density = TablexDensity.comfortable,
    this._selectionMode = TablexSelectionMode.none,
    this._onRowTap,
    this._onRowDoubleTap,
    this._onSelectionChanged,
    this._enableColumnResize = true,
    this._fetchWithSorting = true,
    this._fetchWithFiltering = true,
    this._fetchSize = 50,
    this._windowPages = 5,
    this._columnGroups,
    this._noDataWidget,
    this._loadingBuilder,
    this._errorBuilder,
    TablexThemeData? theme,
    this._showSelectionSummary = false,
    this._selectionActions,
    this._includeClearSelectionAction = true,
    this._selectionSummaryBuilder,
    this._onExportSelectedCsv,
    this._onExportSelectedExcel,
    this._onExportSelectedPdf,
  }) : _variant = _TablexVariant.infinite,
       _showHeader = true,
       _themeOverride = theme,
       _staticRows = null,
       _initialSelection = null,
       _initialPageSize = 25,
       _paginationKey = null,
       _enablePageJump = false,
       _footerBuilder = null,
       _pageSizeSelectorBuilder = null,
       _hideEmptyColumns = false;

  // --------------------------------------------------------------------------
  // Select constructor
  // --------------------------------------------------------------------------
  // ignore: prefer_const_constructors_in_immutables

  /// A compact, always-selectable table intended for picker / combobox use.
  ///
  /// Column resize is disabled. Density defaults to [TablexDensity.compact].
  /// Set [multiSelect] to `true` for checkbox-style multi-selection.
  const Tablex.select({
    super.key,
    required this._columns,
    required List<T> rows,
    required this._rowBuilder,
    this._controller,
    this._density = TablexDensity.compact,
    bool multiSelect = false,
    this._initialSelection,
    this._onSelectionChanged,
    this._showHeader = true,
    this._columnGroups,
    this._noDataWidget,
    TablexThemeData? theme,
  }) : _variant = _TablexVariant.select,
       _staticRows = rows,
       _selectionMode = multiSelect
           ? TablexSelectionMode.multiple
           : TablexSelectionMode.single,
       _themeOverride = theme,
       _enableColumnResize = false,
       _onRowTap = null,
       _onRowDoubleTap = null,
       _fetchTask = null,
       _loadingBuilder = null,
       _errorBuilder = null,
       _fetchWithSorting = false,
       _fetchWithFiltering = false,
       _fetchSize = 50,
       _windowPages = 1,
       _initialPageSize = 25,
       _paginationKey = null,
       _enablePageJump = false,
       _footerBuilder = null,
       _pageSizeSelectorBuilder = null,
       _hideEmptyColumns = false,
       _showSelectionSummary = false,
       _selectionActions = null,
       _includeClearSelectionAction = true,
       _selectionSummaryBuilder = null,
       _onExportSelectedCsv = null,
       _onExportSelectedExcel = null,
       _onExportSelectedPdf = null;

  // --------------------------------------------------------------------------
  // Shared fields
  // --------------------------------------------------------------------------

  final _TablexVariant _variant;
  final List<TablexColumnBase<T>> _columns;
  final List<T>? _staticRows;
  final TablexFetchTask<T>? _fetchTask;
  final TablexRow<T> Function(T) _rowBuilder;
  final TablexController<T>? _controller;
  final TablexDensity _density;
  final TablexSelectionMode _selectionMode;
  final List<T>? _initialSelection;
  final void Function(T)? _onRowTap;
  final void Function(T)? _onRowDoubleTap;
  final void Function(List<T>)? _onSelectionChanged;
  final bool _enableColumnResize;
  final bool _showHeader;
  final List<TablexColumnGroup>? _columnGroups;
  final Widget? _noDataWidget;
  final TablexLoadingBuilder<T>? _loadingBuilder;
  final TablexErrorBuilder? _errorBuilder;
  final TablexThemeData? _themeOverride;
  final bool _fetchWithSorting;
  final bool _fetchWithFiltering;
  final bool _hideEmptyColumns;
  final int _initialPageSize;
  final int _fetchSize;
  final int _windowPages;
  final Key? _paginationKey;
  final bool _enablePageJump;
  final TablexFooterBuilder? _footerBuilder;
  final TablexPageSizeSelectorBuilder? _pageSizeSelectorBuilder;
  final bool _showSelectionSummary;
  final List<TablexSelectionAction<T>>? _selectionActions;
  final bool _includeClearSelectionAction;
  final TablexSelectionSummaryBuilder<T>? _selectionSummaryBuilder;
  final Future<void> Function(String csv)? _onExportSelectedCsv;
  final Future<void> Function(Uint8List bytes)? _onExportSelectedExcel;
  final Future<void> Function(Uint8List bytes)? _onExportSelectedPdf;

  @override
  State<Tablex<T>> createState() => _TablexState<T>();
}
