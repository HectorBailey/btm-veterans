"""The better weapons that ranks bring: writes mod/weapons/veterans.tdf and work/ladders.h. Run by build.sh.

A unit keeps its own weapon, with its range, aim and pace. When it has a rank, each shot is changed as it leaves the gun for one of the
weapons here (ranks.c), which goes on along the same path. So what counts here is how a shot looks, sounds, bursts and hurts.
The numbers of the game's own weapons are their ID keys.
"""
from pathlib import Path

# IDs that no weapon of the game has. Not 216 (Christmas), 233 and 234 (Factory roulette)
FREE = [163, 165, 167, 168, 169, 170, 173, 177, 182, 191, *range(217, 225), *range(228, 233), *range(235, 245), *range(247, 256), 129, 131, 132, 134, 137, 140, 142]
AIRCRAFT = """armthund armbrawl armpeep armfig armca armaca armatlas armpnix armhawk armlance armseap armsfig armsehak armcsa armawac
corfink corveng corvamp corhurc cortitan coraca corshad corape corca corvalk corseap corsfig corhunt corcsa corawac""".split()

BLAST = {"small": ("explode5", "h2oboom1", "lavasplashsm"), "light": ("explode4", "h2oboom1", "lavasplashsm"), "medium": ("explode3", "h2o", "lavasplash"),
         "large": ("explode2", "h2oboom2", "lavasplashlg"), "huge": ("nuke1", "h2oboom2", "lavasplashlg")}
SHELL, BALL, BIG = 0, 2, 3  # the pictures of a shell: 4, 6 and 12 pixels wide
weapons = {}


def weapon(name, damage, area, blast, start, hit, air=0, **keys):
    fx, water, lava = BLAST[blast]
    weapons[name] = (dict(name="Veteran's weapon", range=1000, areaofeffect=area, soundstart=start, soundhit=hit, explosiongaf="fx", explosionart=fx, waterexplosiongaf="fx",
                          waterexplosionart=water, lavaexplosiongaf="fx", lavaexplosionart=lava, **keys), {"default": damage, **({a: air for a in AIRCRAFT} if air else {})})


def shell(name, damage, area, blast, picture, start, hit="xplomed2"):
    weapon(name, damage, area, blast, start, hit, rendertype=4, color=picture, ballistic=1, turret=1, weaponvelocity=350, startsmoke=1)


def bolt(name, damage, area, blast, picture, start, hit="xplomed2"):
    weapon(name, damage, area, blast, start, hit, rendertype=4, color=picture, lineofsight=1, turret=1, weaponvelocity=350, startsmoke=1)


def beam(name, damage, colours, length, start, hit="lasrhit1", blast="small", kind=0):
    weapon(name, damage, 8 if blast == "small" else 16, blast, start, hit, rendertype=kind, beamweapon=1, lineofsight=1, turret=1, weaponvelocity=700, firestarter=60,
           color=colours[0], color2=colours[1], duration=length)


def rocket(name, damage, area, blast, model, start, hit="xplomed2", **keys):
    weapon(name, damage, area, blast, start, hit, rendertype=1, model=model, lineofsight=1, selfprop=1, smoketrail=1, smokedelay=".1", startsmoke=1, turret=1, weapontimer=5, firestarter=70, **keys)


# Plasma cannons, up to a Guardian's shot (360) for a Thud, and past it for what starts bigger
shell("C75", 75, 40, "medium", SHELL, "cannon1", "xplomed3")
shell("C110", 110, 48, "medium", BALL, "cannon2", "xplomed3")
shell("C200", 200, 56, "large", BALL, "cannhvy2")
shell("C300", 300, 64, "large", BIG, "cannhvy1")
shell("C360", 360, 64, "large", BIG, "cannhvy5")
shell("C450", 450, 72, "large", BIG, "cannhvy5")
shell("C650", 650, 90, "large", BIG, "cannhvy5", "xplolrg1")
shell("C1000", 1000, 100, "huge", BIG, "xplonuk4", "xplonuk1")
# the same for guns that shoot straight
bolt("S130", 130, 16, "medium", BALL, "cannhvy1")
bolt("S220", 220, 24, "medium", BALL, "cannhvy1")
bolt("S400", 400, 32, "large", BIG, "cannhvy5")
bolt("S600", 600, 40, "large", BIG, "cannhvy5", "xplolrg1")
bolt("S900", 900, 48, "large", BIG, "Krogun1", "xplolrg1")
# Lasers: red, green, then blue
LIME, GREEN, PALE, BLUE, WHITE = (84, 87), (96, 98), (90, 96), (144, 140), (255, 140)
beam("L15", 15, LIME, ".03", "lasrfir3")
beam("L25", 25, GREEN, ".05", "lasrfast")
beam("L40", 40, BLUE, ".07", "lasrhvy3")
beam("L55", 55, LIME, ".04", "lasrfir3")
beam("L90", 90, GREEN, ".06", "Lasrmas2")
beam("L150", 150, BLUE, ".08", "lasrhvy3")
beam("L85", 85, LIME, ".04", "lasrfir3")
beam("L135", 135, GREEN, ".06", "Lasrmas2")
beam("L220", 220, BLUE, ".1", "lasrhvy3", blast="light")
beam("L250", 250, PALE, ".06", "Lasrmas2")
beam("L360", 360, BLUE, ".09", "lasrhvy3", blast="light")
beam("L550", 550, WHITE, ".12", "annigun1", "xplolrg1", "medium")
beam("L800", 800, WHITE, ".15", "annigun1", "xplolrg1", "medium")
beam("Z250", 250, BLUE, "10", "lghthvy1", "lashit", "light", 7)
beam("Z360", 360, PALE, "10", "lghthvy1", "lashit", "medium", 7)
beam("Z540", 540, WHITE, "10", "lghthvy1", "xplomed2", "large", 7)
# E.M.G.s
bolt("E12", 12, 8, "small", 1, "armsml2", "lasrhit1")
bolt("E18", 18, 16, "light", BALL, "armsml3", "xplosml2")
bolt("E28", 28, 24, "medium", BIG, "canlite3", "xplosml2")
# Rockets, and missiles that follow aircraft
GUIDED = dict(guidance=1, tracks=1, turnrate=50000, tolerance=10000, weaponvelocity=660, startvelocity=450, weaponacceleration=154)
FREE_FLIGHT = dict(weaponvelocity=350, startvelocity=250, weaponacceleration=120)
rocket("R150", 150, 56, "medium", "kbotmissile", "rocklit1", **FREE_FLIGHT)
rocket("R240", 240, 72, "large", "corkbmissl1", "rockhvy2", **FREE_FLIGHT)
rocket("R400", 400, 96, "large", "corvrocket", "Rockhvy1", "xplomed4", **FREE_FLIGHT)
rocket("A130", 60, 48, "medium", "kbotmissile", "rockhvy2", air=130, **GUIDED)
rocket("A190", 90, 56, "medium", "corkbmissl1", "rockhvy2", air=190, **GUIDED)
rocket("A280", 130, 72, "large", "corvrocket", "Rockhvy1", "xplomed4", air=280, **GUIDED)
rocket("A400", 180, 80, "large", "corvrocket", "Rockhvy1", "xplomed4", air=400, **GUIDED)

LADDERS = {
    ("L15", "L25", "L40"): "armflea_weapon armpt_laser corept_laser",
    ("L55", "L90", "L150"): "arm_laser core_laser arm_fast armsh_weapon corfast_weapon corsh_weapon gator_laser",
    ("L85", "L135", "L220"): "arm_lightlaser core_lightlaser armamph_weapon1 armcomlaser corcomlaser",
    ("L135", "L220", "L360"): "coramph_weapon2 corvipe_laser",
    ("L250", "L360", "L550"): "arm_laserh1 armfhlt_laser core_batslaser core_canlaser core_laserh1 corfhlt_laser",
    ("L360", "L550", "L800"): "corsumo_weapon",
    ("Z250", "Z360", "Z540"): "lightning",
    ("C75", "C110", "C200"): "arm_lightcannon core_lightcannon armwar_lcannon core_mort",
    ("C110", "C200", "C360"): "core_thud arm_ham coramph_weapon1 corsnap_weapon",
    ("C200", "C300", "C450"): "arm_bull core_reap arm_mediumcannon core_mediumcannon arm_artillery core_artillery",
    ("C300", "C450", "C650"): "arm_bats cor_bats arm_crus cor_crus arm_roy core_roy cor_gol corlevlr_weapon",
    ("C450", "C650", "C1000"): "armfixed_gun corfixed_gun armamb_gun cortoast_gun",
    ("S130", "S220", "S400"): "armanac_weapon",
    ("S220", "S400", "S600"): "gauss",
    ("S400", "S600", "S900"): "armmav_weapon",
    ("S600", "S600", "S900"): "corkrog_fire",
    ("E12", "E18", "E28"): "emg",
    ("E18", "E18", "E28"): "armwar_emg vtol_emg",
    ("R150", "R240", "R400"): "kbot_rocket corkbot_rocket vtol_rocket vtol_rocket2",
    ("A130", "A190", "A280"): """armah_weapon armamph_weapon2 armkbot_missile armrl_missile armseap_weapon3 armsfig_weapon armsfig_weapon2 armtruck_missile armvtol_missile
        corah_weapon corfrt_missile corkbot_missile corrl_missile corseap_weapon3 corsfig_weapon corsfig_weapon2 cortruck_missile corvtol_missile""",
    ("A190", "A280", "A400"): "armvtol_advmissile armvtol_advmissile2 corvtol_advmissile corvtol_advmissile2 armaas_weapon1 armaas_weapon2 armship_missile corarch_weapon1 corarch_weapon2 corship_missile",
}


def stock():
    """The game's weapons by name, from the player's own files."""
    import sys
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "btm-factory-roulette/art"))
    from look import W
    return W


if __name__ == "__main__":
    ids = dict(zip(weapons, FREE, strict=False))
    assert len(ids) == len(weapons)
    out = []
    for name, (keys, damage) in weapons.items():
        rows = "".join(f"\t{k}={v};\n" for k, v in {"ID": ids[name], **keys}.items())
        out.append(f"[VETERAN_{name}]\n\t{{\n{rows}\t[DAMAGE]\n\t\t{{\n" + "".join(f"\t\t{k}={v};\n" for k, v in damage.items()) + "\t\t}\n\t}\n")
    path = Path("mod/weapons/veterans.tdf")
    path.parent.mkdir(exist_ok=True)
    path.write_text("".join(out))
    game, steps, used = stock(), {}, set()
    assert not set(ids.values()) & {int(w["id"]) for w in game.values() if "id" in w}
    for rungs, names in LADDERS.items():
        used |= set(rungs)
        for n in names.split():
            steps[int(game[n]["id"])] = tuple(ids[r] for r in rungs)
    most = lambda d: max(int(v) for v in d.values()) if isinstance(d, dict) else int(d)
    rows = {int(game[n]["id"]): [most(game[n]["damage"]), *(most(weapons[r][1]) for r in rungs)] for rungs, names in LADDERS.items() for n in names.split()}
    Path("work/ladders.lua").write_text("-- Made from ladders.py: by a weapon's ID, its damage and that of the ones which take its place at each rank. For a missile, that to aircraft.\nlocal DAMAGE = {\n"
                                        + "".join("  [%d] = {[0] = %d, %d, %d, %d},\n" % (i, *r) for i, r in sorted(rows.items())) + "}\n\n")
    assert used == set(weapons), set(weapons) - used
    Path("work/ladders.h").write_text("// Made from ladders.py: don't change it here. By a weapon's ID, the ones that take its place at each rank.\nstatic const u8 LADDER[256][RANKS] = {\n"
                                      + "".join("  [%d] = {%d, %d, %d},\n" % (i, *s) for i, s in sorted(steps.items())) + "};\n")
