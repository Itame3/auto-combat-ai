--[[
    Auto Combat AI - spectator camera (T255)

    Our own module (not part of AI General 3). On, the camera goes from fight to fight by itself: it cuts to one of
    our units (those in melee first; lords, heroes and monsters before the others), then follows it, turning slowly
    around it. As soon as the player moves or turns the camera it is his: the next shot comes once he has left it alone
    for `pause_ms`.

    Off by default. The option spectator_camera turns it on in the battles where the army is with the AI; its hotkey
    turns it on or off at any time. It only moves the camera. Its timers are in real time: a shot lasts as long at
    any battle speed.

    Loads after auto_combat_ai_tactics.lua (alphabetical order) and uses its helpers.
]]

if not auto_combat_ai or not aca_util or not aca_tactics then return; end;
if aca_camera then return; end;

aca_camera = {
    settings = {
        tick_ms = 500,
        shot_ms = 8000,     -- one unit stays on screen this long
        aim_ms = 2000,      -- the shot follows it: a new end for the glide this often
        pause_ms = 15000,   -- the player moved the camera: no shot until he has left it alone this long
        moved = 4,          -- metres off the shot's path (without one: in one tick): the player moved it
        turned = 10,        -- degrees off the shot's view (the same): the player turned it
        always = false,     -- bench only (run_e2e.ps1 -Settings "cam_always=true")
    },
    on = false,
};

local C = aca_camera;
local S = C.settings;
local T = aca_tactics;
local PROCESS = "aca_spectator_camera";

local function xz(unit)
    local p = unit:position();
    return p:get_x(), p:get_z();
end;

local function ground(x, z) return v_to_ground(v(x, 0, z)):get_y(); end;

-- The next unit to show and the enemy nearest to it: in melee first, else the closest to the enemy; a unit just
-- shown comes last.
function C.pick()
    local enemies = T.collect_enemy_units();
    local ex, ez = {}, {};
    for i = 1, #enemies do ex[i], ez[i] = xz(enemies[i]); end;
    local best = nil;
    aca_util.for_each_unit_in_player_army(function(unit)
        if not T.standing(unit) then return; end;
        local x, z = xz(unit);
        local near, enemy = 1000, nil;
        for i = 1, #enemies do
            local d = math.sqrt((x - ex[i]) ^ 2 + (z - ez[i]) ^ 2);
            if d < near then near, enemy = d, i; end;
        end;
        local score = unit:is_in_melee() and 300 or 200 - near / 5;
        if T.is_character(unit) then score = score + 100; elseif T.is_large(unit) then score = score + 60; end;
        for i = 1, #C.shown do
            if C.shown[i] == T.unit_id(unit) then score = score - 300 + i * 50; end;   -- 1: the last one shown
        end;
        if not best or score > best.score then
            best = { unit = unit, t = bm:time_elapsed_ms(), score = score, x = x, z = z, ex = enemy and ex[enemy], ez = enemy and ez[enemy] };
        end;
    end);
    return best;
end;

-- Where the camera stands to see the filmed unit at x, z from this angle, and the point it looks at.
local function place(x, z, angle)
    local y, far = C.film.unit:position():get_y(), C.film.far;   -- on a wall or in the air too
    local cx, cz = x + math.cos(angle) * far, z + math.sin(angle) * far;
    return v(cx, math.max(y, ground(cx, cz)) + far * 0.4, cz), v(x, y + 2, z);
end;

-- Glides for the `ms` left of the shot, and one second more so it never stops before the cut, to where the unit will
-- be by then if it goes on as in the last `ago` ms (60 m further at most).
function C.glide(from, look, ms, ago)
    local film, now = C.film, bm:time_elapsed_ms();
    local x, z = xz(film.unit);
    ms = ms + 1000;
    local gx, gz = (x - film.x) * ms / ago, (z - film.z) * ms / ago;
    local cap = math.min(1, 60 / math.max(1, math.sqrt(gx * gx + gz * gz)));
    local to, look_end = place(x + gx * cap, z + gz * cap, film.angle);
    -- the game counts this time in battle seconds: at x4 the glide lasted 3 s instead of 9 (24/12)
    bm:camera():move_to(to, look_end, ms / 1000 * math.max(0.25, (now - film.t) / ago), true, 0);
    C.path = { from = from, to = to, look = look, look_end = look_end };
    film.x, film.z, film.t = x, z, now;
end;

-- next: C.pick()'s answer one tick ago, so its unit's speed on screen is known (the battle speed included).
function C.shot(next)
    local unit = next.unit;
    local x, z = xz(unit);
    local melee = unit:is_in_melee();
    -- the camera stands on our side, the enemy behind the unit, to the left then to the right in turn
    local angle = (next.ex and math.atan2(z - next.ez, x - next.ex) or 0) + C.side * 0.7;
    C.film = { unit = unit, x = next.x, z = next.z, t = next.t, angle = angle + C.side * 0.2,
        far = not melee and 70 or T.is_character(unit) and 26 or 42 };
    local from, look = place(x, z, angle);
    bm:camera():move_to(from, look, 0, true, 0);
    C.glide(from, look, S.shot_ms, S.tick_ms);
    C.side = -C.side;
    table.insert(C.shown, 1, T.unit_id(unit));
    C.shown[6] = nil;
    T.log(string.format("CAMERA shot %s melee=%s at=%.0f,%.0f", T.unit_id(unit), tostring(melee), x, z));
end;

local function view(x, y, z, look_x, look_z)
    return { x = x, y = y, z = z, way = math.deg(math.atan2(look_z - z, look_x - x)) };
end;

-- Did the player move or turn the camera? Left alone it is on the line of the current shot, whatever the battle speed,
-- and looks at its unit; without a shot it is where it was one tick ago.
local function touched(now)
    local left, path = C.last, C.path;
    if path then
        local dx, dz = path.to:get_x() - path.from:get_x(), path.to:get_z() - path.from:get_z();
        local k = ((now.x - path.from:get_x()) * dx + (now.z - path.from:get_z()) * dz) / math.max(0.01, dx * dx + dz * dz);
        k = math.max(0, math.min(1, k));
        local function at(a, b, axis) return a[axis](a) + k * (b[axis](b) - a[axis](a)); end;
        left = view(at(path.from, path.to, "get_x"), at(path.from, path.to, "get_y"), at(path.from, path.to, "get_z"),
            at(path.look, path.look_end, "get_x"), at(path.look, path.look_end, "get_z"));
    end;
    local turn = math.abs(now.way - left.way) % 360;
    return math.sqrt((now.x - left.x) ^ 2 + (now.y - left.y) ^ 2 + (now.z - left.z) ^ 2) > S.moved
        or math.min(turn, 360 - turn) > S.turned;
end;

function C.tick()
    if bm:is_any_cutscene_running() or aca_util.is_paused() then C.last = nil; return; end;
    local p, look = bm:camera():position(), bm:camera():target();
    local now = view(p:get_x(), p:get_y(), p:get_z(), look:get_x(), look:get_z());
    local his = C.last and touched(now);
    C.last = now;
    if his then
        C.path = nil;
        if C.wait < S.pause_ms - S.tick_ms then T.log("CAMERA moved by the player"); end;
        C.wait, C.next = S.pause_ms, nil;
        return;
    end;
    C.wait = C.wait - S.tick_ms;
    if C.wait > 0 then
        if C.path and C.wait % S.aim_ms == 0 and T.standing(C.film.unit) then
            C.glide(v(now.x, now.y, now.z), v(look:get_x(), look:get_y(), look:get_z()), C.wait, S.aim_ms);
        end;
        return;
    end;
    if C.next and T.standing(C.next.unit) then
        C.shot(C.next);
        C.next, C.last, C.wait = nil, nil, S.shot_ms;
    else
        C.next = C.pick();
    end;
end;

function C.set(on)
    if on == C.on then return; end;
    C.on, C.wait, C.next, C.last, C.path, C.shown, C.side = on, 0, nil, nil, nil, {}, 1;
    bm:remove_real_callback(PROCESS);
    if on then bm:repeat_real_callback(aca_util.guarded(PROCESS, C.tick), S.tick_ms, PROCESS); end;
    T.log("CAMERA " .. (on and "on" or "off"));
end;

-- After the tactics' start (1 s): the units are with the AI by then.
bm:register_phase_change_callback("Deployed", function()
    bm:callback(function()
        T.apply_overrides(_G.auto_combat_ai_e2e_settings, S, "cam_");
        local mine = auto_combat_ai:get_config().spectator_camera
            and T.delegated_share(T.delegated_now()) >= T.settings.objective_min_share;
        if S.always or mine then C.set(true); end;
    end, 3000, "aca_spectator_camera_start");
end);
bm:register_phase_change_callback("Complete", function() C.set(false); end);
