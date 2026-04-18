const std = @import("std");

pub fn run() !void {
    const io = std.Io.Threaded.global_single_threaded.io();
    var stdout_buffer: [0]u8 = undefined;
    var stdin_buffer: [128]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(io, &stdout_buffer);
    var stdin = std.Io.File.stdin().reader(io, &stdin_buffer);
    var seed: u64 = undefined;
    io.random(std.mem.asBytes(&seed));
    var prng = std.Random.DefaultPrng.init(seed);
    const secret = prng.random().intRangeAtMost(u32, 1, 100);
    try stdout.interface.print("Guess the number (1-100):\n", .{});
    while (true) {
        try stdout.interface.print("> ", .{});
        const line = try stdin.interface.takeDelimiter('\n');
        if (line == null) break;
        const trimmed = std.mem.trim(u8, line.?, "\r");
        const guess = std.fmt.parseInt(u32, trimmed, 10) catch {
            try stdout.interface.print("Please enter a valid number.\n", .{});
            continue;
        };
        if (guess < secret) {
            try stdout.interface.print("Too low!\n", .{});
        } else if (guess > secret) {
            try stdout.interface.print("Too high!\n", .{});
        } else {
            try stdout.interface.print("Nice! The number was {d}.\n", .{secret});
            break;
        }
    }
}
