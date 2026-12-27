// Veterans, the synced half: a btm handler module (btm's specs/hooks.md). Units gain three ranks for their kills, and construction
// units for what they finish, in place of the game's own hidden veteran bonus. Integers only where the engine's are, so every machine
// computes the same. Taken from the Factory roulette mod (../btm-factory-roulette), which has the same ranks: with it loaded, this does nothing.
typedef int i32;
typedef unsigned u32;
typedef short i16;
typedef unsigned short u16;
typedef unsigned char u8;
typedef struct __attribute__((packed)) { u32 v; } pu32;
typedef struct __attribute__((packed)) { u16 v; } pu16;

#define EXPORT __attribute__((visibility("default")))
#define HOOK(n) __attribute__((import_module("hooks"), import_name(#n)))
EXPORT u32 g_game, g_simGlobals, g_extTdf, g_blockBase, g_modRegion;
HOOK(Send) i32 Send(const void *effect, i32 size);
HOOK(Self) i32 Self(void);
HOOK(Store) u32 Store(i32 mod);
HOOK(StoreWrite) i32 StoreWrite(i32 offset, const void *src, i32 size);

static u32 r32(u32 a) { return ((const pu32 *)a)->v; }
static i32 ri(u32 a) { return (i32)r32(a); }
static u32 r16(u32 a) { return ((const pu16 *)a)->v; }
static u32 r8(u32 a) { return *(const u8 *)a; }
static u32 ref(u32 offset) { return offset ? *(volatile u32 *)&g_blockBase + offset : 0; }
static float rf(u32 a) { union { u32 u; float f; } v = {r32(a)}; return v.f; }
void *memset(void *p, int c, unsigned long n) {
  for (volatile u8 *d = p; n--; d++) *d = (u8)c;
  return p;
}
void *memcpy(void *restrict to, const void *restrict from, unsigned long n) {
  volatile u8 *d = to;
  for (const u8 *s = from; n--;) *d++ = *s++;
  return to;
}

// Field offsets: btm's core/src/play/layout_gen.rs.
enum { G_POOL = 82769, G_UNITS = 82775, G_DEF_COUNT = 82831, G_DEFS = 82843 };
enum { U_SIZE = 280, U_LIST = 92, U_DEF = 146, U_TYPE = 166, U_KILLS = 184, U_PLAYER = 255, U_BUILD_LEFT = 260, U_HEALTH = 264, U_FLAGS = 272 };
enum { ALIVE = 1 << 28, DYING = 1 << 14 };
enum { D_SIZE = 585, D_UNITNAME = 32, D_ENERGY = 390, D_METAL = 394, D_BUILDTIME = 490, D_MAX_HEALTH = 506, D_BUILD_RATE = 510 };
enum { O_TARGET = 22 };
enum { ECONOMY_REQUEST = 2, WEAPONS_DAMAGE = 256, UNITS_SET_BUILD_STATE = 364 };
enum { PARALYSE = 2, UNMAKE = 9, HEAL = 10 };

// ---- the store: a word for each unit number. Number 0 is no unit's, so its first word says whether the mod is at work

enum { NUMBERS = 6144, BUILT_AT = 0, LEFT_AT = 4 * NUMBERS, STORE = 8 * NUMBERS };
_Static_assert(STORE == 49152, "mod.json has the store's size");
enum { UNKNOWN, AT_WORK, STANDS_DOWN };

static u32 word(i32 at, i32 unit) { return unit > 0 && unit < NUMBERS ? r32(Store(Self()) + (u32)at + 4 * (u32)unit) : 0; }
static void set_word(i32 at, i32 unit, u32 v) {
  if (unit > 0 && unit < NUMBERS) StoreWrite(at + 4 * unit, &v, 4);
}
static u32 state(void) { return r32(Store(Self())); }

// ---- the unit types, by name

static i32 is_named(u32 def, const char *name) {
  for (u32 i = 0;; i++) {
    u32 c = r8(def + D_UNITNAME + i);
    if (c >= 'a' && c <= 'z') c -= 32;
    if (c != (u8)name[i]) return 0;
    if (!c) return 1;
  }
}
static i32 has_type(u32 game, const char *name) {
  u32 defs = ref(r32(game + G_DEFS));
  for (u32 t = 1, n = r32(game + G_DEF_COUNT); t < n; t++) {
    if (is_named(defs + D_SIZE * t, name)) return 1;
  }
  return 0;
}

// The construction units, which rank by what they finish. mod/ranks.lua has the same list.
enum { BUILDERS = 20 };
static const char BUILDER[BUILDERS][10] = {"ARMCK", "ARMCV", "ARMCA", "ARMCS", "ARMCH", "ARMCSA", "ARMACK", "ARMACV", "ARMACA", "ARMACSUB",
  "CORCK", "CORCV", "CORCA", "CORCS", "CORCH", "CORCSA", "CORACK", "CORACV", "CORACA", "CORACSUB"};
static i32 is_builder(u32 u) {
  u32 def = ref(r32(u + U_DEF));
  for (i32 i = 0; def && i < BUILDERS; i++) {
    if (is_named(def, BUILDER[i])) return 1;
  }
  return 0;
}

// ---- the ranks: mod/ranks.lua has the same numbers

enum { RANKS = 3 };
static const u8 KILLS_FOR[RANKS] = {3, 8, 15}, BUILT_FOR[RANKS] = {5, 12, 25};
static const u8 RANK_DAMAGE[RANKS + 1] = {0, 12, 24, 36}, RANK_ARMOUR[RANKS + 1] = {0, 8, 16, 24}, RANK_RATE[RANKS + 1] = {0, 0, 14, 32}, RANK_REPAIR[RANKS + 1] = {0, 0, 0, 30};
static const u8 RANK_BUILDING[RANKS + 1] = {0, 12, 24, 36};

static u32 unit_at(u32 game, i32 unit) { return unit > 0 && unit < (i32)r16(game + G_POOL) ? ref(r32(game + G_UNITS) + U_SIZE * (u32)unit) : 0; }

// Only a construction unit has a count of what it built, and it has no weapon to kill with.
static u32 rank_of(u32 u, i32 unit) {
  if (!u || state() != AT_WORK) return 0;
  u32 built = word(BUILT_AT, unit), n = built ? built : r16(u + U_KILLS), rank = 0;
  const u8 *need = built ? BUILT_FOR : KILLS_FOR;
  while (rank < RANKS && n >= need[rank]) rank++;
  return rank;
}
static u32 rank(i32 unit) { return rank_of(unit_at(*(volatile u32 *)&g_game, unit), unit); }

// ---- what a rank does each tick

// A builder's work: the engine makes a step on what it builds each tick, and this adds to that, with what it costs.
// What is sent here takes the place of what the engine and any damage make of the unit in the same tick. So it is done once in
// WORK_TICKS, for the steps that were made since, and with this tick's own step reckoned in; and the end is left to the engine, which
// finishes a unit only in a step of its own.
enum { WORK_TICKS = 15 };
static void run_builder(i32 unit, u32 off, u32 u, i32 more) {
  u32 o = ref(r32(u + U_LIST)), target = o ? r32(o + O_TARGET) : 0, t = ref(target);
  union { u32 u; float f; } left = {t && r16(t + U_TYPE) ? r32(t + U_BUILD_LEFT) : 0}, before = {word(LEFT_AT, unit)};
  if (!(left.u << 1)) {
    if (before.u) set_word(LEFT_AT, unit, 0);
    return;
  }
  u32 def = ref(r32(t + U_DEF));
  i32 health = ri(def + D_MAX_HEALTH), time = ri(def + D_BUILDTIME);
  float now = left.f, dropped = before.f - now, a_tick = dropped / (float)(WORK_TICKS - 1);
  // others may be at the same unit: this one's steps are reckoned, and how many it made is seen from the drop
  float step = time > 0 ? (float)(r16(ref(r32(u + U_DEF)) + D_BUILD_RATE) / 30) / (float)time : 0;
  if (step > 0 && before.u && dropped >= step) {
    float worked = dropped < step * (float)WORK_TICKS ? dropped : step * (float)WORK_TICKS;
    float extra = worked * (float)more / 100.0f, end = a_tick * 3.0f + step, then = now - a_tick - extra;
    if (then < end) extra -= end - then, then = end;
    if (now - a_tick > end && extra > 0 && then < 0.999f) {
      i32 hp = (i16)r16(t + U_HEALTH) + (i32)(now * (float)health) - (i32)(then * (float)health);
      left.f = then;
      i32 e[4] = {UNITS_SET_BUILD_STATE, (i32)target, (i32)left.u, hp < 1 ? 1 : hp > health ? health : hp};
      Send(e, sizeof e);
      union { i32 i[6]; float f[6]; } c = {{ECONOMY_REQUEST, (i32)r8(u + U_PLAYER), (i32)off, 3}};
      c.f[4] = rf(def + D_ENERGY) * extra;
      c.f[5] = rf(def + D_METAL) * extra;
      Send(&c, sizeof c);
    }
  }
  set_word(LEFT_AT, unit, left.u);
}

static void run_unit(i32 unit, u32 off, u32 u, i32 tick) {
  u32 f = r32(u + U_FLAGS), k;
  if (!(f & ALIVE) || (f & DYING) || r32(u + U_BUILD_LEFT) << 1 || !(k = rank_of(u, unit))) return;
  i32 most = ri(ref(r32(u + U_DEF)) + D_MAX_HEALTH);
  if (RANK_REPAIR[k] && (tick + unit) % 30 == 0 && (i16)r16(u + U_HEALTH) < most) {
    i32 n = RANK_REPAIR[k] * most / 4500;
    i32 e[6] = {WEAPONS_DAMAGE, (i32)off, (i32)off, n > 0 ? n : 1, HEAL, 0};
    Send(e, sizeof e);
  }
  if (word(BUILT_AT, unit) && (tick + unit) % WORK_TICKS == 0) run_builder(unit, off, u, RANK_BUILDING[k]);
}

// ---- the hooks

EXPORT i32 on_frame(i32 hook, const i32 *args, i32 count, const i32 *current, i32 *out) {
  (void)hook, (void)count, (void)current, (void)out;
  u32 game = *(volatile u32 *)&g_game, units = r32(game + G_UNITS), pool = r16(game + G_POOL);
  if (state() == UNKNOWN) {
    // Factory roulette's own unit type, and its ranks: the two would add up
    u32 now = has_type(game, "RLROLL1") ? STANDS_DOWN : AT_WORK;
    StoreWrite(0, &now, 4);
  }
  if (state() != AT_WORK) return 0;
  for (u32 k = 1; k < pool; k++) {
    u32 off = units + U_SIZE * k, u = ref(off);
    if (r16(u + U_TYPE)) run_unit((i32)k, off, u, args[0]);
  }
  return 0;
}

// A unit number is used again, so a new unit starts with nothing.
EXPORT i32 on_created(i32 hook, const i32 *args, i32 count, const i32 *current, i32 *out) {
  (void)hook, (void)count, (void)current, (void)out;
  if (word(BUILT_AT, args[0])) set_word(BUILT_AT, args[0], 0);
  if (word(LEFT_AT, args[0])) set_word(LEFT_AT, args[0], 0);
  return 0;
}

EXPORT i32 on_finished(i32 hook, const i32 *args, i32 count, const i32 *current, i32 *out) {
  (void)hook, (void)count, (void)current, (void)out;
  u32 by = unit_at(*(volatile u32 *)&g_game, args[3]);
  if (state() == AT_WORK && by && is_builder(by)) set_word(BUILT_AT, args[3], word(BUILT_AT, args[3]) + 1);
  return 0;
}

enum { DEATH = 30000 };  // a damage of this or more is a death that the engine orders

EXPORT i32 on_damage(i32 hook, const i32 *args, i32 count, const i32 *current, i32 *out) {
  (void)hook, (void)count;
  if (args[3] == PARALYSE || args[3] == HEAL || args[3] == UNMAKE || current[0] >= DEATH || current[0] <= 0) return 0;
  i32 more = 100 + RANK_DAMAGE[rank(args[2])], armour = 100 + RANK_ARMOUR[rank(args[0])];
  if (more == 100 && armour == 100) return 0;
  i32 d = (current[0] * more + 50) / 100;
  d = (d * 100 + armour / 2) / armour;
  out[0] = d >= DEATH ? DEATH - 1 : d;
  return 0;
}

// The ranks stand in for the game's own veterans, a level every 5 kills. A faster weapon uses one of its levels, which takes 6% off the reload.
EXPORT i32 on_level(i32 hook, const i32 *args, i32 count, const i32 *current, i32 *out) {
  (void)hook, (void)count, (void)current;
  if (state() != AT_WORK) return 0;
  if (args[1] == 0 || args[1] == 1) out[0] = 0;
  if (args[1] == 2) out[0] = ((100 - 10000 / (100 + RANK_RATE[rank(args[0])])) + 3) / 6;
  return 0;
}
