const std = @import("std");

/// Main entry point for the touch command
/// allocator: memory allocator for allocations
/// args: command-line arguments (should contain at least one filename)
pub fn run(_: std.mem.Allocator, args: []const []const u8) !void {
    const io = std.Io.Threaded.global_single_threaded.io();
    const cwd = std.Io.Dir.cwd();
    var stdout_buffer: [0]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(io, &stdout_buffer); // Get the standard output writer

    // If no filename is provided, print usage and return
    if (args.len == 0) {
        try stdout.interface.print("Usage: ziglets touch <filename> [more files...]\n", .{});
        return;
    }

    // For each filename provided as argument
    for (args) |filename| {
        // Try to create the file (write mode, create if not exists, truncate if exists)
        var file = cwd.createFile(io, filename, .{ .truncate = true }) catch |err| {
            // If there is an error, print a message and continue with the next file
            try stdout.interface.print("Could not create file '{s}': {s}\n", .{ filename, @errorName(err) });
            continue;
        };
        // Close the file immediately (we just want to create/truncate it)
        file.close(io);
    }
}
