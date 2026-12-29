# XCOM 2 UE3 package notes (route 2: writing a .upk from scratch)

Work in progress: `tools/upk_read.py` reads editor-format packages. The writer
is not built yet. Everything below was verified against
`XCOM 2 War of the Chosen SDK/Engine/Content/EngineResources.upk`
(epic 845, licensee 96) unless noted.

## Summary header

    u32   tag             0x9E2A83C1
    u32   version         epic | (licensee << 16)     SDK: 845/96, game: 845/120
    i32   total_header_size
    fstr  folder          "None" written as length 5 + "None\0"
    u32   package_flags   SDK EngineResources: 0x20000001
    i32   name_count, name_offset
    i32   export_count, export_offset
    i32   import_count, import_offset
    i32   depends_offset
    i32   unknown         (SDK 3935, game 1620) - still to identify
    ...   zeros, GUID, generation count (export/name/net counts),
          engine/cooker version (8917 seen in both SDK and game),
          compression flags + chunk table (0 chunks in editor packages)

`depends_offset` is confirmed: the export table ends exactly there.

## Name table (name_offset)

Each entry: fstr + u64 flags. Editor packages: plain. **Cooked game packages
(CookedPCConsole) have this table LZO-compressed** - the bytes at name_offset
read as half-legible text ("Arra", "yProperty") and need decompression first.

## Import table (import_offset)

Per entry: FName class_package, FName class_name, i32 package_index,
FName object_name (28 bytes). A Texture2D package needs at least:
Core/Class/Texture2D and Core/Package/Core, Core/Package/Engine.

## Export table (export_offset)

Per entry (68 bytes when component map and generation net count are empty):

    i32 class_index, i32 super_index, i32 outer_index,
    FName name, i32 archetype, u64 object_flags,
    i32 serial_size, i32 serial_offset,
    i32 component_map_count (+ entries: FName, i32),
    u32 export_flags, i32 gen_count (+ i32 each), u64*2 package_guid

Verified: parsing 17 exports of EngineResources leaves the cursor at
depends_offset (3827) exactly. Negative class_index = -1 - import_index.

## Texture2D export data (editor format)

`DefaultTexture`: 45351 bytes at offset 86878.

1. i32 unknown (11 here; 8 on the 128x1 `Gray` export) - not a property count.
2. Tagged properties until an entry whose name is `None`:

       FName name, FName type, i32 size, i32 array_index,
       [extra FName for ByteProperty (enum) / StructProperty (struct) /
        ArrayProperty (inner type)],
       [1 byte for BoolProperty, size 0], otherwise `size` value bytes

   DefaultTexture's list: SizeX=128, SizeY=128, OriginalSizeX, OriginalSizeY,
   Format=PF_DXT1 (ByteProperty, enum EPixelFormat), MipTailBaseIdx=7,
   CompressionNoAlpha, MipGenSettings, LightingGuid. Properties end at 305.
3. 16 bytes: 0, 28110, 28110, 87199 -> source-art descriptor; the middle two
   equal the PNG length, then a 28110-byte PNG (the embedded source art).
4. Mip block after the PNG: starts 8, 0, 8192, 8192, 115329, ...; the tail
   holds the small mips as 4,4,0,32,32,data / 2,2,0,32,32,data / 1,1,1,0,0 -
   layout not pinned down yet.

## Cooked game packages: chunked compression

CookedPCConsole packages (epic 845 / licensee 120) carry a compressed-chunk
table in the summary: after the engine/cooker version fields comes
CompressionFlags=1, chunk count=1, then one 16-byte record
(UncompressedOffset, UncompressedSize, CompressedOffset, CompressedSize).
Example `UILibrary_DLCImages_SF.upk` (2781 bytes): record (173, 167016, 189, 2592);
the file really ends at 189+2592.

At CompressedOffset: FCompressedChunkHeader { Tag 0x9E2A83C1, ChunkSize 0x200000,
{CompSize, UncompSize}, then N x {CompSize, UncompSize} }, then the block bytes.
For that file: 2568 compressed -> 167016 uncompressed, block data at 213.

Tried and failed on the block bytes: raw deflate (-15), zlib (15/31/47),
LZO1X via python minilzo (out_len 167016, every start offset 190..420).
So XCOM 2's block codec is not the standard one these tools assume, or the
block has a prefix the trials did not hit. Cooked packages are therefore
read-only-by-guesswork for now; the writer should target editor format
(the format the SDK editor saves and that EngineResources.upk uses).

## Texture2D mip block (DefaultTexture, post-source-art)

After the PNG the bytes are (offsets relative to the export start):
  28431: 8, 0, 8192, 8192, 115329, <8192 bytes>
  36643: 128, 128, 0, 2048, 2048, 123545, <2048 bytes>
  38715: 64, 64, 0, 512, 512, 125617, <512 bytes>
  39251: 32, 32, 0, 128, ...
  39403: 16, 16, 0, 32, ...
  39459: 8, 8, 0, 8, ...
  39491: 4, 4, 0, 8, ...
A second similar run starts at 43695 (128,128,0,1024...) - not identified.
Records look like (SizeX, SizeY, 0, N, N, <id>, data). N is a DWORD count, not
bytes: 128x128 -> 2048 DWORDs = 8192 bytes = DXT1 for 16384 px (4 bpp); 64x64 ->
512 = 2048 bytes; 32x32 -> 128 = 512; 16x16 -> 32 = 128; 8x8 -> 8 = 32;
4x4 -> 8 (32 bytes, padded above the 8-byte block minimum). That fixes the
sizing rule; what is still open is that the 8-byte header at 28431 (8, 0, 8192,
8192, ...) does not fit the same record shape, and the 4x4/1x1 tail entries use
different counts (0x20), so more than one block shape exists in this export.

## Not done

- Mip record layout / DXT encoding path.
- Whether an editor-format (uncompressed) package loads from a mod folder;
  cooked game packages use chunked compression.
- The writer itself (`tools/upk_write.py`).

## Route 1 result: template clone (tools/make_art_upk.py)

Assembling a package from scratch is not needed. `UI_Grapple.upk`
(XComGame/Content/Common/Packages/UI_3D) holds one texture export
(`T_GrappleUI01`, 128x128, single DXT5 mip, 25715-byte serial blob) whose
layout is fixed for that size, so each icon is a copy of that blob with the
texture name and the DXT5 payload replaced:

- blob layout: properties (0..479) | source-art descriptor (16 bytes: 0, len,
  len, hash) + PNG | mip record `(8, 0, 16384, 16384, hash)` + 16384 bytes
  DXT5 | a second 2bpp mip run (PVRTC cache, left untouched) | GUID/zero tail.
- the DXT5 payload starts 20 bytes after the `IEND` chunk and is exactly
  `128*128` bytes (8bpp); lower mips do not exist (MipTailBaseIdx=7, UI
  texture, one level).
- package tables: header prefix (0..name_offset) | name table | import table |
  export table | header tail (depends + search-name section, copied verbatim)
  | export data. New texture names are appended to the name table, new exports
  clone `T_GrappleUI01`'s record (class_index -4 = Texture2D import,
  outer_index 4 = the template's `Textures` package export) and get fresh
  serial offsets; the template's own six exports stay in front.
- patched summary fields: total_header_size, name_count, export_count,
  import_offset, export_offset, depends_offset, unk_after_depends.

`make art` runs the builder and copies `Content/MachineWarfare_Art.upk`; the
generated `.upk` is git-ignored, the builder and the PNGs are not.
