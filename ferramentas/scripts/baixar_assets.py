"""Baixa modelos e texturas CC0 do Poly Haven e confere o md5 de cada arquivo."""
import json, hashlib, sys, pathlib, urllib.request
from concurrent.futures import ThreadPoolExecutor
RAIZ = pathlib.Path(__file__).resolve().parents[2] / "projeto" / "assets"
UA = {"User-Agent": "game-asset-downloader/1.0"}
MODELOS = {k: "1k" for k in """wheelchair_01 old_bed_frame medical_box vintage_crutches_01 old_gas_mask
metal_office_desk drawer_cabinet steel_frame_shelves_01 worn_metal_rack trashbag cardboard_box_01
mounted_fluorescent_lights caged_hanging_light industrial_wall_lamp power_box_01 utility_box_01
portable_generator ammo_box television_02 metal_trash_can korean_fire_extinguisher_01 security_camera_01
wall_clock modular_airduct_rectangular_01 painted_wooden_chair_01 WetFloorSign_01 clipboard street_rat
metal_stool_01 painted_wooden_cabinet old_military_crate chemistry_set small_lpg_tank propane_tank SchoolDesk_01 SchoolChair_01
standing_chalkboard_01 projector_screen wooden_bookshelf_worn book_encyclopedia_set_01 marble_bust_01
street_lamp_01 dead_tree_trunk vintage_microscope covered_car large_iron_gate""".split()}
MODELOS |= {k: "1k" for k in """CoffeeCart_01 street_lamp_02 modular_electricity_poles old_tyre plastic_crate_01 plastic_crate_02 wine_bottles_01 russian_food_cans_01 long_life_food metal_jerrycan plastic_jerrycan exterior_aircon_unit concrete_road_barrier fire_hydrant vintage_microwave multi_cleaner_bottle cleaner_tin_01 water_manhole_cover wooden_display_shelves_01 korean_public_payphone_01 bar_chair_round_01 modern_ceiling_lamp_01 trashbag spray_paint_bottles food_apple_01 croissant bananas compost_bags shrub_01 plastic_broom""".split()}
MODELOS["service_pistol"] = "2k"
MODELOS["bolt_action_rifle_7_62"] = "2k"
TEXTURAS = """worn_plaster_wall square_tiled_wall dirty_tiles old_linoleum_flooring_01 damaged_concrete_floor
cracked_concrete_wall rusty_painted_metal rusty_metal_02 fabric_leather_02 concrete_wall_006 worn_tile_floor
rough_plaster_broken rough_pine_door asphalt_02 asphalt_04 corrugated_iron_02 blue_metal_plate concrete_floor_worn_001 floor_tiles_06 painted_brick""".split()
def pega(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=90).read()
def salva(dest, info):
    if dest.exists() and hashlib.md5(dest.read_bytes()).hexdigest() == info["md5"]: return
    dados = pega(info["url"])
    assert hashlib.md5(dados).hexdigest() == info["md5"], dest
    dest.parent.mkdir(parents=True, exist_ok=True); dest.write_bytes(dados)
def seguro(base, rel):
    p = (base / rel).resolve(); assert p.is_relative_to(base.resolve()), rel
    return p
def modelo(par):
    n, res = par
    g = json.loads(pega("https://api.polyhaven.com/files/" + n))["gltf"][res]["gltf"]
    base = RAIZ / "modelos" / n
    salva(base / (n + ".gltf"), g)
    for rel, i in g["include"].items(): salva(seguro(base, rel), i)
def textura(n):
    f = json.loads(pega("https://api.polyhaven.com/files/" + n))
    for mapa, suf in (("Diffuse", "diff"), ("nor_gl", "nor"), ("arm", "arm")):
        salva(RAIZ / "texturas" / f"{n}_{suf}.jpg", f[mapa]["2k"]["jpg"])
with ThreadPoolExecutor(6) as ex:
    fs = [(m, ex.submit(modelo, m)) for m in MODELOS.items()] + [(t, ex.submit(textura, t)) for t in TEXTURAS]
    for n, f in fs:
        try: f.result()
        except Exception as e: print("FALHA", n, repr(e))
