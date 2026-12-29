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

## Not done

- Mip record layout / DXT encoding path.
- Whether an editor-format (uncompressed) package loads from a mod folder;
  cooked game packages use chunked compression.
- The writer itself (`tools/upk_write.py`).
