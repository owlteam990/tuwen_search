import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

import '../theme.dart';

class AlbumPickPage extends StatefulWidget {
  const AlbumPickPage({
    super.key,
    required this.loadAssets,
    this.title = '选择图片',
    this.initialSelected = const [],
  });

  final Future<List<AssetEntity>> Function() loadAssets;
  final String title;
  final List<AssetEntity> initialSelected;

  @override
  State<AlbumPickPage> createState() => _AlbumPickPageState();
}

class _AlbumPickPageState extends State<AlbumPickPage> {
  final Set<String> _selectedIds = {};
  final Map<String, AssetEntity> _byId = {};
  List<AssetEntity> _assets = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final a in widget.initialSelected) {
      _selectedIds.add(a.id);
      _byId[a.id] = a;
    }
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final assets = await widget.loadAssets();
      for (final a in assets) {
        _byId[a.id] = a;
      }
      setState(() {
        _assets = assets;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _toggle(AssetEntity asset) {
    setState(() {
      if (_selectedIds.contains(asset.id)) {
        _selectedIds.remove(asset.id);
      } else {
        _selectedIds.add(asset.id);
        _byId[asset.id] = asset;
      }
    });
  }

  void _selectAll() {
    setState(() {
      for (final a in _assets) {
        _selectedIds.add(a.id);
        _byId[a.id] = a;
      }
    });
  }

  void _invert() {
    setState(() {
      final next = <String>{};
      for (final a in _assets) {
        if (!_selectedIds.contains(a.id)) {
          next.add(a.id);
          _byId[a.id] = a;
        }
      }
      _selectedIds
        ..clear()
        ..addAll(next);
    });
  }

  void _clear() {
    setState(_selectedIds.clear);
  }

  void _confirm() {
    final selected = _selectedIds
        .map((id) => _byId[id])
        .whereType<AssetEntity>()
        .toList();
    Navigator.of(context).pop(selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title}（${_selectedIds.length}）'),
        actions: [
          TextButton(
            onPressed: _assets.isEmpty ? null : _selectAll,
            child: const Text('全选'),
          ),
          TextButton(
            onPressed: _assets.isEmpty ? null : _invert,
            child: const Text('反选'),
          ),
          TextButton(
            onPressed: _selectedIds.isEmpty ? null : _clear,
            child: const Text('清空'),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: _selectedIds.isEmpty ? null : _confirm,
            child: Text('完成（${_selectedIds.length}）'),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, style: const TextStyle(color: TuwenColors.warn)),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _load, child: const Text('重试')),
            ],
          ),
        ),
      );
    }
    if (_assets.isEmpty) {
      return const Center(
        child: Text('没有图片', style: TextStyle(color: TuwenColors.muted)),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemCount: _assets.length,
      itemBuilder: (context, index) {
        final asset = _assets[index];
        final selected = _selectedIds.contains(asset.id);
        return _ThumbTile(
          asset: asset,
          selected: selected,
          onTap: () => _toggle(asset),
        );
      },
    );
  }
}

class _ThumbTile extends StatelessWidget {
  const _ThumbTile({
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final AssetEntity asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AssetEntityImage(
              asset,
              isOriginal: false,
              thumbnailSize: const ThumbnailSize.square(200),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: TuwenColors.chip,
                child: const Icon(Icons.broken_image),
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? TuwenColors.accent : Colors.black45,
                border: Border.all(color: Colors.white70),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
