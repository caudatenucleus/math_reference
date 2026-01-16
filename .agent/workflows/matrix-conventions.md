---
description: Matrix and Vector Math Conventions for Dart vector_math
---

# Matrix Conventions from Real-Time Rendering & Dart vector_math

## Key Facts (RTR 4th Edition + Dart vector_math)
1. **Storage**: `Matrix4` uses **column-major** order (same as OpenGL, RTR book)
2. **Vector Representation**: Vectors are **column vectors**
3. **Multiplication Order**: Matrix * Vector (M * V) - **post-multiplication**
4. **Transform Concatenation**: Right-to-left: transforms are applied from right to left

## Standard Rotation Matrices (RTR Equations 4.5-4.7)
```
Rx(φ) = | 1    0       0     0 |
        | 0  cos(φ) -sin(φ)  0 |
        | 0  sin(φ)  cos(φ)  0 |
        | 0    0       0     1 |

Ry(φ) = | cos(φ)  0  sin(φ)  0 |
        |   0     1    0     0 |
        |-sin(φ)  0  cos(φ)  0 |
        |   0     0    0     1 |

Rz(φ) = | cos(φ) -sin(φ)  0  0 |
        | sin(φ)  cos(φ)  0  0 |
        |   0       0     1  0 |
        |   0       0     0  1 |
```

## Transform Order Examples (RTR)
**Rotation around point p:** (RTR Eq 4.9)
```dart
// To rotate φ around z-axis with center at point p:
X = T(p) * Rz(φ) * T(-p)  // Read right-to-left:
// 1. Translate by -p (move p to origin)
// 2. Rotate by φ around z
// 3. Translate by p (move back)
```

**Model Matrix:**
```dart
// Standard model matrix: Translation * Rotation * Scale
modelMatrix = T * R * S  // Applied to point: T * R * S * point
```

## Coordinate System (Standard Convention)
- **X-axis**: Right (Red)
- **Y-axis**: Up (Green)
- **Z-axis**: Towards viewer in right-handed system (Blue)

## Euler Angle Extraction (RTR Eq 4.25)
From orthogonal matrix E:
```
h (head/yaw)  = atan2(-e20, e22)
p (pitch)     = arcsin(e21)
r (roll)      = atan2(-e01, e11)
```

## Common Pitfalls
1. **Wrong multiplication order**: `S * R * T` is WRONG, use `T * R * S`
2. **Row vector assumption**: Don't use V * M, use M * V
3. **Gimbal lock**: Occurs at p = ±π/2 with Euler angles
4. **Axis confusion**: Ry rotates around Y axis (vertical), affects X and Z
