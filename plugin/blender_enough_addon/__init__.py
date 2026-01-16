bl_info = {
    "name": "Blender Enough (Mobile Bridge)",
    "author": "Antigravity",
    "version": (1, 0),
    "blender": (4, 0, 0),
    "location": "View3D > Sidebar > Mobile",
    "description": "Live Link to Flutter Engine",
    "category": "Development",
}

import bpy
import socket
import threading

# ------------------------------------------------------------------------
# Global State
# ------------------------------------------------------------------------
HOST = 'localhost'
PORT = 8080
CLIENT_SOCKET = None

def get_socket():
    global CLIENT_SOCKET
    if CLIENT_SOCKET is None:
        try:
            CLIENT_SOCKET = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            CLIENT_SOCKET.connect((HOST, PORT))
            print(f"Connected to {HOST}:{PORT}")
        except Exception as e:
            print(f"Connection Failed: {e}")
            CLIENT_SOCKET = None
    return CLIENT_SOCKET

def send_linin(code):
    s = get_socket()
    if s:
        try:
            s.sendall(code.encode('utf-8'))
        except:
            global CLIENT_SOCKET
            CLIENT_SOCKET = None # Reset on failure

# ------------------------------------------------------------------------
# Linin Generator
# ------------------------------------------------------------------------
def serialize_scene_to_linin():
    # Simple serializer: iterates objects and generates 'var x = Mesh...'
    # Assumes Y-up conversion: (x, z, -y)
    
    code = "// Generated from Blender\n"
    
    for obj in bpy.context.scene.objects:
        if obj.type == 'MESH':
            # Sanitize name
            safe_name = obj.name.replace(".", "_").lower()
            
            # Geometry
            code += f"var {safe_name} = Mesh.cube();\n" # Default primitive for now
            
            # Transform (Blender Z-up -> Engine Y-up)
            x, y, z = obj.location
            # Mapping: x->x, y->-z, z->y
            code += f"{safe_name}.pos = vec3({x:.2f}, {z:.2f}, {-y:.2f});\n"
            
            # Scale
            sx, sy, sz = obj.scale
            code += f"{safe_name}.scale = vec3({sx:.2f}, {sz:.2f}, {sy:.2f});\n"
            
    return code

# ------------------------------------------------------------------------
# Operators
# ------------------------------------------------------------------------
class WM_OT_ConnectMobile(bpy.types.Operator):
    bl_idname = "wm.connect_mobile_app"
    bl_label = "Connect to App"

    def execute(self, context):
        get_socket()
        return {'FINISHED'}

class WM_OT_PushScene(bpy.types.Operator):
    bl_idname = "wm.push_scene_mobile"
    bl_label = "Push Scene"

    def execute(self, context):
        code = serialize_scene_to_linin()
        send_linin(code)
        self.report({'INFO'}, "Scene Pushed to Mobile")
        return {'FINISHED'}

# ------------------------------------------------------------------------
# Panel
# ------------------------------------------------------------------------
class VIEW3D_PT_MobilePanel(bpy.types.Panel):
    bl_space_type = 'VIEW_3D'
    bl_region_type = 'UI'
    bl_category = 'Mobile'
    bl_label = "Blender Protocol"

    def draw(self, context):
        layout = self.layout
        layout.operator("wm.connect_mobile_app", icon='PLUGIN')
        layout.operator("wm.push_scene_mobile", icon='EXPORT')

# ------------------------------------------------------------------------
# Modal Operator for Live Link (Auto-Push)
# ------------------------------------------------------------------------
class WM_OT_LiveLinkMobile(bpy.types.Operator):
    bl_idname = "wm.live_link_mobile"
    bl_label = "Start Live Link"
    
    _timer = None

    def modal(self, context, event):
        if event.type == 'TIMER':
            # Simple polling-based push for demo logic. 
            # In production, use depsgraph listeners.
            if getattr(context.scene, "live_link_active", False):
                code = serialize_scene_to_linin()
                send_linin(code)
        
        return {'PASS_THROUGH'}

    def execute(self, context):
        wm = context.window_manager
        self._timer = wm.event_timer_add(0.1, window=context.window)
        context.window_manager.modal_handler_add(self)
        return {'RUNNING_MODAL'}

# ------------------------------------------------------------------------
# Registration
# ------------------------------------------------------------------------
classes = (
    WM_OT_ConnectMobile,
    WM_OT_PushScene,
    WM_OT_LiveLinkMobile,
    VIEW3D_PT_MobilePanel,
)

def register():
    for cls in classes:
        bpy.utils.register_class(cls)
    bpy.types.Scene.live_link_active = bpy.props.BoolProperty(name="Live Link")

def unregister():
    for cls in classes:
        bpy.utils.unregister_class(cls)
    del bpy.types.Scene.live_link_active

if __name__ == "__main__":
    register()
