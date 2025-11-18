import 'package:flutter/foundation.dart';

/// Simple data class describing a 3D model item (preview + model URI)
class ModelItem {
  final String id;
  final String title;
  final String price;
  final String previewAsset; // local preview image asset
  final String glbUrl; // remote or local .glb/.gltf URL or asset path

  const ModelItem({
    required this.id,
    required this.title,
    required this.price,
    required this.previewAsset,
    required this.glbUrl,
  });
}

/// Example list of items used by the UI. Replace `glbUrl` with real model URLs
/// or asset paths (e.g. `assets/models/my_model.glb`) as you add them to the
/// project.
const List<ModelItem> sampleModels = [
  ModelItem(
    id: 'chair_01',
    title: 'Backrest Chair',
    price: '\$99.30',
    previewAsset: 'assets/model/3dd.png',
    glbUrl: 'https://example.com/models/chair_01.glb',
  ),
  ModelItem(
    id: 'sofa_01',
    title: 'Green Sofa',
    price: '\$129.99',
    previewAsset: 'assets/model/3dd.png',
    glbUrl: 'https://example.com/models/sofa_01.glb',
  ),
  ModelItem(
    id: 'table_01',
    title: 'Small Table',
    price: '\$199.00',
    previewAsset: 'assets/model/3dd.png',
    glbUrl: 'https://example.com/models/table_01.glb',
  ),
];
