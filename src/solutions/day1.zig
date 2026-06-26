const std = @import("std");
const print = std.debug.print;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin = std.Io.File.stdin();
    var readBuf: [8]u8 = undefined;
    var reader = stdin.reader(io, &readBuf);

    const dialer = try dialCommands(&reader.interface);

    var stdout = std.Io.File.stdout();
    var writer = stdout.writer(io, &.{});
    try writer.interface.print("Part1: {d}\n", .{dialer.password});
    try writer.interface.print("Part2: {d}\n", .{dialer.clicks});
}

fn dialCommands(reader: *std.Io.Reader) !Dialer {
    var dialer: Dialer = .{};

    while (try reader.takeDelimiter('\n')) |line| {
        const amount = try std.fmt.parseInt(u32, line[1..], 10);
        const rot = try Rotation.fromChar(line[0]);
        dialer.rotate(amount, rot);
    }

    return dialer;
}

pub const Rotation = enum {
    L,
    R,

    fn fromChar(char: u8) !Rotation {
        return switch (char) {
            'L', 'l' => .L,
            'R', 'r' => .R,
            else => error.InvalidRotation,
        };
    }
};

const Dial = struct {
    pointer: u32 = 50,

    pub fn rotate(this: *@This(), amount: u32, rot: Rotation) u32 {
        if (amount == 0) return 0;

        var clicks = amount / 100;
        const remAmount = amount % 100;

        var pointer = this.pointer;

        switch (rot) {
            .L => {
                if (pointer >= remAmount) {
                    pointer = pointer - remAmount;

                    // if we ended up at 0 - increase clicks
                    if (pointer == 0) clicks += 1;
                } else {
                    pointer = 100 - (remAmount - pointer);

                    // if old pointer wasn't at zero - increase clicks
                    // so if old pointer was at zero, that click was already counted for
                    if (this.pointer != 0) clicks += 1;
                }
            },
            .R => {
                pointer += remAmount;
                clicks += pointer / 100;
                pointer %= 100;
            },
        }
        this.pointer = pointer;

        return clicks;
    }

    pub fn pointsAtZero(this: @This()) bool {
        return this.pointer == 0;
    }
};

const Dialer = struct {
    dial: Dial = .{},
    password: u32 = 0,
    clicks: u32 = 0,

    pub fn rotate(this: *@This(), amount: u32, rot: Rotation) void {
        this.clicks += this.dial.rotate(amount, rot);
        if (this.dial.pointsAtZero()) this.password += 1;
    }
};

const testing = std.testing;

test "Dial.rotate" {
    var dial: Dial = .{ .pointer = 50 };
    try testing.expectEqual(50, dial.pointer);

    try testing.expectEqual(1, dial.rotate(68, .L));
    try testing.expectEqual(82, dial.pointer);

    try testing.expectEqual(0, dial.rotate(30, .L));
    try testing.expectEqual(52, dial.pointer);

    try testing.expectEqual(1, dial.rotate(48, .R));
    try testing.expectEqual(0, dial.pointer);

    try testing.expectEqual(0, dial.rotate(5, .L));
    try testing.expectEqual(95, dial.pointer);

    try testing.expectEqual(1, dial.rotate(60, .R));
    try testing.expectEqual(55, dial.pointer);

    try testing.expectEqual(1, dial.rotate(55, .L));
    try testing.expectEqual(0, dial.pointer);

    try testing.expectEqual(0, dial.rotate(1, .L));
    try testing.expectEqual(99, dial.pointer);

    try testing.expectEqual(1, dial.rotate(99, .L));
    try testing.expectEqual(0, dial.pointer);

    try testing.expectEqual(0, dial.rotate(14, .R));
    try testing.expectEqual(14, dial.pointer);

    try testing.expectEqual(1, dial.rotate(82, .L));
    try testing.expectEqual(32, dial.pointer);
}

test "real example" {
    const input = @embedFile("inputs/day1.txt");

    var reader = std.Io.Reader.fixed(input);
    const dialer = try dialCommands(&reader);

    try testing.expectEqual(1043, dialer.password);
    try testing.expectEqual(5963, dialer.clicks);
}
