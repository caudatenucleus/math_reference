bl_info = {
    "name": "Antigravity Bridge",
    "blender": (3, 0, 0),
    "category": "Development",
}

import bpy
import json
import requests
import threading

# Property Group for UI settings
class AntigravitySettings(bpy.types.PropertyGroup):
    target_ip: bpy.props.StringProperty(
        name="Target IP",
        description="IP Address of the Flutter App",
        default="127.0.0.1"
    )
    auto_sync: bpy.props.BoolProperty(
        name="Auto Sync",
        description="Automatically push changes on update",
        default=False
    )

# The Operator that does the work
class APP_OT_PushMesh(bpy.types.Operator):
    bl_idname = "antigravity.push_mesh"
    bl_label = "Push Geometry"
    bl_description = "Send active mesh to Flutter App"

    def execute(self, context):
        obj = context.active_object
        if not obj or obj.type != 'MESH':
            self.report({'WARNING'}, "Active object is not a Mesh")
            return {'CANCELLED'}

        # Extract Geometry
        depsgraph = context.evaluated_depsgraph_get()
        obj_eval = obj.evaluated_get(depsgraph)
        mesh = obj_eval.to_mesh()

        vertices = []
        for v in mesh.vertices:
            vertices.extend([v.co.x, v.co.y, v.co.z])

        indices = []
        for p in mesh.loop_triangles:
            indices.extend([p.vertices[0], p.vertices[1], p.vertices[2]])
            
        payload = {
            "type": "mesh_update",
            "name": obj.name,
            "vertices": vertices,
            "indices": indices
        }
        
        # Cleanup temp mesh
        obj_eval.to_mesh_clear()

        # Send Data
        url = f"http://{context.scene.antigravity_settings.target_ip}:8080/push"
        
        def send_request():
            try:
                print(f"Sending to {url}...")
                response = requests.post(url, json=payload, timeout=2)
                if response.status_code == 200:
                    print("Success!")
                else:
                    print(f"Failed: {response.status_code}")
            except Exception as e:
                print(f"Connection Error: {e}")

        # Run in thread to not freeze UI
        threading.Thread(target=send_request).start()

        self.report({'INFO'}, f"Pushed {len(vertices)//3} verts to {url}")
        return {'FINISHED'}

# The UI Panel
class VIEW3D_PT_Antigravity(bpy.types.Panel):
    bl_space_type = 'VIEW_3D'
    bl_region_type = 'UI'
    bl_category = "Antigravity"
    bl_label = "Flutter Bridge"

    def draw(self, context):
        layout = self.layout
        settings = context.scene.antigravity_settings

        layout.prop(settings, "target_ip")
        layout.prop(settings, "auto_sync")
        layout.separator()
        layout.operator("antigravity.push_mesh", icon='EXPORT')

classes = (
    AntigravitySettings,
    APP_OT_PushMesh,
    VIEW3D_PT_Antigravity,
)

def register():
    for cls in classes:
        bpy.utils.register_class(cls)
    bpy.types.Scene.antigravity_settings = bpy.props.PointerProperty(type=AntigravitySettings)

def unregister():
    for cls in classes:
        bpy.utils.unregister_class(cls)
    del bpy.types.Scene.antigravity_settings

if __name__ == "__main__":
    register()
