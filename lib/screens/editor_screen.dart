import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/canvas_background.dart';
import '../models/text_layer.dart';
import '../services/image_exporter.dart';
import '../widgets/text_input_sheet.dart';
import '../widgets/text_layer_view.dart';

/// Which tool panel is open under the canvas.
enum _Panel { none, font, color, style, background, ratio }

/// Which part of a text layer the colour swatches change.
enum _ColorTarget { text, outline, box }

const List<Color> _swatches = [
  Colors.white,
  Colors.black,
  Color(0xFFE0A526), // gold
  Color(0xFF0B7A5E), // emerald
  Color(0xFFF5F0E6), // cream
  Color(0xFFE53935), // red
  Color(0xFFFF80AB), // pink
  Color(0xFF40C4FF), // sky
  Color(0xFFFFEB3B), // yellow
  Color(0xFF7C4DFF), // violet
];

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.initialBackground,
    this.starterText,
  });

  final CanvasBackground initialBackground;
  final String? starterText;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final GlobalKey _canvasKey = GlobalKey();

  late CanvasBackground _background = widget.initialBackground;
  PhotoFilter _filter = PhotoFilter.original;
  double _darken = 0.15;
  double _blur = 0;
  CanvasRatio _ratio = CanvasRatio.square;

  List<TextLayer> _layers = [];
  final List<List<TextLayer>> _undo = [];
  final List<List<TextLayer>> _redo = [];
  String? _selectedId;
  _Panel _panel = _Panel.none;
  _ColorTarget _colorTarget = _ColorTarget.text;
  bool _exporting = false;
  bool _savedSinceEdit = true;

  // Values captured when a pinch/drag gesture starts.
  TextLayer? _gestureStart;
  bool _snapX = false;
  bool _snapY = false;
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    final starter = widget.starterText;
    if (starter != null) {
      _layers = [
        TextLayer(
          id: _newId(),
          text: starter,
          relativeSize: starter.length > 14 ? 0.07 : 0.12,
          color:
              _background.gradient?.first.computeLuminance() == null ||
                  _background.gradient!.first.computeLuminance() < 0.6
              ? Colors.white
              : const Color(0xFF3B2A12),
          shadow: true,
        ),
      ];
    } else if (!_background.isPhoto) {
      // Plain designs open the keyboard straight away.
      WidgetsBinding.instance.addPostFrameCallback((_) => _addText());
    }
  }

  String _newId() => 'layer${_nextId++}';

  TextLayer? get _selected {
    for (final l in _layers) {
      if (l.id == _selectedId) return l;
    }
    return null;
  }

  // ---------------------------------------------------------------- history

  void _remember() {
    _undo.add(List.of(_layers));
    if (_undo.length > 50) _undo.removeAt(0);
    _redo.clear();
    _savedSinceEdit = false;
  }

  void _undoStep() {
    if (_undo.isEmpty) return;
    setState(() {
      _redo.add(_layers);
      _layers = _undo.removeLast();
      if (_selected == null) _selectedId = null;
    });
  }

  void _redoStep() {
    if (_redo.isEmpty) return;
    setState(() {
      _undo.add(_layers);
      _layers = _redo.removeLast();
      if (_selected == null) _selectedId = null;
    });
  }

  void _updateSelected(
    TextLayer Function(TextLayer l) change, {
    bool remember = true,
  }) {
    final current = _selected;
    if (current == null) return;
    setState(() {
      if (remember) _remember();
      _layers = [for (final l in _layers) l.id == current.id ? change(l) : l];
    });
  }

  // ---------------------------------------------------------------- actions

  Future<void> _addText() async {
    final text = await showTextInputSheet(context);
    if (text == null || !mounted) return;
    final darkBg =
        _background.gradient != null &&
        _background.gradient!.first.computeLuminance() > 0.6;
    setState(() {
      _remember();
      final layer = TextLayer(
        id: _newId(),
        text: text,
        relativeSize: text.length > 14 ? 0.07 : 0.1,
        color: darkBg ? const Color(0xFF3B2A12) : Colors.white,
        // New text lands slightly lower each time so layers don't stack.
        center: Offset(0.5, (0.5 + 0.08 * _layers.length).clamp(0.15, 0.85)),
      );
      _layers = [..._layers, layer];
      _selectedId = layer.id;
      _panel = _Panel.none;
    });
  }

  Future<void> _editText() async {
    final layer = _selected;
    if (layer == null) return;
    final text = await showTextInputSheet(context, initial: layer.text);
    if (text == null || !mounted) return;
    _updateSelected((l) => l.copyWith(text: text));
  }

  void _deleteSelected() {
    final layer = _selected;
    if (layer == null) return;
    setState(() {
      _remember();
      _layers = _layers.where((l) => l.id != layer.id).toList();
      _selectedId = null;
      _panel = _Panel.none;
    });
  }

  void _duplicateSelected() {
    final layer = _selected;
    if (layer == null) return;
    setState(() {
      _remember();
      final copy = TextLayer(
        id: _newId(),
        text: layer.text,
        center: layer.center + const Offset(0.04, 0.06),
        relativeSize: layer.relativeSize,
        rotation: layer.rotation,
        font: layer.font,
        color: layer.color,
        align: layer.align,
        shadow: layer.shadow,
        outline: layer.outline,
        outlineColor: layer.outlineColor,
        highlight: layer.highlight,
        highlightColor: layer.highlightColor,
        opacity: layer.opacity,
      );
      _layers = [..._layers, copy];
      _selectedId = copy.id;
    });
  }

  Future<void> _changePhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        imageQuality: 92,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _background = CanvasBackground.photo(bytes));
    } catch (_) {
      _toast('Could not open that photo.');
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------- export

  /// Renders the canvas to a PNG about 1080 px wide (Instagram/WhatsApp size).
  Future<Uint8List?> _renderPng() async {
    setState(() {
      _selectedId = null;
      _snapX = _snapY = false;
      _exporting = true;
    });
    // Wait for the frame without the selection border to be painted.
    await WidgetsBinding.instance.endOfFrame;
    try {
      final boundary =
          _canvasKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final pixelRatio = 1080 / boundary.size.width;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data?.buffer.asUint8List();
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String get _fileName => 'harf_${DateTime.now().millisecondsSinceEpoch}';

  Future<void> _save() async {
    final png = await _renderPng();
    if (png == null) return _toast('Something went wrong. Please try again.');
    try {
      final message = await ImageExporter.save(png, _fileName);
      _savedSinceEdit = true;
      _toast(message);
    } catch (e) {
      _toast('Could not save the image.');
    }
  }

  Future<void> _share() async {
    final png = await _renderPng();
    if (png == null) return _toast('Something went wrong. Please try again.');
    try {
      await ImageExporter.share(png, _fileName);
      _savedSinceEdit = true;
    } catch (_) {
      _toast('Sharing is not available here. Use Save instead.');
    }
  }

  void _openExportSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.download_rounded),
                title: Text(
                  ImageExporter.canSaveToGallery
                      ? 'Save to gallery'
                      : 'Download image',
                ),
                subtitle: const Text('High quality PNG, 1080 px'),
                onTap: () {
                  Navigator.pop(context);
                  _save();
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_rounded),
                title: const Text('Share'),
                subtitle: const Text('WhatsApp, Instagram, Facebook…'),
                onTap: () {
                  Navigator.pop(context);
                  _share();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmLeave() async {
    if (_savedSinceEdit || _layers.isEmpty) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard this design?'),
        content: const Text('You have changes that are not saved yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: scheme.surfaceContainerLowest,
        appBar: AppBar(
          backgroundColor: scheme.surfaceContainerLowest,
          title: const Text('Edit'),
          actions: [
            IconButton(
              tooltip: 'Undo',
              onPressed: _undo.isEmpty ? null : _undoStep,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: 'Redo',
              onPressed: _redo.isEmpty ? null : _redoStep,
              icon: const Icon(Icons.redo_rounded),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _exporting ? null : _openExportSheet,
                icon: _exporting
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.ios_share_rounded, size: 18),
                label: const Text('Export'),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(child: _buildCanvasArea()),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: _buildPanel(),
              ),
              _buildToolbar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCanvasArea() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        _selectedId = null;
        if (_panel != _Panel.background && _panel != _Panel.ratio) {
          _panel = _Panel.none;
        }
      }),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: AspectRatio(
            aspectRatio: _ratio.value,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(6),
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, c) => RepaintBoundary(
                  key: _canvasKey,
                  child: _buildCanvas(Size(c.maxWidth, c.maxHeight)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCanvas(Size size) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(child: _buildBackground()),
        if (_snapX)
          Positioned(
            left: size.width / 2 - 0.5,
            top: 0,
            bottom: 0,
            child: Container(width: 1, color: scheme.tertiary),
          ),
        if (_snapY)
          Positioned(
            top: size.height / 2 - 0.5,
            left: 0,
            right: 0,
            child: Container(height: 1, color: scheme.tertiary),
          ),
        for (final layer in _layers) _buildLayer(layer, size),
      ],
    );
  }

  Widget _buildBackground() {
    final photo = _background.photo;
    if (photo == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _background.gradient!,
          ),
        ),
      );
    }
    Widget image = Image.memory(
      photo,
      fit: BoxFit.cover,
      gaplessPlayback: true,
    );
    final matrix = _filter.matrix;
    if (matrix != null) {
      image = ColorFiltered(
        colorFilter: ColorFilter.matrix(matrix),
        child: image,
      );
    }
    if (_blur > 0) {
      image = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
        child: image,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        // A dark overlay makes white text easier to read on busy photos.
        ColoredBox(color: Colors.black.withValues(alpha: _darken)),
      ],
    );
  }

  Widget _buildLayer(TextLayer layer, Size size) {
    final selected = layer.id == _selectedId;
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: layer.center.dx * size.width,
      top: layer.center.dy * size.height,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => setState(() => _selectedId = layer.id),
          onDoubleTap: () {
            setState(() => _selectedId = layer.id);
            _editText();
          },
          onScaleStart: (_) {
            setState(() {
              _selectedId = layer.id;
              _remember();
              _gestureStart = layer;
            });
          },
          onScaleUpdate: (d) {
            final start = _gestureStart;
            if (start == null) return;
            final current = _selected ?? start;
            var center =
                current.center +
                Offset(
                  d.focalPointDelta.dx / size.width,
                  d.focalPointDelta.dy / size.height,
                );
            center = Offset(
              center.dx.clamp(0.0, 1.0),
              center.dy.clamp(0.0, 1.0),
            );
            // Snap to the middle so text is easy to centre exactly.
            final snapX = (center.dx - 0.5).abs() < 0.015;
            final snapY = (center.dy - 0.5).abs() < 0.015;
            if (snapX) center = Offset(0.5, center.dy);
            if (snapY) center = Offset(center.dx, 0.5);
            setState(() {
              _snapX = snapX;
              _snapY = snapY;
              _layers = [
                for (final l in _layers)
                  l.id == layer.id
                      ? l.copyWith(
                          center: center,
                          relativeSize: (start.relativeSize * d.scale).clamp(
                            0.025,
                            0.4,
                          ),
                          rotation: start.rotation + d.rotation,
                        )
                      : l,
              ];
            });
          },
          onScaleEnd: (_) => setState(() {
            _gestureStart = null;
            _snapX = _snapY = false;
          }),
          child: Transform.rotate(
            angle: layer.rotation,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected && !_exporting
                      ? scheme.tertiary
                      : Colors.transparent,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: TextLayerView(layer: layer, canvasWidth: size.width),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- toolbar

  Widget _buildToolbar() {
    final selected = _selected;
    final items = selected == null
        ? [
            _ToolItem(
              Icons.text_fields_rounded,
              'Add text',
              _Panel.none,
              _addText,
            ),
            _ToolItem(
              _background.isPhoto ? Icons.tune_rounded : Icons.palette_outlined,
              _background.isPhoto ? 'Photo' : 'Colour',
              _Panel.background,
              null,
            ),
            _ToolItem(Icons.aspect_ratio_rounded, 'Size', _Panel.ratio, null),
          ]
        : [
            _ToolItem(Icons.edit_outlined, 'Edit', _Panel.none, _editText),
            _ToolItem(Icons.font_download_outlined, 'Font', _Panel.font, null),
            _ToolItem(
              Icons.format_color_fill_rounded,
              'Colour',
              _Panel.color,
              null,
            ),
            _ToolItem(Icons.tune_rounded, 'Style', _Panel.style, null),
            _ToolItem(
              Icons.copy_rounded,
              'Copy',
              _Panel.none,
              _duplicateSelected,
            ),
            _ToolItem(
              Icons.delete_outline_rounded,
              'Delete',
              _Panel.none,
              _deleteSelected,
            ),
          ];

    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainer,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final item in items)
            Expanded(
              child: _ToolButton(
                icon: item.icon,
                label: item.label,
                active: item.panel != _Panel.none && _panel == item.panel,
                onTap: () {
                  if (item.action != null) {
                    item.action!();
                  } else {
                    setState(
                      () => _panel = _panel == item.panel
                          ? _Panel.none
                          : item.panel,
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- panels

  Widget _buildPanel() {
    final selected = _selected;
    final panel = switch (_panel) {
      _Panel.font when selected != null => _fontPanel(selected),
      _Panel.color when selected != null => _colorPanel(selected),
      _Panel.style when selected != null => _stylePanel(selected),
      _Panel.background when selected == null => _backgroundPanel(),
      _Panel.ratio when selected == null => _ratioPanel(),
      _ => null,
    };
    if (panel == null) return const SizedBox(width: double.infinity);
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: panel,
    );
  }

  Widget _fontPanel(TextLayer layer) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 86,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final font in UrduFont.values)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _updateSelected((l) => l.copyWith(font: font)),
                child: Container(
                  width: 96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: layer.font == font
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    border: Border.all(
                      color: layer.font == font
                          ? scheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'اردو',
                        style: TextStyle(
                          fontFamily: font.family,
                          fontSize: 22,
                          height: font.lineHeight * 0.8,
                        ),
                      ),
                      Text(
                        font.label,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _colorPanel(TextLayer layer) {
    final current = switch (_colorTarget) {
      _ColorTarget.text => layer.color,
      _ColorTarget.outline => layer.outlineColor,
      _ColorTarget.box => layer.highlightColor.withValues(alpha: 1),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<_ColorTarget>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: _ColorTarget.text, label: Text('Text')),
            ButtonSegment(value: _ColorTarget.outline, label: Text('Outline')),
            ButtonSegment(value: _ColorTarget.box, label: Text('Box')),
          ],
          selected: {_colorTarget},
          onSelectionChanged: (s) => setState(() => _colorTarget = s.first),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final c in _swatches)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _Swatch(
                    color: c,
                    selected: current.toARGB32() == c.toARGB32(),
                    onTap: () => _updateSelected(
                      (l) => switch (_colorTarget) {
                        _ColorTarget.text => l.copyWith(color: c),
                        _ColorTarget.outline => l.copyWith(
                          outlineColor: c,
                          outline: true,
                        ),
                        _ColorTarget.box => l.copyWith(
                          highlightColor: c.withValues(alpha: 0.8),
                          highlight: true,
                        ),
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stylePanel(TextLayer layer) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SliderRow(
          icon: Icons.format_size_rounded,
          value: layer.relativeSize,
          min: 0.025,
          max: 0.4,
          onStart: _remember,
          onChanged: (v) => _updateSelected(
            (l) => l.copyWith(relativeSize: v),
            remember: false,
          ),
        ),
        _SliderRow(
          icon: Icons.opacity_rounded,
          value: layer.opacity,
          min: 0.1,
          max: 1,
          onStart: _remember,
          onChanged: (v) =>
              _updateSelected((l) => l.copyWith(opacity: v), remember: false),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 6,
                children: [
                  FilterChip(
                    label: const Text('Shadow'),
                    selected: layer.shadow,
                    onSelected: (v) =>
                        _updateSelected((l) => l.copyWith(shadow: v)),
                  ),
                  FilterChip(
                    label: const Text('Outline'),
                    selected: layer.outline,
                    onSelected: (v) =>
                        _updateSelected((l) => l.copyWith(outline: v)),
                  ),
                  FilterChip(
                    label: const Text('Box'),
                    selected: layer.highlight,
                    onSelected: (v) =>
                        _updateSelected((l) => l.copyWith(highlight: v)),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Reset rotation',
              onPressed: layer.rotation == 0
                  ? null
                  : () => _updateSelected((l) => l.copyWith(rotation: 0)),
              icon: const Icon(Icons.rotate_left_rounded),
            ),
          ],
        ),
      ],
    );
  }

  Widget _backgroundPanel() {
    if (!_background.isPhoto) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final g in gradientPresets)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(
                        () => _background = CanvasBackground.gradient(g),
                      ),
                      child: Container(
                        width: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: g),
                          border: Border.all(
                            width: 3,
                            color: identical(_background.gradient, g)
                                ? Theme.of(context).colorScheme.primary
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _changePhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Use a photo instead'),
            ),
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final f in PhotoFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f.label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        _SliderRow(
          icon: Icons.brightness_4_outlined,
          value: _darken,
          min: 0,
          max: 0.7,
          onChanged: (v) => setState(() => _darken = v),
        ),
        _SliderRow(
          icon: Icons.blur_on_rounded,
          value: _blur,
          min: 0,
          max: 12,
          onChanged: (v) => setState(() => _blur = v),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _changePhoto,
            icon: const Icon(Icons.swap_horiz_rounded),
            label: const Text('Change photo'),
          ),
        ),
      ],
    );
  }

  Widget _ratioPanel() {
    return Wrap(
      spacing: 8,
      children: [
        for (final r in CanvasRatio.values)
          ChoiceChip(
            label: Text(r.label),
            selected: _ratio == r,
            onSelected: (_) => setState(() => _ratio = r),
          ),
      ],
    );
  }
}

class _ToolItem {
  const _ToolItem(this.icon, this.label, this.panel, this.action);
  final IconData icon;
  final String label;
  final _Panel panel;
  final VoidCallback? action;
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = active ? scheme.primary : scheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: active ? scheme.secondaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.onStart,
  });

  final IconData icon;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChangeStart: onStart == null ? null : (_) => onStart!(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
