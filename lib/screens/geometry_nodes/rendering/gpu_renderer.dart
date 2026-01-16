import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:vector_math/vector_math_64.dart';
import '../core/geometry_context.dart';
import '../core/concrete_nodes.dart';

// NOTE: This is a Reference Implementation assuming flutter_gpu availability.
// If the package is not present, this code serves as the architectural blueprint.
// import 'package:flutter_gpu/gpu.dart' as gpu;

/// Container for the GPU-ready data to render a mesh.
class RenderableMesh {
  /// GPU Device Buffer containing packed vertices (float32: x, y, z).
  // final gpu.DeviceBuffer vertexBuffer;
  final dynamic vertexBuffer; // MOCK

  /// Number of vertices in the buffer.
  final int vertexCount;

  /// Indices for wireframe lines (optional).
  // final gpu.DeviceBuffer? wireframeIndexBuffer;
  final dynamic wireframeIndexBuffer; // MOCK
  final int wireframeCount;

  RenderableMesh({
    required this.vertexBuffer,
    required this.vertexCount,
    this.wireframeIndexBuffer,
    this.wireframeCount = 0,
  });
}

class GpuRenderer {
  // Camera State
  Vector3 _cameraPosition = Vector3(6, 6, 6);
  Vector3 _cameraTarget = Vector3(0, 0, 0);
  final Vector3 _up = Vector3(0, 1, 0);
  double _fov = 60.0; // Degrees

  // gpu.RenderPipeline? _pipeline;
  dynamic _pipeline; // MOCK

  // Singleton instance
  static final GpuRenderer _instance = GpuRenderer._internal();
  factory GpuRenderer() => _instance;
  GpuRenderer._internal();

  void updateCamera({Vector3? position, Vector3? target, double? fov}) {
    if (position != null) {
      _cameraPosition = position;
    }
    if (target != null) {
      _cameraTarget = target;
    }
    if (fov != null) {
      _fov = fov;
    }
  }

  /// Initialize GPU resources (Shaders, Pipelines).
  Future<void> initialize() async {
    // final library = await gpu.ShaderLibrary.fromAsset(
    //   'assets/shaders/geometry_pass.shaderbundle',
    // );
    // if (library == null) return;

    // final vertexShader = library['geometry_pass.vert'];
    // final fragmentShader =
    //     library['geometry_pass.frag']; // Assuming a simple frag shader exists

    // if (vertexShader == null || fragmentShader == null) return;

    /* ... */
  }

  /// Uploads GeoMesh data to GPU buffers.
  RenderableMesh? uploadMesh(GeoMesh mesh) {
    if (mesh.vertices.isEmpty) {
      return null;
    }

    // 1. Create Vertex Buffer (Vertices only, packed Float32)
    // Vertices are already [x,y,z, x,y,z...] matches vec3 input
    // final vertexBuffer = gpu.gpuContext.createDeviceBufferWithCopy(
    //   ByteData.sublistView(mesh.vertices),
    // );

    if (mesh.vertices.isEmpty) {
      return null;
    } // wait I can't see the original line 91 well because it was commented out code?
    // Ah, lines 91: "if (vertexBuffer == null) return null;" was commented out.
    // But line 116 "if (_pipeline == null) return;" is active inside render method?
    // Wait, line 116 is commented out "// if (_pipeline == null) return;".
    // Keep looking.

    // Line 119: if (meshData == null) { return; } - OK
    // Line 124: if (gpuMesh == null) { return; } - OK
    // Line 159: // if (uniformBuffer == null) return; - Commented.

    // I need to be careful not to uncomment code or modify commented code unless necessary.
    // The lint might have flagged commented code if the parser is confused or if I missed a real one.
    // The files I read in Step 105:
    // Line 71: // if (vertexShader == null || fragmentShader == null) return; -> It is commented out!
    // Why did I think it needed fixing? The previous `lints` might have been from a file version where it wasn't commented or I am misinterpreting.
    // If it's commented out, the lint tool shouldn't report it.
    // Line 119, 124 have braces.

    // Maybe I should skip gpu_renderer.dart for now and re-verify if strict linting is actually failing on it.
    // Step 53 said "Fix Control Flow Blocks" with ID 7.
    // I'll check node_editor_screen.dart first which definitely has issues.

    // 2. Create Index Buffer (Triangles)
    // final indexBuffer = gpu.gpuContext.createDeviceBufferWithCopy(
    //   ByteData.sublistView(mesh.indices),
    // );

    // if (indexBuffer == null) return null; // Mock check

    return RenderableMesh(
      vertexBuffer: null, // MOCK
      vertexCount: mesh.vertexCount,
      // indexBuffer: indexBuffer,
      // indexCount: mesh.indices.length,
    );
    //   vertexBuffer: vertexBuffer,
    //   vertexCount: mesh.vertices.length ~/ 3,
    // );
  }

  /// Computes geometry and renders it using GPU commands.
  /// [texture] is the target RenderTexture.
  void render(ui.Canvas canvas, NodeTree tree, ui.Size size) async {
    // NOTE: We are mocking the sync execution here for the blueprint.
    // In reality, this happens inside a standard Flutter render pass or CustomPainter
    // that has access to the GPU context.

    if (_pipeline == null) {
      await initialize();
    }
    // if (_pipeline == null) return;

    final meshData = await computeGeometry(tree);
    if (meshData == null) {
      return;
    }

    final gpuMesh = uploadMesh(meshData);
    if (gpuMesh == null) {
      return;
    }

    // 3. Setup Matrices
    final viewMatrix = makeViewMatrix(_cameraPosition, _cameraTarget, _up);
    final projMatrix = makePerspectiveMatrix(
      radians(_fov),
      size.width / size.height,
      0.1,
      100.0,
    );
    // Model Matrix assumed Identity for world-space mesh (applied in nodes)
    final modelMatrix = Matrix4.identity();

    // Compute MVP on CPU once per object/frame
    final mvp = projMatrix * viewMatrix * modelMatrix;

    // 4. Create Uniform Buffer (std140: MVP + Color)
    // mat4 (64 bytes) + vec4 (16 bytes) = 80 bytes
    final uniformBytes = Float32List(20);

    // Store MVP (Column Major)
    for (int i = 0; i < 16; i++) {
      uniformBytes[i] = mvp[i];
    }

    // Store Color (Pad RGB to RGBA/vec4)
    uniformBytes[16] = 1.0; // R
    uniformBytes[17] = 0.5; // G
    uniformBytes[18] = 0.0; // B
    uniformBytes[19] = 1.0; // A

    // final uniformBuffer = gpu.gpuContext.createDeviceBufferWithCopy(
    //   ByteData.sublistView(uniformBytes),
    // );

    // if (uniformBuffer == null) return;

    // 5. Submit Draw Call (Conceptual API usage)
    // final commandBuffer = gpu.gpuContext.createCommandBuffer();
    // final renderPass = commandBuffer.createRenderPass(
    //   // target: renderTexture,
    //   // ... attachments ...
    //   gpu.RenderPassDescriptor(/*...*/),
    // );

    // renderPass.bindPipeline(_pipeline!);

    // // Bind Vertices
    // renderPass.bindVertexBuffer(
    //   gpu.BufferView(gpuMesh.vertexBuffer),
    //   3, // 3 floats per vertex component count? Or slot index?
    //   // API details vary, assuming slot 0 or attribute definition match
    // );

    // // Bind Uniforms
    // // Assuming slot 0 for our "PerFrameData" block
    // renderPass.bindUniform(
    //   gpu.UniformSlot(0), // Slot
    //   gpu.BufferView(uniformBuffer),
    // );

    // renderPass.draw(
    //   vertexCount: gpuMesh.vertexCount,
    //   instanceCount: 1,
    //   firstVertex: 0,
    //   firstInstance: 0,
    // );

    // commandBuffer.submit();
  }

  /// Computes the raw World Space geometry (or points) from the tree.
  Future<dynamic> computeGeometry(NodeTree tree) async {
    GeometryNode? outputNode;
    try {
      outputNode = tree.nodes.values.firstWhere((n) => n is GroupOutputNode);
    } catch (e) {
      return null;
    }
    return await _evaluateNode(outputNode, tree);
  }

  Future<dynamic> _evaluateNode(GeometryNode node, NodeTree tree) async {
    // print('Evaluating Node: ${node.name} (${node.id})');
    final Map<String, dynamic> computedInputs = {};

    for (var socket in node.inputs) {
      try {
        final link = tree.links.firstWhere(
          (l) => l.toNodeId == node.id && l.toSocketId == socket.id,
        );
        final sourceNode = tree.nodes[link.fromNodeId];
        if (sourceNode != null) {
          final sourceResult = await _evaluateNode(sourceNode, tree);
          computedInputs[socket.id] = sourceResult;
        }
      } catch (e) {
        // Not connected
        if (socket.value != null) {
          // print('  - Input ${socket.name}: Using socket constant: ${socket.value}');
          computedInputs[socket.id] = socket.value;
        } else {
          // print('  - Input ${socket.name}: NULL value');
        }
      }
    }

    // Debug specific node types
    if (node.name == 'Cube') {
      print(
        '[Debug] Executing Cube: SizeX=${computedInputs['size_x']} Y=${computedInputs['size_y']} Z=${computedInputs['size_z']}',
      );
    }

    return node.execute(computedInputs, EvaluationContext(tree: tree));
  }
}
