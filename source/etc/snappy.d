module etc.snappy;

import deimos.snappy;
import std.exception;
import std.conv:to;
import std.traits;


unittest
{
    import std.stdio:writeln;
    
    string input = "看到世界了";
    ubyte[] compressed = compress(cast(ubyte[])input);

    auto clen = decompressLength(compressed);

    auto buf2 = decompress(compressed);

    writeln("input: ", input);
    writeln("input length: ", input.length);
    writeln("compressed: ", compressed);
    writeln("compressed length: ", compressed.length);
    writeln("decompressed length: ", clen);

    writeln("buf2: ",cast(string)buf2);
    writeln("buf2 length: ", buf2.length);

}

/**
    压缩
*/
ubyte[] compress(const(ubyte[]) input)
in(input !is null,"input cannot be null")
in(input.length > 0,"input cannot be empty")
{
    size_t compressed_len = snappy_max_compressed_length(input.length);
    ubyte[] ret = new ubyte[compressed_len];

    auto rs = snappy_compress(cast(char*)input.ptr, input.length,cast(char*)ret.ptr, &compressed_len);

    enforce(rs == SNAPPY_OK, "snappy_compress failed with error code: " ~ rs.to!string);

    return ret[0..compressed_len];
}

/**
    解压
*/
ubyte[] decompress(const(ubyte[]) input)
in(input !is null,"input cannot be null")
in(input.length > 0,"input cannot be empty")
{
    size_t decompressed_len = 0;
    decompressed_len = decompressLength(input);
    ubyte[] ret = new ubyte[decompressed_len];

    auto rs = snappy_uncompress(cast(char*)input.ptr, input.length,cast(char*)ret.ptr, &decompressed_len);

    enforce(rs == SNAPPY_OK, "snappy_uncompress failed with error code: " ~ rs.to!string);

    return ret[0..decompressed_len];
}

/**
    测试
*/
size_t decompressLength(const(ubyte[]) input)
in(input !is null,"input cannot be null")
in(input.length > 0,"input cannot be empty")
{
    size_t decompressed_len = 0;
    auto rs = snappy_uncompressed_length(cast(char*)input.ptr, input.length, &decompressed_len);

    enforce(rs == SNAPPY_OK, "snappy_uncompressed_length failed with error code: " ~ rs.to!string);

    return decompressed_len;
}

/**
    校验数据是否为Snappy格式
*/
bool isValidSnappy(const(ubyte[]) input)
in(input !is null,"input cannot be null")
in(input.length > 0,"input cannot be empty")
{
    return snappy_validate_compressed_buffer(cast(char*)input.ptr, input.length) == SNAPPY_OK;
}