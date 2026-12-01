const std = @import("std");
pub fn main() !void {
    const gpa = std.heap.smp_allocator;
    var args = std.process.args();
    _ = args.skip();
    const path = args.next().?;
    const text = try std.fs.cwd().readFileAlloc(gpa, path, 1 << 30);
    _ = std.ascii.lowerString(text, text);
    var counts = std.StringHashMap(usize).init(gpa);
    var total: usize = 0;
    var it = std.mem.tokenizeAny(u8, text, " \t\n\r\x0b\x0c");
    while (it.next()) |w| {
        const e = try counts.getOrPut(w);
        if (!e.found_existing) e.value_ptr.* = 0;
        e.value_ptr.* += 1;
        total += 1;
    }
    var bw: []const u8 = "";
    var bn: usize = 0;
    var ci = counts.iterator();
    while (ci.next()) |e| {
        const n = e.value_ptr.*;
        if (n > bn or (n == bn and std.mem.order(u8, e.key_ptr.*, bw) == .lt)) {
            bw = e.key_ptr.*;
            bn = n;
        }
    }
    var buf: [256]u8 = undefined;
    const s = try std.fmt.bufPrint(&buf, "{d} {d} {s} {d}\n", .{ total, counts.count(), bw, bn });
    try std.fs.File.stdout().writeAll(s);
}
