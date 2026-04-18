const std = @import("std"); // Import the Zig standard library

pub fn run(allocator: std.mem.Allocator, args: []const []const u8) anyerror!void { // Define the 'run' function, takes an allocator and an array of string slices, returns void or error
    const io = std.Io.Threaded.global_single_threaded.io();
    const cwd = std.Io.Dir.cwd();
    if (args.len < 1) { // If there are no arguments
        std.debug.print("Usage: ziglets writer <text>\n", .{}); // Print usage instructions
        return error.InvalidArguments; // Return an error for invalid arguments
    }
    // Combine the arguments into a single string
    const text = try std.mem.join(allocator, " ", args); // Join all arguments with spaces into one string

    // Write to file.txt
    const file_path = "file.txt"; // Set the file path to "file.txt"
    {
        var file = try cwd.createFile(io, file_path, .{ .truncate = true, .read = true }); // Create or truncate "file.txt" for writing and reading
        defer file.close(io); // Ensure the file is closed when the block ends
        var file_buffer: [256]u8 = undefined;
        var file_writer = file.writer(io, &file_buffer);
        try file_writer.interface.writeAll(text); // Write the combined text to the file
        try file_writer.interface.flush();
    }

    // Read and display the content
    {
        var file = try cwd.openFile(io, file_path, .{}); // Open "file.txt" for reading
        defer file.close(io); // Ensure the file is closed when the block ends
        var buf = try allocator.alloc(u8, 1024); // Allocate a buffer of 1024 bytes
        defer allocator.free(buf);
        var file_buffer: [256]u8 = undefined;
        var file_reader = file.reader(io, &file_buffer);
        const n = try file_reader.interface.readSliceShort(buf); // Read the file content into the buffer, get the number of bytes read
        var stdout_buffer: [0]u8 = undefined;
        var stdout = std.Io.File.stdout().writer(io, &stdout_buffer);
        try stdout.interface.print("file.txt content: {s}\n", .{buf[0..n]}); // Print the content of the file to standard output
    }
}
