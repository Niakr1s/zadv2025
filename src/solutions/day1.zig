const std = @import("std");
const print = std.debug.print;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var dial: Dial = .{};
    var password: u32 = 0;

    var stdin = std.Io.File.stdin();
    var stdout = std.Io.File.stdout();

    var readBuf: [8]u8 = undefined;
    var reader = stdin.reader(io, &readBuf);
    while (try reader.interface.takeDelimiter('\n')) |line| {
        var amount: i32 = try std.fmt.parseInt(i32, line[1..], 10);
        switch (line[0]) {
            'R' => {},
            'L' => amount *= -1,
            else => return error.InvalidDirection,
        }
        dial = dial.rotated(amount);
        if (dial.pointsAtZero()) password += 1;
    }

    var writer = stdout.writer(io, &.{});
    try writer.interface.print("Password: {d}\n", .{password});
}

const Dial = struct {
    pointer: i32 = 50, // 256 should be enough

    fn sanitize(this: *@This()) void {
        this.pointer = @rem(this.pointer, 100);
        if (this.pointer < 0) this.pointer += 100;
    }

    pub fn rotated(this: @This(), amount: i32) @This() {
        var dial: Dial = .{
            .pointer = this.pointer + amount,
        };
        dial.sanitize();
        return dial;
    }

    pub fn pointsAtZero(this: @This()) bool {
        return this.pointer == 0;
    }
};

const testing = std.testing;

test "Dial.rotate: don't change pointer if it in allowed range" {
    var dial: Dial = .{ .pointer = 55 };
    dial = dial.rotated(33);

    try testing.expectEqual(88, dial.pointer);
}

test "Dial.rotate: sanitizes pointer if it positive overflows" {
    var dial: Dial = .{ .pointer = 55 };
    dial = dial.rotated(133);

    try testing.expectEqual(88, dial.pointer);
}

test "Dial.rotate: sanitizes pointer if it negative overflows" {
    var dial: Dial = .{ .pointer = 55 };
    dial = dial.rotated(-133);

    try testing.expectEqual(22, dial.pointer);
}
