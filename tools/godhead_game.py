"""Blender -b docs/modelos/Godhead-13-union-masa.blend --python tools/godhead_game.py"""
from pathlib import Path
import bpy

root = Path(__file__).resolve().parents[1]
scene = bpy.context.scene
scene.frame_set(133)
graph = bpy.context.evaluated_depsgraph_get()
bpy.ops.object.select_all(action='DESELECT')
atlas = next(i for i in bpy.data.images if 'iris' in i.name)
atlas.scale(384, 256)
materials = {}


def paint(name, color=None):
    if name not in materials:
        mat = bpy.data.materials.new(name)
        mat.use_nodes = True
        tree = mat.node_tree
        base = tree.nodes.get('Principled BSDF').inputs['Base Color']
        if color:
            base.default_value = (*color, 1)
        else:
            tex = tree.nodes.new('ShaderNodeTexImage')
            tex.image = atlas
            tree.links.new(tex.outputs[0], base)
        materials[name] = mat
    return materials[name]


for source in list(scene.objects):
    if source.type not in ('MESH', 'CURVE') or source.hide_render:
        continue
    obj = source.evaluated_get(graph)
    mesh = bpy.data.meshes.new_from_object(obj)
    mesh.transform(obj.matrix_world)
    ivory = 'Marfil' in source.name
    flesh = 'masa' in source.name
    if source.type == 'CURVE':
        mesh.materials[0] = paint('Oro', (1, .54, .09))
    else:
        mesh.materials[0] = paint('Perfil')
        if flesh:
            mesh.materials[1] = paint('Tejido', (.065, .08, .34))
        elif ivory:
            mesh.materials[1] = paint('Marfil', (.95, .8, .62))
        else:
            mesh.materials[1] = paint('Azul', (.025, .055, .35))
    while mesh.color_attributes:
        mesh.color_attributes.remove(mesh.color_attributes[0])
    part = bpy.data.objects.new(('White' if ivory else 'Blue') + ('Tissue' if flesh else 'Shell'), mesh)
    scene.collection.objects.link(part)
    part.select_set(True)
    simplify = part.modifiers.new('Facetas', 'DECIMATE')
    simplify.ratio = min(1, (360 if flesh else 460) / max(1, len(mesh.polygons)))
    for face in mesh.polygons:
        face.use_smooth = False
    print(source.name, part.name, len(mesh.polygons))

bpy.ops.export_scene.gltf(filepath=str(root/'game/godhead/oru.glb'), use_selection=True,
                          export_apply=True, export_animations=False, export_image_format='JPEG',
                          export_jpeg_quality=95)
