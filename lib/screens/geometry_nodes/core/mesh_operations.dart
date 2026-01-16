import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';

/// Operations that modify mesh topology.
class MeshOperations {
  /// Extrudes selected faces of a mesh.
  ///
  /// [mesh]: The input mesh.
  /// [selection]: A boolean list matching mesh.faces.length. True means extrude.
  /// [offsetScale]: The vector to translate extruded faces by.
  ///
  /// Returns a new GeoMesh.
  static GeoMesh extrudeMesh(
    GeoMesh mesh,
    List<bool> selection,
    Vector3 offsetScale,
  ) {
    if (selection.length != mesh.faces.length) {
      // Mismatch, return original or handle error.
      // For now, return original.
      return mesh;
    }

    if (!selection.contains(true)) {
      return mesh;
    }

    // 1. Identify Vertices to Duplicate
    // Vertices belonging to selected faces need to be duplicated *unless* they are
    // shared with unselected faces? No, region extrusion usually moves the existing
    // faces and creates NEW side faces.
    // Actually, "Region Extrude" usually keeps the original vertices as the "base"
    // and creates new vertices for the "cap".
    //
    // Let's adopt the standard model:
    // - The "selected faces" are moved.
    // - New "side faces" are created connecting the original base to the moved cap.
    // - This effectively means the selected faces are re-mapped to new vertices (the moved ones).
    // - The original vertices stay where they are (effectively forming the hole/base inside).

    // Wait, if I extrude a cube face, I want the face to move out, and side walls to appear.
    // The original face is GONE (it moved). The original vertices remain part of the unselected faces.
    // So:
    // 1. Create a set of "boundary edges" = edges incident to 1 selected face and 1 unselected face (or 0 unselected if open mesh).
    // 2. We need NEW vertices for the "cap" (the moved selection).
    // 3. The selected faces are updated to use the NEW vertices.
    // 4. We create NEW QUAD FACES along the boundary edges, connecting Original Vertex <-> New Vertex.

    final vertexCount = mesh.vertexCount;
    final newVertices = <Vector3>[];
    // Copy existing vertices
    for (int i = 0; i < vertexCount; i++) {
      newVertices.add(mesh.getVertex(i));
    }

    // Map: Original Vertex Index -> New Extruded Vertex Index (for selected region)
    // ONLY vertices that are part of the selection need new counterparts.
    final vertexMap = <int, int>{};

    // Find all vertices involved in selection
    final selectedVertexIndices = <int>{};
    for (int f = 0; f < mesh.faces.length; f++) {
      if (selection[f]) {
        selectedVertexIndices.addAll(mesh.faces[f].vertexIndices);
      }
    }

    // Create duplicated vertices for the cap
    for (final vIdx in selectedVertexIndices) {
      final originalPos = mesh.getVertex(vIdx);
      final newPos = originalPos + offsetScale; // Apply offset
      newVertices.add(newPos);
      vertexMap[vIdx] = newVertices.length - 1;
    }

    // 2. Build new Face List
    final newFaces = <GeoFace>[];

    // Identify Boundary Edges
    // An edge is boundary if it belongs to a Selected Face but its neighbor is Unselected (or null).
    // We need edge connectivity.
    // Map: "v1-v2" (sorted) -> [faceIndex1, faceIndex2, ...]
    final edgeToFaces = <String, List<int>>{};

    String getEdgeKey(int a, int b) => a < b ? '$a-$b' : '$b-$a';

    for (int f = 0; f < mesh.faces.length; f++) {
      final face = mesh.faces[f];
      final indices = face.vertexIndices;
      for (int i = 0; i < indices.length; i++) {
        final a = indices[i];
        final b = indices[(i + 1) % indices.length];
        final key = getEdgeKey(a, b);
        edgeToFaces.putIfAbsent(key, () => []).add(f);
      }
    }

    // A boundary edge is an edge that is part of a Selected Face,
    // and NOT part of another Selected Face (so it's on the border of selection).
    // Direction matters for side face creation!
    // We want the edge (a->b) as it appears in the Selected Face winding order.

    // Process existing faces
    for (int f = 0; f < mesh.faces.length; f++) {
      final face = mesh.faces[f];

      if (selection[f]) {
        // This is a selected face. It will move to the new vertices.
        // Update its indices to use the mapped (extruded) vertices.
        final newIndices = <int>[];
        for (final vIdx in face.vertexIndices) {
          newIndices.add(vertexMap[vIdx]!);
        }
        newFaces.add(GeoFace(newIndices));

        // Check for boundary edges to spawn sides
        final indices = face.vertexIndices;
        for (int i = 0; i < indices.length; i++) {
          final a = indices[i];
          final b = indices[(i + 1) % indices.length];
          final key = getEdgeKey(a, b);

          final connectedFaces = edgeToFaces[key]!;
          // Is there any OTHER selected face sharing this edge?
          bool isInternalToSelection = false;
          for (final otherF in connectedFaces) {
            if (otherF != f && selection[otherF]) {
              isInternalToSelection = true;
              break;
            }
          }

          if (!isInternalToSelection) {
            // This is a boundary edge!
            // We need to create a side face here.
            // Winding order of the selected face is a->b.
            // The side face should be: b, a, new_a, new_b ??
            // Let's check winding.
            // Selected Base Face: ... -> a -> b -> ... (Normal points OUT)
            // Extruded Face: uses new_a -> new_b (Normal points OUT)
            // Side Face: Needs to connect "floor" (original) and "ceiling" (new).
            // Usually winding is CCW.
            // Vertices: a, b (original/bottom), new_a, new_b (top).
            // Side face: b, a, new_a, new_b?
            // Right-hand rule: b->a puts hand 'in', then up to new_a??

            // Standard extrusion side quads:
            // If base is a->b, side is b->a (start) -> new_a -> new_b?
            // Blender/Standard: Side face is (b, b_new, a_new, a) or similar.

            // Let's verify with a cube top face.
            // Top face: 3, 2, 6, 7 (Front-Top-Left, Front-Top-Right, Back-Top-Right, Back-Top-Left). Look from top.
            // Edge 3->2 (Front).
            // Original 3, 2. New 3', 2'.
            // Side face needs normal pointing Front (towards -Y usually in this coord sys?).
            // Quad: 2, 3, 3', 2' ?
            // 2->3 is right-to-left. 3->3' is up. 3'->2' is left-to-right.
            // Normal = (3-2) x (3'-2) = (-1,0,0) x (0,0,1)? No.

            // Correct winding for side face attached to edge a->b (CCW):
            // Quad: b, b_new, a_new, a
            // Let's try:
            // Edge a->b is on the "ceiling".
            // Side face starts at "floor" corresponding to b?
            // Actually, the original vertices (a,b) are left behind on the "floor" (if they are unselected faces).
            // Wait, the "original" vertices in the mesh array are reused by Unselected faces.
            // The Selected faces effectively "migrate" to new_a, new_b.
            // So the GAP is between (a, b) and (new_a, new_b).
            // Since a->b was the winding on the TOP, the side face should bridge them.
            // Winding: b, a, new_a, new_b
            // b->a (reverse of top edge), a->new_a (up), new_a->new_b (parallel to top), new_b->b (down).
            // This usually results in outward normal.

            newFaces.add(GeoFace([b, vertexMap[b]!, vertexMap[a]!, a]));
          }
        }
      } else {
        // Unselected face. Keeps original indices.
        newFaces.add(face);
      }
    }

    // 3. Rebuild Vertex List (Float32List)
    final newFloatList = Float32List(newVertices.length * 3);
    for (int i = 0; i < newVertices.length; i++) {
      final v = newVertices[i];
      newFloatList[i * 3 + 0] = v.x;
      newFloatList[i * 3 + 1] = v.y;
      newFloatList[i * 3 + 2] = v.z;
    }

    // 4. Handle Attributes (Colors, UVs)
    // For now, simpler handling:
    // - Original vertices keep their colors.
    // - New vertices copy color from their source.
    final newColors = Int32List(newVertices.length);
    if (mesh.colors.isNotEmpty) {
      // Copy originals
      for (int i = 0; i < mesh.colors.length; i++) {
        if (i < newColors.length) newColors[i] = mesh.colors[i];
      }
      // Copy for new vertices
      for (final entry in vertexMap.entries) {
        final origIdx = entry.key;
        final newIdx = entry.value;
        if (origIdx < mesh.colors.length) {
          newColors[newIdx] = mesh.colors[origIdx];
        }
      }
    }

    return GeoMesh(
      vertices: newFloatList,
      colors: newColors,
      faces: newFaces,
      // Pass through other attributes? TODO: Attribute interpolation
    );
  }

  /// Scales selected elements (faces) relative to their individual centers.
  ///
  /// [mesh]: Input mesh.
  /// [selection]: Boolean mask for faces.
  /// [scale]: Scale factor (Vector3) for each axis.
  ///
  /// Note: This operation SPLITS the selected faces from the rest of the mesh
  /// (duplicates vertices), similar to Blender's "Individual Origins" scaling.
  static GeoMesh scaleElements(
    GeoMesh mesh,
    List<bool> selection,
    Vector3 scale,
  ) {
    if (selection.length != mesh.faces.length) return mesh;
    if (!selection.contains(true)) return mesh;

    final newVertices = <Vector3>[];
    // Copy all original vertices first (as unselected faces still use them)
    for (int i = 0; i < mesh.vertexCount; i++) {
      newVertices.add(mesh.getVertex(i));
    }

    final newFaces = <GeoFace>[];

    for (int f = 0; f < mesh.faces.length; f++) {
      final face = mesh.faces[f];

      if (selection[f]) {
        // 1. Calculate Face Center
        final center = Vector3.zero();
        for (final idx in face.vertexIndices) {
          center.add(mesh.getVertex(idx));
        }
        center.scale(1.0 / face.vertexIndices.length);

        // 2. Duplicate Vertices & Scale
        final newIndices = <int>[];
        for (final idx in face.vertexIndices) {
          final originalPos = mesh.getVertex(idx);
          // Vector from center to vertex
          final delta = originalPos - center;
          // Apply scale
          final scaledDelta = Vector3(
            delta.x * scale.x,
            delta.y * scale.y,
            delta.z * scale.z,
          );

          final newPos = center + scaledDelta;
          newVertices.add(newPos);
          newIndices.add(newVertices.length - 1);
        }
        newFaces.add(GeoFace(newIndices));
      } else {
        // Keep original face
        newFaces.add(face);
      }
    }

    // Rebuild Float32List
    final newFloatList = Float32List(newVertices.length * 3);
    for (int i = 0; i < newVertices.length; i++) {
      final v = newVertices[i];
      newFloatList[i * 3 + 0] = v.x;
      newFloatList[i * 3 + 1] = v.y;
      newFloatList[i * 3 + 2] = v.z;
    }

    // Build Colors (Copy for now)
    final newColors = Int32List(newVertices.length);
    if (mesh.colors.isNotEmpty) {
      for (int i = 0; i < mesh.colors.length; i++) {
        if (i < newColors.length) newColors[i] = mesh.colors[i];
      }
    }

    return GeoMesh(vertices: newFloatList, colors: newColors, faces: newFaces);
  }

  /// Subdivides the mesh by splitting edges and faces (Linear Interpolation).
  ///
  /// [level]: Number of subdivision iterations.
  static GeoMesh subdivideMesh(GeoMesh mesh, int level) {
    if (level < 1) return mesh;

    GeoMesh currentMesh = mesh;
    for (int i = 0; i < level; i++) {
      currentMesh = _subdivideOnce(currentMesh);
    }
    return currentMesh;
  }

  static GeoMesh _subdivideOnce(GeoMesh mesh) {
    final newVertices = <Vector3>[];
    // Copy existing vertices
    for (int i = 0; i < mesh.vertexCount; i++) {
      newVertices.add(mesh.getVertex(i));
    }

    // Map Edge (v1-v2) -> Midpoint Index
    final edgeToMidpoint = <String, int>{};
    String getEdgeKey(int a, int b) => a < b ? '$a-$b' : '$b-$a';

    // 1. Calculate and Create Midpoints for All Edges
    for (final face in mesh.faces) {
      final indices = face.vertexIndices;
      for (int i = 0; i < indices.length; i++) {
        final a = indices[i];
        final b = indices[(i + 1) % indices.length];
        final key = getEdgeKey(a, b);

        if (!edgeToMidpoint.containsKey(key)) {
          final va = mesh.getVertex(a);
          final vb = mesh.getVertex(b);
          final mid = (va + vb) * 0.5;
          newVertices.add(mid);
          edgeToMidpoint[key] = newVertices.length - 1;
        }
      }
    }

    final newFaces = <GeoFace>[];

    // 2. Split Faces (Quad based)
    for (final face in mesh.faces) {
      final indices = face.vertexIndices;
      // Calculate Face Center
      final center = Vector3.zero();
      for (final idx in indices) center.add(mesh.getVertex(idx));
      center.scale(1.0 / indices.length);

      newVertices.add(center);
      final centerIdx = newVertices.length - 1;

      // Create new Quads for each corner
      for (int i = 0; i < indices.length; i++) {
        final current = indices[i];
        final prev = indices[(i - 1 + indices.length) % indices.length];
        final next = indices[(i + 1) % indices.length];

        final edgePrevMid = edgeToMidpoint[getEdgeKey(prev, current)]!;
        final edgeNextMid = edgeToMidpoint[getEdgeKey(current, next)]!;

        // Winding: edgePrevMid -> current -> edgeNextMid -> center ??
        // Original: prev -> current -> next
        // Quad at 'current':
        // edgePrevMid, current, edgeNextMid, center
        // Let's check winding order.
        // If CCW, edgePrevMid is "before" current on the edge ring?
        // Wait, edgePrevMid is on the edge (prev, current).
        // edgeNextMid is on the edge (current, next).
        // Quad: edgePrevMid -> current -> edgeNextMid -> center.
        // edgePrevMid->current follows original edge direction.
        // current->edgeNextMid follows original edge direction.
        // edgeNextMid->center goes IN.
        // center->edgePrevMid goes OUT.
        // Seems consistent with CCW.

        newFaces.add(GeoFace([edgePrevMid, current, edgeNextMid, centerIdx]));
      }
    }

    // 3. Rebuild Lists
    final newFloatList = Float32List(newVertices.length * 3);
    for (int i = 0; i < newVertices.length; i++) {
      final v = newVertices[i];
      newFloatList[i * 3 + 0] = v.x;
      newFloatList[i * 3 + 1] = v.y;
      newFloatList[i * 3 + 2] = v.z;
    }

    // Colors? Copy for now, new vertices get default/black/white or interpolate?
    // Interpolation would be better but simple copy (0) is safe prototype.
    final newColors = Int32List(newVertices.length);
    if (mesh.colors.isNotEmpty) {
      for (int i = 0; i < mesh.colors.length; i++) {
        if (i < newColors.length) newColors[i] = mesh.colors[i];
      }
    }

    return GeoMesh(vertices: newFloatList, colors: newColors, faces: newFaces);
  }

  /// Triangulates the mesh (converts all faces to triangles).
  /// Quads (v0, v1, v2, v3) become (v0, v1, v2) and (v0, v2, v3).
  static GeoMesh triangulateMesh(GeoMesh mesh) {
    final newFaces = <GeoFace>[];

    for (final face in mesh.faces) {
      if (face.vertexIndices.length < 3) continue;

      if (face.vertexIndices.length == 3) {
        newFaces.add(face);
      } else {
        // Fan triangulation (v0 as pivot)
        final v0 = face.vertexIndices[0];
        for (int i = 1; i < face.vertexIndices.length - 1; i++) {
          final v1 = face.vertexIndices[i];
          final v2 = face.vertexIndices[i + 1];
          newFaces.add(GeoFace([v0, v1, v2]));
        }
      }
    }

    // Vertices and colors remain the same (assuming no new vertices needed for fan split).
    // Note: Attributes on face corners might need interpolation if we were doing more complex stuff,
    // but here we just reuse existing vertices.

    return GeoMesh(
      vertices: mesh.vertices, // Share buffer? Or copy?
      // GeoMesh constructor usually copies if passed list, or wraps.
      // If we want a new independent mesh, we might want to copy.
      // But typically geometry nodes create NEW objects.
      // Let's assume we can share the vertex buffer for memory efficiency
      // since we aren't modifying vertex positions, only topology.
      colors: mesh.colors,
      faces: newFaces,
    );
  }
}
