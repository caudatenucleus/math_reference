# Antigravity Math Engine: Comprehensive Design Documentation
> **Version**: 4.0 (Consolidated)
> **Status**: FINAL
> **Scope**: Full Application Architecture (10x Detail)

## Overview
This document serves as the implementation bible for the Antigravity Math Engine. It details the architecture, data structures, rendering pipelines, and developer workflows required to build a "10x" comprehensive mathematical visualization platform.

---

# Part 1: Core Architecture & Infrastructure
> **Focus**: The "Kernel" of the application (Content, Labels, Shaders, Theme).
> **Status**: PRODUCTION-READY
> **Complexity**: High (Singleton Management, Dependency Injection)

## 1. Introduction
The Core layer (`lib/core`) provides the foundational services that all Feature Engines rely upon. It is designed to be:
*   **Agnostic**: Core services do not know about specific screens or routes.
*   **Singleton-based**: Most core services are accessed via lazy singletons (`static final instance`).
*   **Data-Driven**: Logic is generalized to handle data, rather than hardcoding content.
*   **Testable**: All core services expose standard interfaces that can be mocked.

---

## 2. The Content Registry System
**Path**: `lib/core/content/`

The **Content Registry** is the in-memory database of the application. Since the app does not use a local SQLite database or external API for its primary content, the Registry acts as the query engine for the static data structures.

### 2.1 Architecture Diagram
```mermaid
classDiagram
    class ContentRegistry {
        -Map<String, Subject> _subjects
        -Map<String, Section> _sectionIndex
        -Map<String, ContentBlock> _blockIndex
        +List<Subject> subjects
        +registerSubject(Subject)
        +search(String query) ContentSearchResult
        +filterByLabels(LabelFilter) List<ContentBlock>
        +breadcrumbForBlock(id) List<BreadcrumbItem>
        +getBlock(id) ContentBlock?
    }

    class ContentAdapter {
        +convert(NapkinChapter) Subject
        -inferBlockType(String)
        -extractTags(String)
        -validateIds(Subject)
    }

    class Subject {
        +String id
        +String title
        +String description
        +List<Section> sections
        +Map<String, dynamic> metadata
    }

    class Section {
        +String id
        +String title
        +String subtitle
        +List<ContentBlock> blocks
        +Subject parent
    }

    class ContentBlock {
        +String id
        +BlockType type
        +String content
        +String? visualizerId
        +List<String> tags
        +Section parent
    }

    ContentRegistry "1" *-- "*" Subject
    ContentRegistry "1" *-- "*" Section : Index
    ContentRegistry "1" *-- "*" ContentBlock : Index
    Subject "1" *-- "*" Section
    Section "1" *-- "*" ContentBlock
```

### 2.2 Detailed data Models

#### The `Subject` Model
Represents a rigorous mathematical field.
```dart
class Subject {
  final String id;          // e.g., 'topology'
  final String title;       // e.g., 'Topology & Geometry'
  final String description; // Brief overview
  final Color themeColor;   // Semantic color (e.g., Purple for Space)
  final IconData icon;      // UI Icon
  // ...
}
```

#### The `ContentBlock` Model
The atomic unit of information.
```dart
/// Defines how a block serves the narrative.
enum BlockType {
  theory,       // Standard text
  definition,   // Formal definition (Cyan box)
  theorem,      // Formal statement (Purple box)
  proof,        // Collapsible proof section
  example,      // Concrete walkthrough
  visualizer,   // Interactive widget embedding
  historical,   // Historical context note
  axiom         // Foundational truth
}

class ContentBlock {
  final String id;
  final BlockType type;
  final String content;       // Markdown/LatEx source
  final List<String> labels;  // Search tags
  final String? visualizerId; // If type == visualizer
  
  // Computed properties
  bool get hasMath => content.contains(r'$');
  bool get isInteractive => type == BlockType.visualizer;
}
```

### 2.3 ContentAdapter: The Ingestion Pipeline
The `ContentAdapter` is responsible for transforming the "Author-Friendly" format (`NapkinChapter`) into the "System-Friendly" format (`Subject`).

**Algorithm: `initializeFromNapkinData()`**
1.  **Iterate** through static `NapkinData.chapters`.
2.  **Transform** `NapkinChapter` -> `Subject`.
    *   Map `chapters` -> `sections`.
    *   Map `items` -> `blocks`.
3.  **Auto-Tagging**:
    *   If block text starts with "Definition:", set type to `BlockType.definition`.
    *   If block text starts with "Theorem:", set type to `BlockType.theorem`.
4.  **Index Construction**:
    *   Populate `_subjects` map.
    *   Populate `_sectionIndex` map (O(1) lookup).
    *   Populate `_blockIndex` map (O(1) lookup).
5.  **Validation**:
    *   Ensure no duplicate IDs exist.
    *   Ensure all `visualizerId`s referenced exist in `VisualizerRegistry`.

### 2.4 Search Algorithm
The search implementation in `ContentRegistry.search(String query)` is a **Linear Scan with Heuristic Scoring**.

**Performance Note**: With < 10,000 blocks, a full linear scan takes < 5ms in Dart AOT, which is acceptable for UI "search-as-you-type".

```dart
ContentSearchResult search(String query) {
  final q = query.toLowerCase().trim();
  if (q.isEmpty) return ContentSearchResult.empty();

  final results = ContentSearchResult();

  // 1. Subject Scan (High Priority)
  for (var s in _subjects.values) {
    if (s.title.toLowerCase().contains(q)) {
      results.subjects.add(s);
    }
  }

  // 2. Section Scan
  for (var sec in _sectionIndex.values) {
    if (sec.title.toLowerCase().contains(q)) {
      results.sections.add(sec);
    }
  }

  // 3. Block Scan (The heavy part)
  for (var b in _blockIndex.values) {
    int score = 0;
    
    // Direct Title Match
    if (b.title?.toLowerCase().contains(q) == true) score += 10;
    
    // Content Match
    if (b.content.toLowerCase().contains(q)) score += 1;
    
    // Tag Match
    if (b.labels.any((l) => l.contains(q))) score += 5;

    if (score > 0) {
      results.blocks.add(RankedBlock(block: b, score: score));
    }
  }

  // Sort by relevance
  results.blocks.sort((a, b) => b.score.compareTo(a.score));
  return results;
}
```

---

## 3. The Label System
**Path**: `lib/core/labels/`

The Label System provides **Orthogonal Navigation**. While the Content Registry provides *Hierarchical* navigation (Groups -> Subgroups -> Theorems), the Label System allows *Concept* navigation (All Theorems, All Geometry).

### 3.1 Data Model
*   **`Label`**:
    *   `id`: Unique string (e.g., `type_theorem`, `subject_topology`).
    *   `category`: Enum (`subject`, `section`, `objectType`, `researcher`, `award`, `problem`).
    *   `color`: For UI tags.
    *   `icon`: `IconData` or SVG asset path.

### 3.2 Deep Tagging Logic (The Bubbling Algorithm)
Navigation often requires finding context. `ContentRegistry.getDeepLabelsForBlock(id)` implements a recursive tag collector.

**Scenario**: User is looking at "Cayley Graphs".
*   **Block Tags**: `["graph", "visualizer"]`
*   **Parent Section**: "Group Theory Basics" -> Tags: `["groups", "algebra"]`
*   **Parent Subject**: "Algebra" -> Tags: `["math", "structure"]`

**Result**: An aggregated set for the UI to display:
`#graph #visualizer #groups #algebra #math #structure`

This means searching for "structure" will find the Cayley Graph block, even if the block itself doesn't say "structure".

---

## 4. Shader Management System
**Path**: `lib/core/shaders/`

This subsystem bridges Flutter's high-level Widget tree with the low-level `dart:ui.FragmentProgram` API.

### 4.1 ShaderManager (Singleton)
*   **Responsibility**: Cache management.
*   **Lifecycle**:
    *   `preloadAll()`: Called during `main.dart` initialization. Loads `.frag` assets asynchronously.
    *   `getShader(name)`: Synchronous fetch. Returns a *new* `FragmentShader` instance from the cached `FragmentProgram`. (Note: Shaders are disposable instances; Programs are the factories).

### 4.2 The "MathShaderPainter" Contract
To standardize how visualizers interact with shaders, `MathShaderPainter` enforces a uniform protocol. All GLSL shaders in the app (unless special cased) must accept these layout 0 inputs:

```glsl
// Standard Uniforms
layout(location = 0) uniform vec2 u_resolution; // Canvas Size
layout(location = 1) uniform float u_time;      // Animation Timer
layout(location = 2) uniform float u_zoom;      // Camera Zoom
layout(location = 3) uniform vec2 u_pan;        // Camera Pan
layout(location = 4) uniform vec3 u_color;      // Theme Color
layout(location = 5) uniform float u_param1;    // Generic Slot 1
layout(location = 6) uniform float u_param2;    // Generic Slot 2
```

This strict contract allows the `ShaderCanvas` widget to be generic—it doesn't need to know *which* shader it is running to pass the basic camera/time uniforms.

---

## 5. Theme System
**Path**: `lib/core/theme/`

The visual identity is strictly codified in `AppTheme`.

### 5.1 Color Semantics
We avoid "Random Colors". Colors have strict semantic meaning:
*   **Blue (`#3574F0`)**: Structure / Algebra / Groups.
*   **Purple (`#C77DBB`)**: Space / Topology / Geometry.
*   **Green (`#6A8759`)**: Analysis / Calculus / Change.
*   **Orange (`#CC7832`)**: Logic / Foundations / Algorithms.

### 5.2 "Cyberpunk Math" Aesthetic
The design language combines "IntelliJ New UI" (clean, flat, dark) with "Cyberpunk" (neon accents, glowing shaders).
*   **Surfaces**: Dark grey (`#2B2D30`), never black.
*   **Borders**: Thin (`1px`), subtle (`#4E5155`).
*   **Inputs**: Filled, no underline.

### 5.3 Typography scale
*   **`Inter`**: UI Elements (Buttons, Headers).
*   **`JetBrains Mono`**: Code blocks.
*   **`KaTeX` (via flutter_math_fork)**: Inline math equations.
    *   *Note*: We override the default KaTeX font to match the app's brightness, as default LaTeX is black-on-white.

---

# Part 2: App Shell & Navigation Architecture
> **Focus**: The container, layout, and global state management.
> **Status**: STABLE
> **Complexity**: Medium (Responsive Logic)

## 1. Introduction
The **App Shell** is the "Operating System" of the application. It provides the window chrome, manages windows/tabs, handles global keyboard shortcuts, and adapts the UI to different screen sizes.

It allows the user to:
*   Switch between "Modes" (Library vs. Geometry Nodes).
*   Manage a stack of "Tabs" (Content).
*   Toggle auxiliary panels (Search, Labels).
*   Maintain context (e.g., keeping a simulation running while reading documentation).

---

## 2. High-Level Layout
**Path**: `lib/screens/shell/app_shell.dart`

The shell uses a **Responsive Layout Strategy** that bifurcates based on width (`> 900px`).

### 2.1 Widget Tree Structure
```mermaid
graph TD
    Root[MathVisualizerApp] --> MultiProvider
    MultiProvider --> MaterialApp
    MaterialApp --> AppShell
    
    AppShell --> LayoutBuilder
    
    LayoutBuilder --"Width > 900"--> DesktopLayout
    DesktopLayout --> Row
    Row --> ActivityBar
    Row --> LibrarySidebar[Sidebar (Flexible)]
    Row --> ContentArea[Main Content (Expanded)]
    Row --> RightPanel[Auxiliary (Expanded)]
    
    LayoutBuilder --"Width < 900"--> MobileLayout
    MobileLayout --> Stack
    Stack --> ContentArea
    Stack --> OverlaySidebar
    Stack --> OverlayRightPanel
    Stack --> ActivityBar[Bottom/Side]
```

### 2.2 Breakpoint Logic
| Feature | Desktop (>900px) | Mobile (<900px) | Implementation Note |
| :--- | :--- | :--- | :--- |
| **Sidebar** | Pushes content (shrinks content width) | Overlays content (obscures content) | Uses `AnimatedContainer` for smooth open/close. |
| **3D Viewport** | Side-by-side with Reader | Fullscreen (Hides Reader) | `RightPanelMode.viewport` behaves differently. |
| **Tab Bar** | Full width, scrollable if needed | Compressed / Dropdown | `DefaultTabController` is not used; custom `TabBar`. |
| **Navigation** | Click to Select | Tap to Navigate | - |

---

## 3. Global State Machine (`ShellState`)
**Path**: `lib/screens/shell/state/shell_state.dart`

`ShellState` is the central nervous system. It is a `ChangeNotifier` singleton (accessed via `Provider` or static instance) that drives the entire UI.

### 3.1 State Models

#### A. Navigation Stack
The app implements a custom tab system akin to a code editor (VS Code), not a browser.
*   **`tabs`**: `List<ContentTab>` - Ordered list of open documents.
*   **`activeTabIndex`**: `int` - Pointer to the currently visible tab.
*   **`history` / `forwardHistory`**: `List<ContentTab>` - Browser-style back/forward logic.

#### B. Panel Modes
We use atomic Enums to prevent invalid states (e.g., Sidebar cannot be both "Library" and "Settings").
```dart
enum LeftSidebarMode {
  library,       // Standard file tree
  geometryNodes, // Tree of node graphs
  settings       // App config
}

enum RightPanelMode {
  none,          // Closed
  search,        // Global search results
  labels,        // Tag explorer
  viewport       // 3D Geometry Viewport
}
```

### 3.2 The `ShellState` Implementation
```dart
class ShellState extends ChangeNotifier {
  // Singleton
  static final ShellState _instance = ShellState._internal();
  factory ShellState() => _instance;

  // State
  final List<ContentTab> _tabs = [];
  int _activeTabIndex = -1;
  LeftSidebarMode _leftMode = LeftSidebarMode.library;
  RightPanelMode _rightMode = RightPanelMode.none;
  bool _isLeftSidebarOpen = true;

  // Actions
  void openTab(ContentTab tab) {
    // 1. Check for duplicates
    final existingIndex = _tabs.indexWhere((t) => t.id == tab.id);
    if (existingIndex != -1) {
      _activeTabIndex = existingIndex;
      notifyListeners();
      return;
    }

    // 2. Handle Preview Mode (VS Code Style)
    if (_tabs.isNotEmpty && _tabs[_activeTabIndex].isPreview) {
      _tabs[_activeTabIndex] = tab; // Replace
    } else {
      _tabs.add(tab); // Append
      _activeTabIndex = _tabs.length - 1;
    }
    
    // 3. Clear Future History
    _forwardHistory.clear();
    _history.add(tab);
    
    notifyListeners();
  }
}
```

---

## 4. Component Deep Dive

### 4.1 Activity Bar (`widgets/activity_bar.dart`)
*   **Role**: Context switcher.
*   **Behavior**:
    *   Clicking active icon -> Toggles sidebar visibility (Close).
    *   Clicking inactive icon -> Switches mode AND ensures sidebar is Open.
*   **Icons**:
    *   `library_books`: Content Library.
    *   `hub`: Geometry Nodes.
    *   `search`: Search Panel (Right side).
    *   `settings`: Application Settings.

### 4.2 Library Sidebar (`widgets/library_sidebar.dart`)
*   **Structure**: Recursive tree visualization of `ContentRegistry`.
*   **Performance Optimization**:
    *   **Problem**: Rendering 1000+ nodes with recursive `ExpansionTile` widgets is heavy.
    *   **Solution**: We flatten the tree into a `ListView.builder`.
    *   **Logic**:
        1.  `_visibleNodes` is a flat list of `TreeNode`.
        2.  When a node is "collapsed", its children are removed from the list.
        3.  Indent is rendered as `Padding(left: node.depth * 20)`.
        4.  This reduces the widget count from O(Total Nodes) to O(Visible Nodes).

### 4.3 Content Area (`widgets/content_area.dart`)
*   **Role**: Renders the `TabBar` header and the `IndexedStack` (or `PageView`) of tab bodies.
*   **Performance**: Uses `IndexedStack` to keep tabs alive in background (preserving scroll position).
    *   *Trade-off*: Higher memory usage vs. instant switching. Given text content is lightweight, this is acceptable.
    *   *Alternative*: `AutomaticKeepAliveClientMixin` with `PageView` was considered but `IndexedStack` handled complex `CustomPainter` state (WebGL context) better in early tests.

---

---

# Part 3: The Napkin Engine Internals
> **Focus**: The Encyclopedia Reader, Block Rendering, and Visualizer integration.
> **Status**: STABLE
> **Complexity**: High (Text Processing, Custom Rendering)

## 1. Introduction
The **Napkin Engine** (named after the project "Napkin") is the static content viewer of the application. It is capable of rendering a mix of:
*   Markdown-styled text.
*   LaTeX mathematics (Katex).
*   Interactive Flutter widgets (Visualizers).

It is designed to be **Data-Driven**: new content can be added purely by editing data files (`napkin_data.dart`), without touching UI code.

---

## 2. Rendering Pipeline
**Path**: `lib/screens/napkin/section_screen.dart`

The core reader is `SectionScreen`. It accepts a `NapkinSection` object (from `napkin_data.dart`) and renders it as a scrollable document.

### 2.1 The Block Architecture
Unlike a standard Markdown renderer that takes a single huge string, Napkin uses a **Block List** approach. This allows us to inject React-like components (Visualizers) between text paragraphs.

```dart
enum BlockType { 
  theory,       // Regular text p
  definition,   // Bordered Box (Cyan)
  theorem,      // Bordered Box (Purple)
  example,      // Indented Block
  visualizer,   // Full-width interactive widget
  note          // Warning/Info callout
}
```

The `SectionScreen.build()` method uses a `ListView.builder` that delegates to specific widget factories:
*   **`_TheoremBlock`**: Renders with a purple border (`AppTheme.accentPurple`) and "Theorem" header. 
*   **`_DefinitionBlock`**: Renders with a cyan border (`AppTheme.accentCyan`).
*   **`_VisualizerBlock`**: Lookups the widget registry.
*   **`LatexContent`**: The workhorse for text rendering.

### 2.2 LatexContent Widget (`core/widgets/latex_content.dart`)
This is a custom parser that splits a string into a list of widgets (`TextSpan`, `WidgetSpan`).

#### Parsing Grammar (Regex)
We use a specific precedence order to prevent collision between `*bold*` and `$math*math$`.

1.  **Display Math**: `r'\$\$(.*?)\$\$'` -> Renders centered `Math.tex`.
2.  **Inline Math**: `r'\$(.*?)\$'` -> Renders inline `Math.tex`.
3.  **Headers**: `r'^\*\*(.*?)\*\*$'` (Line start/end) -> H3 Style.
4.  **Bold**: `r'\*\*(.*?)\*\*'` -> `FontWeight.w700`.
5.  **Italic**: `r'_(.*?)_'` -> `FontStyle.italic`.

#### The Parser State Machine
```dart
List<InlineSpan> parse(String text) {
  final spans = <InlineSpan>[];
  // 1. Split by Display Math ($$...$$)
  final blocks = text.split(RegExp(r'\$\$'));
  
  for (int i = 0; i < blocks.length; i++) {
    if (i % 2 == 1) {
      // Odd indices are Math content
      spans.add(WidgetSpan(child: Math.tex(blocks[i], displayMode: true)));
    } else {
      // Even indices are Text content -> Process Inline Math
      spans.addAll(_parseInlineMath(blocks[i]));
    }
  }
  return spans;
}
```

---

## 3. Visualizer Registry System
**Path**: `lib/screens/napkin/visualizers/visualizer_registry.dart`

To keep the data layer (JSON-like Dart objects) serializable and decoupled from the UI, we reference visualizers by **String ID**.

### 3.1 Architecture
```mermaid
graph LR
    Data[NapkinData] -- "vid: 'group_cayley'" --> Reader[SectionScreen]
    Reader -- "get('group_cayley')" --> Registry[VisualizerRegistry]
    Registry -- "returns" --> Widget[VisualizeWrapper(CayleyGraphVisualizer)]
```

### 3.2 VisualizerWrapper
Every visualizer is wrapped in a standard container that provides controls and context.

**Responsibilities**:
1.  **Gesture Arbitration**: The Reader is a `ListView` (Vertical Scroll). The Visualizer might be a 3D Canvas (Pan/Zoom). The Wrapper listens for `PointerDown` and uses `NotificationListener` to disallow the parent ListView from stealing gestures if the user is interacting with the visualizer.
2.  **Theming**: Injects the current Section's accent color into the Visualizer's render context.
3.  **Error Handling**: If a Visualizer crashes, the Wrapper catches the exception and renders a "Broken Visualizer" placeholder instead of crashing the whole app.

---

## 4. Deep Linking & Scrolling
**Feature**: "Scroll to Block"

When a user searches for "Theorem 3.1", the app must navigate to the generic `SectionScreen` but then magically scroll to generic block #42.

### The implementation details
1.  **ID Assignment**: Every `ContentBlock` widget is assigned a `GlobalKey` which is stored in a Map `_blockKeys[blockId]`.
2.  **Post-Frame Callback**:
    The scroll cannot happen during `build()`. We use `SchedulerBinding.instance.addPostFrameCallback`.
    ```dart
    void _handleDeepLink() {
      final key = _blockKeys[widget.targetBlockId];
      if (key?.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.1 // Scroll until block is 10% from top
        );
      }
    }
    ```
3.  **Visualization Highlighting**: (Proposed) Flash the background of the target block yellow to draw attention.

---

# Part 4: Geometry Nodes Architecture
> **Focus**: Procedural Geometry, Node Graph Theory, Mesh Data Structures, and 3D Viewport Interaction.
> **Status**: PROTOTYPE (Core Graph working, GPU Render pending optimization)
> **Complexity**: Very High (3D Math, Graph Theory)

## 1. Overview
The **Geometry Nodes Engine** is the procedural backbone of the application.

> **Detailed Documentation**: See [Geometry Nodes Design Doc](geometry_nodes_design_doc.md) for full architecture.

It allows users to generate and manipulate 3D geometry...

**Key Difference from Blender**:
While Blender runs geometry nodes on the CPU (mostly) in C++, we run the logical graph in Dart but defer the heavy rendering to a custom "Software Vertex Shader" pipeline optimized for Dart's SIMD.

---

## 2. Core Data Structures (`geometry_context.dart`)

### 2.1 The GeoMesh (B-Rep)
To support complex modeling operations, we use a B-Rep (Boundary Representation) structure.

| Property | Type | Description |
| :--- | :--- | :--- |
| `vertices` | `Float32List` | Packed positions `[x, y, z, x, y, z...]`. Contiguous memory for SIMD. |
| `colors` | `Int32List` | Packed ARGB colors `[0xAARRGGBB...]`. |
| `faces` | `List<GeoFace>` | Topological definition of polygons. |

#### Why Float32List?
Dart's `Float32List` maps directly to C-style float arrays. This allows us to use `drawVertices` in `dart:ui` without data conversion.

### 2.2 Node Architecture
All nodes inherit from `GeometryNode`.

```mermaid
classDiagram
    class GeometryNode {
        +String id
        +List~NodeSocket~ inputs
        +List~NodeSocket~ outputs
        +execute(inputs) Future~dynamic~
    }
    class TransformNode {
        +execute()
    }
    GeometryNode <|-- TransformNode
```

#### Socket Types
*   `SocketType.geometry`: Carries `GeoMesh`.
*   `SocketType.vector`: Carries `Vector3` (`vector_math_64`).
*   `SocketType.float`: Carries `double`.

---

## 3. Graph Execution Model (Pull-Based DAG)
The graph utilizes **Lazy Evaluation**. Evaluation starts from the `GroupOutputNode` and recursively pulls data from dependencies.

### 3.1 The Algorithmic Pipeline
1.  **Trigger**: Viewport requests a frame.
2.  **Find Output**: Locate `GroupOutputNode`.
3.  **Recursive Pull (`evaluateNode`)**:
    ```dart
    Future<dynamic> evaluateNode(Node node) async {
      var inputValues = [];
      for (var socket in node.inputs) {
         if (socket.isConnected) {
            // RECURSION: Solve the dependency first
            var result = await evaluateNode(socket.connectedNode);
            inputValues.add(result);
         } else {
            inputValues.add(socket.defaultValue);
         }
      }
      // EXECUTE: Run the node's local logic
      return await node.execute(inputValues);
    }
    ```
4.  **Caching**: (Planned) Nodes cache their output based on input signatures to avoid re-calculating static branches.

### 3.2 Matrix Math (Transform Node)
The `TransformNode` is the bread and butter of manipulation.
It constructs a Model Matrix ($M$) from Translation ($T$), Rotation ($R$), and Scale ($S$).

$$ M = T \times R \times S $$

Where $R = R_z \times R_y \times R_x$ (Euler sequence ZYX).

**Operation**:
For each vertex $v$ in the input mesh:
$$ v' = M \times v $$
This is a destructive operation on the *cloned* vertex list (to preserve the upstream data).

---

## 4. The Rendering Pipeline (`gpu_renderer.dart`)
We implement a "Software Vertex Shader" in Dart.

### 4.1 Coordinate Spaces
1.  **Model Space**: Local coordinates of the cube.
2.  **World Space**: After `TransformNode` logic.
3.  **Camera Space**: Relative to eye.
4.  **Clip Space**: After Perspective Projection.
5.  **Screen Space**: Pixel coordinates $[0, width]$.

### 4.2 The Transformation Chain
For every vertex $v_{world}$:

1.  **View Matrix**: $V = \text{lookAt}(eye, target, up)$
2.  **Projection Matrix**: $P = \text{perspective}(fov, aspect, near, far)$
3.  **Clip Coordinate**: $v_{clip} = P \times V \times v_{world}$
4.  **Perspective Divide**: $v_{ndc} = v_{clip}.xyz / v_{clip}.w$
5.  **Viewport Transform**:
    $$ x_{screen} = (v_{ndc}.x + 1) * 0.5 * width $$
    $$ y_{screen} = (1 - v_{ndc}.y) * 0.5 * height $$

**Optimization**:
We precompute $M_{vp} = P \times V$ once per frame using `Matrix4.multiply` to reduce per-vertex operations.

---

## 5. Viewport & Interaction (`geometry_render_tab.dart`)

### 5.1 Orbit Camera System
The camera uses **Spherical Coordinates** for smooth orbiting.

**Math definition**:
*   $r$: Radius (Zoom level)
*   $\theta$: Polar angle (Up/Down)
*   $\phi$: Azimuth angle (Left/Right)

$$ x = r \sin\theta \sin\phi $$
$$ y = r \cos\theta $$
$$ z = r \sin\theta \cos\phi $$

**Interaction Mapping**:
*   `onPanUpdate`: $\Delta x \to \Delta \phi$, $\Delta y \to \Delta \theta$.
*   `onScaleUpdate`: `scale` $\to r$.

### 5.2 The "G/R/S" Modal System
Blender-style modal operators.

1.  **Press G**: Enter "Grab Mode".
2.  **Mouse Move**:
    *   Project Mouse $\Delta$ onto Camera Up/Right vectors.
    *   Add result to Object Position.
3.  **Constraint Keys (X/Y/Z)**:
    *   If 'X' pressed, project movement ONLY onto world X axis.
    *   `dot(moveDelta, unitX) * unitX`.
4.  **Click / Enter**: Confirm.
5.  **Right Click / Esc**: Cancel (Reset to initial state).

---

# Part 5: Course & Curriculum System
> **Focus**: Pedagogical Structure, Module Hierarchy, and Progress Tracking.
> **Status**: DRAFT (Data Models exists, UI exists, Persistence pending)
> **Complexity**: Medium (Data Structures)

## 1. Introduction
The **Course System** transforms the static encyclopedic content of the Napkin Project into a structured, pedagogical journey. It breaks down complex mathematical topics into digestible "Modules" organized into broad "Parts," mirroring the structure of Evan Chen's *Infinite Napkin*.

---

## 2. Curriculum Data Model (`models/learning/course_module.dart`)
The curriculum is strictly hierarchical, ensuring a logical flow from foundational definitions to advanced theorems.

### 2.1 Hierarchy Levels
1.  **Part**: The highest level of organization (e.g., "Part I: Groups", "Part IV: Linear Algebra"). A Part represents a semester's worth of content.
2.  **Module (Chapter)**: A specific topic within a Part (e.g., "Subgroups", "Eigenvalues"). This aligns with *Napkin* chapters.
3.  **Interactive Example**: Atomic learning units within a module (e.g., "Cayley Graph Visualizer").

### 2.2 The `CourseModule` Class
```dart
class CourseModule {
  final String id;              // Unique identifier (e.g., "chapter_1_part_2")
  final String title;           // Display title
  final String description;     // Brief summary
  final String napkinChapter;   // Reference to original text (e.g., "Ch 1.4")
  final String? princetonReference; // Cross-ref to Princeton Companion
  final ModuleDifficulty difficulty; // beginner, intermediate, advanced
  final List<InteractiveExample> examples; // Embedded interactive widgets
  
  // Hierarchy Metadata
  final String partId;          // e.g., "I"
  final String partTitle;       // e.g., "Groups"
  final int chapterIndex;       // Ordering index (1-based)
}

enum ModuleDifficulty {
  beginner,     // Green
  intermediate, // Orange
  advanced,     // Red
  research      // Purple (Unsolved/Active)
}
```

---

## 3. UI Architecture
The UI is designed to feel like a "streaming service for math," utilizing rich cards, gradients, and progress indicators rather than a dry list of files.

### 3.1 `CourseScreen` (The Library)
*   **Role**: Entry point. Displays all available **Parts**.
*   **Logic**: Aggregates the flat list of modules into groups based on `partId`.
*   **Visuals**: Large, colorful cards (`_PartCard`) with completion statistics (planned).

### 3.2 `PartScreen` (The Playlist)
*   **Role**: Displays the ordered list of **Modules** within a selected Part.
*   **Visuals**: A vertical timeline-style list.
    *   **Watermark**: Large background numbers (01, 02) indicate sequence.
    *   **Badges**: Difficulty and "Play" icons.
*   **Interaction**: Tapping a module attempts to open the `TopicViewer`.

---

## 4. Progress System (Proposed Architecture)
*Note: The current implementation uses a static registry. The following details the designed Architecture for Phase 5 implementation.*

To track user learning, a `ProgressService` will be introduced.

### 4.1 Data Persistence
We will use a local key-value store (e.g., `SharedPreferences` or `Hive`) to persist user state.

**JSON Schema:**
```json
{
  "user_id": "local_v1",
  "xp": 1250,
  "streak_days": 5,
  "last_login": "2024-03-20T10:00:00Z",
  "unlocked_parts": ["I", "II"],
  "completed_modules": [
    "chapter_1_part_1", 
    "chapter_1_part_2"
  ],
  "quiz_scores": {
    "quiz_subgroups": 85,
    "quiz_homomorphisms": 92
  },
  "visualizer_interactions": {
    "cayley_graph": 5 // Times played
  }
}
```

### 4.2 The `ProgressService` Implementation
A Singleton service (`ChangeNotifier`) that the UI listens to.

```dart
class ProgressService extends ChangeNotifier {
  static const int XP_MODULE_COMPLETE = 100;
  static const int XP_VISUALIZER_PLAY = 20;

  // Local State
  int _xp = 0;
  final Set<String> _completedModules = {};

  // Business Logic: Locking
  bool isLocked(String partId, int chapterIndex) {
    if (chapterIndex == 0) return false; // First chapter always open
    
    // Previous chapter in same part must be done
    // We construct the previous ID: "chapter_{N-1}_part_{P}"
    // Note: This relies on naming conventions or looking up the module list.
    final prevModule = _lookupModule(partId, chapterIndex - 1);
    return !_completedModules.contains(prevModule.id);
  }

  // Business Logic: Completion
  Future<void> completeModule(String moduleId) async {
    if (_completedModules.contains(moduleId)) return;
    
    _completedModules.add(moduleId);
    _xp += XP_MODULE_COMPLETE;
    
    await _saveToDisk();
    notifyListeners();
  }
}
```

### 4.3 Gamification Algorithm
*   **Leveling Curve**: $L = \sqrt{XP / 100}$. Simple quadratic curve.
*   **Streaks**: 
    *   If `last_login` < 24h ago -> No change (Streak active).
    *   If 24h < `last_login` < 48h -> `streak_days++`.
    *   If `last_login` > 48h -> `streak_days = 0`.

---

## 5. Workflow: Adding a New Course
1.  **Define Content**: Create `ContentBlock`s in `napkin_data.dart` with the educational text/LaTeX.
2.  **Define Module**: Instantiate a `CourseModule` in `CourseScreen._modules`.
    *   Link it to the `napkinChapter` reference.
    *   Assign it to a `partId` ("Groups", "Topology", etc.).
    *   Set the `themeColor` to match the Part's aesthetic.
3.  **Attach Interactivity**: Create specific `InteractiveExample` definitions (e.g., `ExampleType.cayleyGraph`) and add them to the module's `examples` list.
4.  **Register Visualizer**: If the example requires a custom widget, register it in `VisualizerRegistry` (see Phase 3).

---

# Part 6: Rendering Pipeline & Shaders
> **Focus**: Custom Painting, Hardware-Accelerated Shaders, and the Hybrid Rendering Engine.
> **Status**: PRODUCTION-READY
> **Complexity**: High (GLSL, Low-level Canvas API)

## 1. Introduction
The **Rendering Pipeline** is the visual heart of the application, responsible for delivering 60 FPS animations and "10x" aesthetics. It employs a **Hybrid Rendering Strategy**, combining standard Flutter widgets for UI with low-level `CustomPainter` and specialized Fragment Shaders (GLSL) for the mathematical content.

---

## 2. The Hybrid Pipeline Architecture

### 2.1 Layer Composition
The application renders in distinct layers to balance performance and visual fidelity. We use a `Stack` of `RepaintBoundary` widgets to isolate invalidations.

```mermaid
graph TD
    Root[Screen] --> Layer1
    Root --> Layer2
    Root --> Layer3
    
    subgraph Layer1 [Background Layer]
        S[ShaderCanvas] -- "Executes GLSL" --> GPU
    end
    
    subgraph Layer2 [Geometry Layer]
        M[GeometryPainter] -- "Draws Meshes" --> Canvas
    end
    
    subgraph Layer3 [UI Overlay]
        W[Flutter Widgets] -- "Text/Buttons" --> Skia
    end
```

### 2.2 Why Hybrid?
*   **Pure Flutter Widgets**: Too slow for 10,000 triangles (DOM-heavy).
*   **Pure OpenGL (Impeller)**: Too hard to build complex UI (Buttons, Text inputs).
*   **Hybrid**: 
    *   3D Math = `CustomPainter` (Fast, immediate mode).
    *   Backgrounds = `FragmentShader` (Pixel-perfect).
    *   Controls = `Widgets` (Accessible, stateful).

---

## 3. Shader System (`core/shaders/shader_manager.dart`)
We use the Flutter 3.0+ Fragment Shader API (`dart:ui.FragmentProgram`) to run GLSL code directly on the Skia/Impeller backend.

### 3.1 Bioluminescent Shader (`bioluminescent.frag`)
This shader creates the signature "Cyberpunk Math" look. It uses Signed Distance Fields (SDF) and Domain Warping.

```glsl
// assets/shaders/bioluminescent.frag
#include <flutter/runtime_effect.glsl>

uniform vec2 u_resolution;
uniform float u_time;
uniform vec3 u_color;

// Simplex Noise Function (Simplified)
float noise(vec3 p) { ... }

void main() {
    vec2 uv = FlutterFragCoord().xy / u_resolution;
    
    // 1. Create flowing coordinate system
    vec2 p = uv * 2.0 - 1.0;
    p += vec2(sin(u_time * 0.1), cos(u_time * 0.15));
    
    // 2. Domain Warping for "Liquid" look
    float n = noise(vec3(p * 5.0, u_time * 0.2));
    
    // 3. Glow calculation
    float glow = 0.05 / abs(length(p) - 0.5 + n * 0.2);
    
    // 4. Color mixing
    vec3 finalColor = u_color * glow * 2.0;
    
    FragColor = vec4(finalColor, 1.0);
}
```

### 3.2 Standard Uniforms
To allow shaders to react to the app state, we inject a standardized set of uniforms frame-by-frame:

| Index | Name | Type | Description |
| :--- | :--- | :--- | :--- |
| 0 | `u_resolution.x` | float | Canvas width |
| 1 | `u_resolution.y` | float | Canvas height |
| 2 | `u_time` | float | Animation elapsed seconds |
| 3 | `u_zoom` | float | Viewport zoom level |
| 4 | `u_pan.x` | float | Viewport X offset |
| 5 | `u_pan.y` | float | Viewport Y offset |
| 6-8 | `u_color` | vec3 | Theme accent color (RGB) |

---

## 4. Geometry Painter (`rendering/geometry_painter.dart`)
This crucial component bridges the gap between our `GeoMesh` data structure (Phase 4) and the user's screen.

### 4.1 Custom Painter Workflow
The `paint()` method is a critical hot path. It must execute in < 16ms.

1.  **Matrix Setup**: Calculates `ViewMatrix` (Camera) and `ProjectionMatrix` (FOV/Aspect).
2.  **Vertex Processing**:
    *   Transform World $(x,y,z)$ $\to$ Clip Space.
    *   Perform Perspective Divide ($1/w$).
    *   Map to Screen Coordinates $(px, py)$.
3.  **Rasterization Modes**:
    *   **Solid**: Uses `canvas.drawVertices` with `VertexMode.triangles`.
        *   *Optimization*: We pass the `Float32List` of vertices directly to Skia, avoiding Dart object allocation loop.
    *   **Wireframe**: Extracts edges from triangulation and draws lines.
    *   **Cyber**: A multi-pass approach (Solid Fill + Blur Glow + Bright Outline) to achieve the "Tron-like" look.

```dart
void paint(Canvas canvas, Size size) {
   final vertices = _computeScreenVertices(mesh, viewMatrix);
   final paint = Paint()
     ..shader = _getShader(u_time); // Use gradient shader
   
   canvas.drawVertices(vertices, BlendMode.srcOver, paint);
}
```

### 4.2 Interaction Feedback
*   **Gizmos**: Draws overlay geometry for Cameras, Lights, and the 3D Cursor. These are billboarded or wireframe shapes drawn *after* the main geometry.
*   **Selection**: If an object is selected, the painter adds an additional wireframe pass in a generic "Selection Orange" color ($#FF8800$).

---

## 5. Performance Considerations
*   **Batching**: `drawVertices` is preferred over looping `drawPath` for mesh data.
*   **Memoization**: The `GeometryPainter` uses `shouldRepaint` effectively.
    ```dart
    @override
    bool shouldRepaint(GeometryPainter oldDelegate) {
        // Only repaint if camera moved OR mesh geometry changed
        return oldDelegate.cameraSignature != cameraSignature ||
               oldDelegate.meshVersion != meshVersion;
    }
    ```
*   **GPU Offloading**: Heavy background effects are entirely GPU-bound via shaders, leaving the CPU free for the Dart VM and UI logic.

---

# Part 7: Developer Guide & Patterns
> **Focus**: Contributing, Architecture Patterns, and Content Pipeline.
> **Status**: LIVING DOCUMENT
> **Audience**: Contributors, Maintainers

## 1. Getting Started

### 1.1 Project Entry Point
The application starts at `lib/main.dart`, which initializes the core services in a strict order:
1.  `WidgetsFlutterBinding.ensureInitialized()`: Flutter setup.
2.  `ContentAdapter().initializeFromNapkinData()`: **Critical Step**. Reads the static `NapkinData` class and populates the global `ContentRegistry`. Without this, the app is empty.
3.  `ShaderManager.instance.preloadAll()`: Complies GLSL asynchronously.
4.  `runApp(MathVisualizerApp)`: Sets up the `MaterialApp` with `AppTheme.darkTheme`.
5.  `MultiProvider`: Injects global state providers like `NodeTree` (for Geometry Nodes) at the root level.

### 1.2 Core Dependencies
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `provider` | `^6.0.0` | State management (Singleton Services + Scoped View Models). |
| `flutter_math_fork` | `^0.7.2` | LaTeX rendering ($e^{i \pi} + 1 = 0$). |
| `vector_math` | `^2.1.4` | 3D mathematics (`Matrix4`, `Vector3`). |
| `graphview` | `^1.2.0` | Auto-layout for node graphs. |

---

## 2. Directory Structure
```
lib/
├── core/                  # Agnostic services
│   ├── content/           # Registry & Models
│   ├── labels/            # Tagging System
│   ├── shaders/           # GLSL Manager
│   └── theme/             # AppTheme & Colors
├── screens/               # Feature Engines
│   ├── shell/             # App Layout & State
│   ├── napkin/            # Encyclopedia Reader
│   │   └── visualizers/   # Interactive Widget Registry
│   ├── geometry_nodes/    # 3D Graph Engine
│   └── course/            # Curriculum UI
└── assets/
    └── shaders/           # .frag files
```

---

## 3. Workflow: Adding Mathematical Content

The primary way developers contribute is by adding content to the digital textbook.

**Step 1: Open `napkin_data.dart`**
Path: `lib/screens/napkin/data/napkin_data.dart`

**Step 2: Add a Subject (if needed)**
```dart
Subject(
  id: 'complex_analysis',
  title: 'Complex Analysis',
  sections: [ ... ],
)
```

**Step 3: Add a Section**
```dart
Section(
  id: 'holomorphic_functions',
  title: 'Holomorphic Functions',
  blocks: [ ... ],
)
```

**Step 4: Add Content Blocks**
Use the `ContentBlock` model to define the narrative flow.
*   **Text**: `BlockType.text`, standard markdown-like description.
*   **Definition**: `BlockType.definition`, creates a styled box ("Definition 1.2").
*   **Theorem**: `BlockType.theorem`, creates a highlight box.
*   **Visualizer**: `BlockType.visualizer`.
    *   *Param*: `visualizerId: 'complex_mapping'`.
    *   *Action*: Must register the corresponding widget in `VisualizerRegistry`.

---

## 4. Workflow: Creating a Visualizer

**Step 1: Create the Widget**
Create `lib/screens/napkin/visualizers/complex/complex_mapping_viz.dart`.
*   Extend `StatefulWidget`.
*   Use `CustomPainter` or `ShaderCanvas` for high performance.
*   **Tip**: Use `AppTheme.accentColor` for consistent aesthetics.

**Step 2: Register the Widget**
Open `lib/screens/napkin/visualizers/visualizer_registry.dart`.
Add to `_visualizers` map:
```dart
'complex_mapping': VisualizerInfo(
  title: 'Conformal Mapping',
  subtitle: 'Visualizing z^2',
  icon: Icons.grid_on,
  builder: (context) => const ComplexMappingViz(),
),
```

**Step 3: Embed in Content**
Add a `ContentBlock` with `visualizerId: 'complex_mapping'` in `napkin_data.dart`.

---

## 5. Troubleshooting / FAQ

| Issue | Symptom | Fix |
| :--- | :--- | :--- |
| **Missing Shader** | `Exception: Shader program 'foo' not found` | Add `.frag` file to `pubspec.yaml` under `ethers: shaders:` and run `flutter pub get`. |
| **Latex Parse Error** | `ParseError: Expected }` | Check your `NapkinData` strings. Ensure backslashes are escaped (`\\frac`) or use raw strings (`r'\frac'`). |
| **Navigation Loop** | App crashes on tab switch | Check `ShellState.openTab` for circular logic in `_history`. |
| **Blank Screen** | Viewport is black | Check `GeometryPainter`. If `mesh.vertices` is empty, nothing draws. Check `CubeNode` execution. |

---

## 6. Architecture Decisions Log (ADR)

*   **ADR-01**: Use `Provider` over `Riverpod` for simplicity in v1.
*   **ADR-02**: Use `IndexedStack` for Tabs to preserve WebGL contexts (destroying/recreating GL contexts is expensive).
*   **ADR-03**: Use `Float32List` everywhere for mesh data to prepare for FFI/WASM future.

# Part 8: Source Code Reference & API Listing
> **Focus**: Essential file content for offline reference and context.
> **Status**: AUTO-GENERATED

## 1. Core: Content Registry
**Path**: `lib/core/content/content_registry.dart`

```dart
import '../labels/label.dart';
import 'content_models.dart';

/// Central registry for all content in the application.
/// Provides search, filter, and navigation capabilities.
class ContentRegistry {
  static final ContentRegistry _instance = ContentRegistry._internal();
  factory ContentRegistry() => _instance;
  ContentRegistry._internal();

  final Map<String, Subject> _subjects = {};
  final Map<String, Section> _sections = {};
  final Map<String, ContentBlock> _blocks = {};

  /// All registered subjects
  List<Subject> get subjects =>
      _subjects.values.toList()..sort((a, b) => a.order.compareTo(b.order));

  /// All sections across all subjects
  List<Section> get allSections => _sections.values.toList();

  /// All content blocks across all subjects
  List<ContentBlock> get allBlocks => _blocks.values.toList();

  /// Register a subject with all its sections and blocks
  void registerSubject(Subject subject) {
    _subjects[subject.id] = subject;
    for (final section in subject.sections) {
      _sections[section.id] = section;
      for (final block in section.blocks) {
        _blocks[block.id] = block;
      }
    }
  }

  /// Register multiple subjects
  void registerAll(List<Subject> subjects) {
    for (final subject in subjects) {
      registerSubject(subject);
    }
  }

  /// Get subject by ID
  Subject? getSubject(String id) => _subjects[id];

  /// Get section by ID
  Section? getSection(String id) => _sections[id];

  /// Get content block by ID
  ContentBlock? getBlock(String id) => _blocks[id];

  /// Get all sections for a subject
  List<Section> sectionsForSubject(String subjectId) =>
      _sections.values.where((s) => s.subjectId == subjectId).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  /// Search all content by query
  ContentSearchResult search(String query) {
    if (query.isEmpty) {
      return ContentSearchResult(
        subjects: subjects,
        sections: allSections,
        blocks: allBlocks,
      );
    }

    final lowerQuery = query.toLowerCase();

    final matchingSubjects = _subjects.values
        .where(
          (s) =>
              s.name.toLowerCase().contains(lowerQuery) ||
              s.description.toLowerCase().contains(lowerQuery),
        )
        .toList();

    final matchingSections = _sections.values
        .where(
          (s) =>
              s.title.toLowerCase().contains(lowerQuery) ||
              (s.subtitle?.toLowerCase().contains(lowerQuery) ?? false),
        )
        .toList();

    final matchingBlocks = _blocks.values
        .where(
          (b) =>
              (b.title?.toLowerCase().contains(lowerQuery) ?? false) ||
              b.content.toLowerCase().contains(lowerQuery),
        )
        .toList();

    return ContentSearchResult(
      subjects: matchingSubjects,
      sections: matchingSections,
      blocks: matchingBlocks,
    );
  }

  /// Filter content by labels
  LabelFilterResult filterByLabels(LabelFilter filter) {
    final matchingBlocks = <ContentBlock>{};
    final matchingSections = <Section>{};
    final matchingSubjects = <Subject>{};

    for (final subject in subjects) {
      // Check if subject itself matches (Top-down inheritance)
      final subjectMatches = filter.matches(subject.allLabels);
      bool subjectHasMatchingChildren = false;

      for (final section in subject.sections) {
        // Section matches if it specifically matches OR if parent subject matched
        final sectionDirectMatch = filter.matches(section.allLabels);
        final sectionMatches = subjectMatches || sectionDirectMatch;
        bool sectionHasMatchingChildren = false;

        for (final block in section.blocks) {
          final blockDirectMatch = filter.matches(block.allLabels);
          final blockMatches = sectionMatches || blockDirectMatch;

          if (blockMatches) {
            matchingBlocks.add(block);
            sectionHasMatchingChildren = true;
          }
        }

        // Add section if it matches or contains matching blocks (Bottom-up context)
        if (sectionMatches || sectionHasMatchingChildren) {
          matchingSections.add(section);
          subjectHasMatchingChildren = true;
        }
      }

      // Add subject if it matches or contains matching content (Bottom-up context)
      if (subjectMatches || subjectHasMatchingChildren) {
        matchingSubjects.add(subject);
      }
    }

    return LabelFilterResult(
      subjects: matchingSubjects.toList(),
      sections: matchingSections.toList(),
      blocks: matchingBlocks.toList(),
    );
  }

  /// Get all blocks of a specific type
  List<ContentBlock> blocksOfType(BlockType type) =>
      _blocks.values.where((b) => b.type == type).toList();

  /// Get all visualizations
  List<ContentBlock> get visualizations =>
      blocksOfType(BlockType.visualization);

  /// Get all definitions
  List<ContentBlock> get definitions => blocksOfType(BlockType.definition);

  /// Get all theorems
  List<ContentBlock> get theorems => blocksOfType(BlockType.theorem);

  /// Get all formulas
  List<ContentBlock> get formulas => blocksOfType(BlockType.formula);

  /// Get all examples
  List<ContentBlock> get examples => blocksOfType(BlockType.example);

  /// Get the parent section for a block
  Section? parentSectionForBlock(String blockId) {
    for (final section in _sections.values) {
      if (section.blocks.any((b) => b.id == blockId)) {
        return section;
      }
    }
    return null;
  }

  /// Get the parent subject for a section
  Subject? parentSubjectForSection(String sectionId) {
    for (final subject in _subjects.values) {
      if (subject.sections.any((s) => s.id == sectionId)) {
        return subject;
      }
    }
    return null;
  }

  /// Get breadcrumb path for a block
  List<BreadcrumbItem> breadcrumbForBlock(String blockId) {
    final block = getBlock(blockId);
    if (block == null) return [];

    final section = parentSectionForBlock(blockId);
    if (section == null) return [];

    final subject = parentSubjectForSection(section.id);
    if (subject == null) return [];

    return [
      BreadcrumbItem(id: subject.id, name: subject.name, type: 'subject'),
      BreadcrumbItem(id: section.id, name: section.title, type: 'section'),
      BreadcrumbItem(
        id: block.id,
        name: block.title ?? block.type.displayName,
        type: 'block',
      ),
    ];
  }
}
```

## 2. Shell: Global State Machine
**Path**: `lib/screens/shell/state/shell_state.dart`

```dart
import 'package:flutter/material.dart';
import '../../../core/labels/label.dart';
import '../../../core/content/content_registry.dart';

enum LabelViewMode { full, cards, compact }

enum LeftSidebarMode { library, geometryNodes, settings }

class ShellState extends ChangeNotifier {
  // Singleton instance
  static final ShellState _instance = ShellState._internal();
  factory ShellState() => _instance;
  ShellState._internal();

  // Tab Management
  final List<ContentTab> _tabs = [];
  int _activeTabIndex = -1;

  List<ContentTab> get tabs => List.unmodifiable(_tabs);
  int get activeTabIndex => _activeTabIndex;
  ContentTab? get activeTab =>
      _activeTabIndex >= 0 && _activeTabIndex < _tabs.length
      ? _tabs[_activeTabIndex]
      : null;

  // Sidebar State
  bool _isSidebarOpen = false; // Library sidebar closed by default
  bool get isSidebarOpen => _isSidebarOpen;

  LeftSidebarMode _leftSidebarMode = LeftSidebarMode.library;
  LeftSidebarMode get leftSidebarMode => _leftSidebarMode;

  void setLeftSidebarMode(LeftSidebarMode mode) {
    if (_leftSidebarMode == mode && _isSidebarOpen) {
      return;
    }
    _leftSidebarMode = mode;
    if (!_isSidebarOpen) {
      _isSidebarOpen = true;
    }
    notifyListeners();
  }

  // Project View State
  final Set<String> _expandedNodes = {};
  Set<String> get expandedNodes => Set.unmodifiable(_expandedNodes);

  // Navigation History
  final List<ContentTab> _history = [];
  final List<ContentTab> _forwardHistory = [];

  bool get canGoBack => _history.length > 1;
  bool get canGoForward => _forwardHistory.isNotEmpty;

  // --- Actions ---

  void toggleSidebar() {
    _isSidebarOpen = !_isSidebarOpen;
    notifyListeners();
  }

  // Right Sidebar State
  RightPanelMode _rightPanelMode = RightPanelMode.viewport;
  RightPanelMode get rightPanelMode => _rightPanelMode;

  bool get isRightSidebarOpen => _rightPanelMode != RightPanelMode.none;

  // Label Selection State
  final Set<Label> _selectedLabels = {};
  Set<Label> get selectedLabels => Set.unmodifiable(_selectedLabels);

  void toggleLabel(Label label) {
    if (_selectedLabels.any((l) => l.id == label.id)) {
      _selectedLabels.removeWhere((l) => l.id == label.id);
    } else {
      _selectedLabels.add(label);
    }
    notifyListeners();
  }

  void openTab(ContentTab tab, {bool addToHistory = true}) {
    if (addToHistory) {
      if (_history.isNotEmpty && _history.last != tab) {
        _history.add(tab);
      } else if (_history.isEmpty) {
        _history.add(tab);
      }
      _forwardHistory.clear();
    }

    // Check if duplicate exists (by ID)
    final existingIndex = _tabs.indexWhere((t) => t.id == tab.id);
    if (existingIndex != -1) {
      _tabs[existingIndex] = tab.copyWith(isPreview: false);
      _activeTabIndex = existingIndex;
    } else {
      _tabs.add(tab.copyWith(isPreview: false));
      _activeTabIndex = _tabs.length - 1;
    }
    notifyListeners();
  }

  void openPreviewTab(ContentTab tab) {
    final existingIndex = _tabs.indexWhere((t) => t.id == tab.id);
    if (existingIndex != -1) {
      final wasPreview = _tabs[existingIndex].isPreview;
      _tabs[existingIndex] = tab.copyWith(isPreview: wasPreview);
      _activeTabIndex = existingIndex;
      notifyListeners();
      return;
    }

    final previewIndex = _tabs.indexWhere((t) => t.isPreview);
    if (previewIndex != -1) {
      _tabs[previewIndex] = tab.copyWith(isPreview: true);
      _activeTabIndex = previewIndex;
    } else {
      _tabs.add(tab.copyWith(isPreview: true));
      _activeTabIndex = _tabs.length - 1;
    }
    notifyListeners();
  }

  void setActiveTab(int index) {
    if (index >= 0 && index < _tabs.length) {
      _activeTabIndex = index;
      notifyListeners();
    }
  }

  void closeTab(String id) {
    final index = _tabs.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tabs.removeAt(index);
      if (_activeTabIndex >= _tabs.length) {
        _activeTabIndex = _tabs.length - 1;
      }
      notifyListeners();
    }
  }

  void goBack() {
    if (canGoBack) {
      final current = _history.removeLast();
      _forwardHistory.add(current);
      final previous = _history.last;
      openTab(previous, addToHistory: false);
    }
    notifyListeners();
  }

  void goForward() {
    if (canGoForward) {
      final next = _forwardHistory.removeLast();
      _history.add(next);
      openTab(next, addToHistory: false);
    }
    notifyListeners();
  }
}
```

## 3. Geometry Nodes: Context & Mesh
**Path**: `lib/screens/geometry_nodes/core/geometry_context.dart`

```dart
import 'dart:typed_data';
import 'dart:ui'; // For Offset
import 'package:flutter/foundation.dart';
import 'package:vector_math/vector_math_64.dart';
import 'concrete_nodes.dart';

/// Represents a single face (polygon) with N vertices.
class GeoFace {
  /// Indices into the vertex list for this face's corners (in order).
  final List<int> vertexIndices;

  const GeoFace(this.vertexIndices);

  /// Number of vertices/edges in this polygon.
  int get vertexCount => vertexIndices.length;

  /// Get edges as pairs of vertex indices.
  List<(int, int)> get edges {
    final edgeList = <(int, int)>[];
    for (int i = 0; i < vertexIndices.length; i++) {
      final a = vertexIndices[i];
      final b = vertexIndices[(i + 1) % vertexIndices.length];
      edgeList.add((a, b));
    }
    return edgeList;
  }
}

/// Represents a 3D geometry with vertices, edges, and polygon faces.
/// This is a Blender-style mesh representation, not GPU triangles.
class GeoMesh {
  /// Vertex positions: x, y, z triplets (Float32List for efficiency).
  final Float32List vertices;

  /// Per-vertex colors (ARGB format).
  final Int32List colors;

  /// Polygon faces (quads, triangles, n-gons).
  final List<GeoFace> faces;

  /// Triangulated indices for GPU rendering (generated from faces).
  Uint16List get indices => _triangulateForGPU();

  const GeoMesh({
    required this.vertices,
    required this.colors,
    required this.faces,
  });

  /// Get list of unique edges from all faces.
  List<(int, int)> get edges {
    final edgeSet = <String, (int, int)>{};
    for (final face in faces) {
      for (final edge in face.edges) {
        // Normalize edge order to avoid duplicates
        final key = edge.$1 < edge.$2
            ? '${edge.$1}-${edge.$2}'
            : '${edge.$2}-${edge.$1}';
        edgeSet[key] = edge;
      }
    }
    return edgeSet.values.toList();
  }

  /// Number of vertices in the mesh.
  int get vertexCount => vertices.length ~/ 3;

  /// Get a vertex position by index.
  Vector3 getVertex(int index) {
    final i = index * 3;
    return Vector3(vertices[i], vertices[i + 1], vertices[i + 2]);
  }

  /// Triangulate faces for GPU rendering (fan triangulation).
  Uint16List _triangulateForGPU() {
    final triangles = <int>[];
    for (final face in faces) {
      // Fan triangulation: vertex 0 connects to all others
      for (int i = 1; i < face.vertexCount - 1; i++) {
        triangles.add(face.vertexIndices[0]);
        triangles.add(face.vertexIndices[i]);
        triangles.add(face.vertexIndices[i + 1]);
      }
    }
    return Uint16List.fromList(triangles);
  }

  /// Creates a cube mesh with 8 vertices and 6 quad faces.
  factory GeoMesh.cube() {
    // 8 vertices of a unit cube centered at origin
    final vertices = Float32List.fromList([
      -1, -1, 1, // 0: front-bottom-left
      1, -1, 1, // 1: front-bottom-right
      1, 1, 1, // 2: front-top-right
      -1, 1, 1, // 3: front-top-left
      -1, -1, -1, // 4: back-bottom-left
      1, -1, -1, // 5: back-bottom-right
      1, 1, -1, // 6: back-top-right
      -1, 1, -1, // 7: back-top-left
    ]);

    // Per-vertex colors (ARGB)
    final colors = Int32List.fromList([
      0xFFFF0000, // Red
      0xFF00FF00, // Green
      0xFF0000FF, // Blue
      0xFFFFFF00, // Yellow
      0xFFFF00FF, // Magenta
      0xFF00FFFF, // Cyan
      0xFFFFFFFF, // White
      0xFF000000, // Black
    ]);

    // 6 quad faces (vertex indices in winding order)
    final faces = [
      GeoFace([0, 1, 2, 3]), // Front
      GeoFace([5, 4, 7, 6]), // Back
      GeoFace([4, 0, 3, 7]), // Left
      GeoFace([1, 5, 6, 2]), // Right
      GeoFace([3, 2, 6, 7]), // Top
      GeoFace([4, 5, 1, 0]), // Bottom
    ];

    return GeoMesh(vertices: vertices, colors: colors, faces: faces);
  }
}

/// A socket represents an input or output point on a node.
enum SocketType { geometry, float, vector, color }

class NodeSocket {
  final String id;
  final String name;
  final SocketType type;
  final bool isInput;
  dynamic value; // Default value if not connected

  NodeSocket({
    required this.id,
    required this.name,
    required this.type,
    required this.isInput,
    this.value,
  });
}

/// Abstract base class for all geometry nodes.
abstract class GeometryNode {
  final String id;
  final String name;
  final List<NodeSocket> inputs;
  final List<NodeSocket> outputs;
  Offset position = Offset.zero;

  GeometryNode({
    required this.id,
    required this.name,
    List<NodeSocket>? inputs,
    List<NodeSocket>? outputs,
  }) : inputs = inputs ?? [],
       outputs = outputs ?? [];

  Future<dynamic> execute(Map<String, dynamic> inputs);
}

/// The entire node graph structure.
class NodeTree extends ChangeNotifier {
  final Map<String, GeometryNode> nodes = {};
  final List<NodeLink> links = []; // Store connections between sockets

  NodeTree() {
    _initDefaultGraph();
  }

  void _initDefaultGraph() {
    // Create default Cube -> Transform -> Output
    final cube = CubeNode();
    final transform = TransformNode();
    final output = GroupOutputNode();

    // Add Nodes
    addNode(cube);
    addNode(transform);
    addNode(output);

    // Add Links
    addLink(cube.id, 'out_geo', transform.id, 'in_geo');
    addLink(transform.id, 'out_geo', output.id, 'in_geo');
  }

  void addNode(GeometryNode node) {
    nodes[node.id] = node;
    notifyListeners();
  }

  void clear() {
    nodes.clear();
    links.clear();
    notifyListeners();
  }

  void addLink(
    String fromNode,
    String fromSocket,
    String toNode,
    String toSocket,
  ) {
    links.add(NodeLink(fromNode, fromSocket, toNode, toSocket));
    notifyListeners();
  }
}

class NodeLink {
  final String fromNodeId;
  final String fromSocketId;
  final String toNodeId;
  final String toSocketId;

  const NodeLink(
    this.fromNodeId,
    this.fromSocketId,
    this.toNodeId,
    this.toSocketId,
  );
}
```

## 4. Shaders: Bioluminescent
**Path**: `assets/shaders/bioluminescent.frag`

```glsl
#version 460 core

// Bioluminescent Aesthetic Shader
// Creates flowing organic field lines with glowing particles

precision highp float;

layout(location = 0) out vec4 fragColor;

// Uniforms
layout(location = 0) uniform vec2 iResolution;
layout(location = 1) uniform float iTime;
layout(location = 2) uniform float u_zoom;
layout(location = 3) uniform vec2 u_pan;
layout(location = 4) uniform vec3 u_color;
layout(location = 5) uniform float u_field_strength;
layout(location = 6) uniform float u_flow_speed;

// Simplex noise for organic flow
vec3 mod289(vec3 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
vec2 mod289(vec2 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
vec3 permute(vec3 x) { return mod289(((x*34.0)+1.0)*x); }

float snoise(vec2 v) {
    const vec4 C = vec4(0.211324865405187, 0.366025403784439,
                        -0.577350269189626, 0.024390243902439);
    vec2 i  = floor(v + dot(v, C.yy));
    vec2 x0 = v - i + dot(i, C.xx);
    vec2 i1 = (x0.x > x0.y) ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
    vec4 x12 = x0.xyxy + C.xxzz;
    x12.xy -= i1;
    i = mod289(i);
    vec3 p = permute(permute(i.y + vec3(0.0, i1.y, 1.0)) + i.x + vec3(0.0, i1.x, 1.0));
    vec3 m = max(0.5 - vec3(dot(x0,x0), dot(x12.xy,x12.xy), dot(x12.zw,x12.zw)), 0.0);
    m = m*m; m = m*m;
    vec3 x = 2.0 * fract(p * C.www) - 1.0;
    vec3 h = abs(x) - 0.5;
    vec3 ox = floor(x + 0.5);
    vec3 a0 = x - ox;
    m *= 1.79284291400159 - 0.85373472095314 * (a0*a0 + h*h);
    vec3 g;
    g.x = a0.x * x0.x + h.x * x0.y;
    g.yz = a0.yz * x12.xz + h.yz * x12.yw;
    return 130.0 * dot(m, g);
}

// Fractal Brownian Motion for organic texture
float fbm(vec2 p) {
    float f = 0.0;
    float w = 0.5;
    for (int i = 0; i < 5; i++) {
        f += w * snoise(p);
        p *= 2.0;
        w *= 0.5;
    }
    return f;
}

// Vector field for DE visualization
vec2 vectorField(vec2 p) {
    // Example: Lorenz-like flow
    float dx = -p.y + p.x * 0.1;
    float dy = p.x - p.y * 0.1;
    return normalize(vec2(dx, dy) + 0.001);
}

void main() {
    // Normalize coordinates
    vec2 uv = (gl_FragCoord.xy * 2.0 - iResolution.xy) / min(iResolution.x, iResolution.y);
    uv = uv * u_zoom + u_pan;
    
    // Time with flow speed
    float t = iTime * u_flow_speed * 0.5;
    
    // Background gradient
    vec3 bg = mix(vec3(0.02, 0.02, 0.05), vec3(0.05, 0.02, 0.08), uv.y * 0.5 + 0.5);
    
    // Flowing noise field
    float noise1 = fbm(uv * 3.0 + vec2(t * 0.3, t * 0.2));
    float noise2 = fbm(uv * 5.0 - vec2(t * 0.2, t * 0.4));
    
    // Field lines based on vector field
    vec2 field = vectorField(uv * u_field_strength);
    float fieldLine = abs(sin(dot(uv, field) * 20.0 + t * 3.0));
    fieldLine = pow(fieldLine, 8.0);
    
    // Glowing particles
    float glow = 0.0;
    for (int i = 0; i < 8; i++) {
        float fi = float(i);
        vec2 particlePos = vec2(
            sin(t * 0.5 + fi * 1.7) * 0.8,
            cos(t * 0.4 + fi * 2.1) * 0.8
        );
        float dist = length(uv - particlePos);
        glow += 0.02 / (dist * dist + 0.01);
    }
    
    // Combine effects
    vec3 color = bg;
    
    // Add field lines with accent color
    color += u_color * fieldLine * 0.5 * u_field_strength;
    
    // Add flowing noise as subtle texture
    color += u_color * noise1 * 0.1;
    
    // Add glowing particles
    color += u_color * glow * 0.3;
    
    // Vignette
    float vignette = 1.0 - length(uv) * 0.4;
    color *= vignette;
    
    // Output with slight bloom
    fragColor = vec4(color, 1.0);
}
```
