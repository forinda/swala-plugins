//! An ASCII cat for swala's panel (swala's code plugins, API 1): it walks
//! along the bottom of the panel, falls asleep after a while alone, wakes
//! and purrs when clicked. The arrows walk it. Its settings: `pets.speed`
//! (steps a second) and `pets.sleepy` (naps when left alone). Built to
//! pet.wasm:
//! zig build-exe pet.zig -target wasm32-freestanding -O ReleaseSmall -fno-entry -rdynamic

const swala = struct {
    extern "swala" fn panel_cols(panel: u32) u32;
    extern "swala" fn panel_rows(panel: u32) u32;
    extern "swala" fn panel_put(panel: u32, col: u32, row: u32, ptr: [*]const u8, len: u32, style: u32) void;
    extern "swala" fn panel_clear(panel: u32) void;
    extern "swala" fn timer(ms: u32) void;
    extern "swala" fn setting(key_ptr: [*]const u8, key_len: u32, out_ptr: [*]u8, out_cap: u32) i32;
};

const Style = enum(u32) { text, muted, accent, err, warning, success };
const Mode = enum { walk, sleep, happy };

const width = 7;
/// Steps a second, from `pets.speed`.
var speed: u32 = 5;
/// Naps when left alone, from `pets.sleepy`.
var sleepy = true;
const nap_ms = 600;
/// Alone this long, it falls asleep.
const sleepy_ms = 20_000;
const happy_ms = 2_000;

var x: u32 = 0;
var right = true;
var frame: u1 = 0;
var mode: Mode = .walk;
var now_ms: i64 = 0;
/// When it was last clicked, steered, or woke.
var since_ms: i64 = 0;

fn stepMs() u32 {
    return 1000 / speed;
}

/// Its settings read again, as JSON (`true`, `7`).
fn readSettings() void {
    var buf: [16]u8 = undefined;
    const k_sleepy = "pets.sleepy";
    const n = swala.setting(k_sleepy, k_sleepy.len, &buf, buf.len);
    if (n > 0 and n <= buf.len) sleepy = buf[0] == 't';
    const k_speed = "pets.speed";
    const m = swala.setting(k_speed, k_speed.len, &buf, buf.len);
    if (m > 0 and m <= buf.len) {
        var v: u32 = 0;
        for (buf[0..@intCast(m)]) |c| if (c >= '0' and c <= '9') {
            v = v *| 10 +| (c - '0');
        };
        speed = @max(1, @min(v, 10));
    }
    if (!sleepy and mode == .sleep) mode = .walk;
}

export fn init(api: u32) i32 {
    if (api != 1) return 1;
    readSettings();
    swala.timer(stepMs());
    return 0;
}

export fn settings_changed() void {
    readSettings();
}

export fn tick(now: i64) void {
    now_ms = now;
    const cols = swala.panel_cols(0);
    switch (mode) {
        .walk => if (sleepy and now - since_ms >= sleepy_ms) {
            mode = .sleep;
        } else if (cols >= width) {
            const last = cols - width;
            if (x >= last) right = false;
            if (x == 0) right = true;
            x = if (right) @min(x + 1, last) else x - 1;
        },
        .happy => if (now - since_ms >= happy_ms) {
            mode = .walk;
        },
        .sleep => {},
    }
    frame +%= 1;
    draw();
    swala.timer(if (mode == .sleep) nap_ms else stepMs());
}

/// The arrows walk it; the rest aren't the cat's.
export fn key(panel: u32, code: u32, mods: u32) i32 {
    _ = mods;
    if (panel != 0) return 0;
    const cols = swala.panel_cols(0);
    switch (code) {
        0x110001 => {
            right = false;
            if (x > 0) x -= 1;
        },
        0x110003 => {
            right = true;
            if (x + width < cols) x += 1;
        },
        else => return 0,
    }
    wake(.walk);
    draw();
    return 1;
}

/// A click on the cat makes it happy; anywhere else wakes it.
export fn click(panel: u32, col: u32, row: u32) void {
    if (panel != 0) return;
    const rows = swala.panel_rows(0);
    const top = if (rows >= 3) rows - 3 else 0;
    const on = col >= x and col < x + width and row >= top;
    wake(if (on) .happy else .walk);
    draw();
}

fn wake(m: Mode) void {
    mode = m;
    since_ms = now_ms;
}

fn put(col: u32, row: u32, text: []const u8, style: Style) void {
    swala.panel_put(0, col, row, text.ptr, text.len, @intFromEnum(style));
}

fn draw() void {
    swala.panel_clear(0);
    const cols = swala.panel_cols(0);
    const rows = swala.panel_rows(0);
    if (cols < width or rows == 0) return;
    // The panel may have shrunk under it.
    x = @min(x, cols - width);
    const face = switch (mode) {
        .walk => "( o.o )",
        .sleep => "( -.- )",
        .happy => "( ^.^ )",
    };
    const legs = switch (mode) {
        .walk => if (frame == 0) " /   \\ " else "  | |  ",
        .sleep, .happy => " (___) ",
    };
    // Three rows when there's room: ears, face, legs; else the face alone.
    if (rows < 3) return put(x, rows - 1, face, .text);
    const top = rows - 3;
    put(x, top, " /\\_/\\ ", .text);
    put(x, top + 1, face, .text);
    put(x, top + 2, legs, .text);
    switch (mode) {
        .sleep => if (x + width + 3 <= cols) put(x + width, top, if (frame == 0) " z" else " zZ", .muted),
        .happy => if (top > 0) put(x + 3, top - 1, "♥", .err),
        .walk => {},
    }
}
