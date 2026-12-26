"""Remington M31 (minghau, CC BY) -> assets/modelos/doze/doze.gltf. blender -b -P doze.py -- entrada.glb pasta
Cano para +X, origem no gatilho, nós Corpo e Bomba."""
import bpy,sys,math,mathutils
f,o=sys.argv[-2:]; bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f); V=mathutils.Vector
M=[x for x in bpy.data.objects if x.type=="MESH"]
def cen(x): return sum((x.matrix_world@V(c) for c in x.bound_box),V())/8
fica=[x for x in M if x.name.endswith(".001")]
for x in M: 
    if x not in fica: bpy.data.objects.remove(x,do_unlink=True)
g=next(x for x in fica if x.name.startswith("Cylinder021")); og=cen(g); xs=[(x.matrix_world@V(c)).x for x in fica for c in x.bound_box]; k=1.06/(max(xs)-min(xs))
T=mathutils.Matrix.Rotation(math.pi,4,"Z")@mathutils.Matrix.Scale(k,4)@mathutils.Matrix.Translation(-og)
for x in fica: m=T@x.matrix_world; x.parent=None; x.matrix_world=m; x.data=x.data.copy()
def junta(l,n):
    bpy.ops.object.select_all(action="DESELECT")
    for x in l: x.select_set(True)
    bpy.context.view_layer.objects.active=l[0]; bpy.ops.object.join() if len(l)>1 else None; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); l[0].name=n; l[0].data.name=n; b=[V(c) for c in l[0].bound_box]; print("PECA",n,[round(min(c[i] for c in b),3) for i in range(3)],[round(max(c[i] for c in b),3) for i in range(3)],len(l[0].data.polygons))
bo=[x for x in fica if x.name.startswith("Cylinder020")]; ca=[x for x in fica if x.name.startswith("Barrel")]; c=cen(ca[0]); print("CANO",c[:],[(ca[0].matrix_world@V(q)).x for q in ca[0].bound_box][:8:4]); junta([x for x in fica if x not in bo],"Corpo"); junta(bo,"Bomba")
for x in list(bpy.data.objects):
    if x.type!="MESH": bpy.data.objects.remove(x,do_unlink=True)
for i in bpy.data.images:
    if i.size[0]>2048: i.scale(2048,2048)
    print("IMG",i.name,i.size[:])
bpy.ops.export_scene.gltf(filepath=o+"/doze.gltf",export_format="GLTF_SEPARATE",export_image_format="JPEG",export_animations=False)
