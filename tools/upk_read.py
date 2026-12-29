#!/usr/bin/env python3
"""Reader for XCOM 2 UE3.5 packages (.upk / .u / .umap).

Written while working out how to mint a texture package from scratch
(Art/UPK_FORMAT.md). Reads the summary header, the name table, the import
table, the export table and (for Texture2D exports) the tagged property list.

Verified against SDK packages, e.g.
  XCOM 2 War of the Chosen SDK/Engine/Content/EngineResources.upk
where the export table ends exactly at DependsOffset and names/imports resolve.

Compressed game packages (CookedPCConsole) have LZO-compressed tables and are
not handled here; pass an editor-format package.
"""
import struct
import sys


class Reader:
    def __init__(self, data):
        self.d = data
        self.p = 0

    def u32(self):
        v = struct.unpack_from("<I", self.d, self.p)[0]
        self.p += 4
        return v

    def i32(self):
        v = struct.unpack_from("<i", self.d, self.p)[0]
        self.p += 4
        return v

    def u64(self):
        v = struct.unpack_from("<Q", self.d, self.p)[0]
        self.p += 8
        return v

    def fstr(self):
        n = self.i32()
        if n == 0:
            return ""
        if n < 0:
            n = -n
        raw = self.d[self.p:self.p + n]
        self.p += n
        return raw.split(b"\0")[0].decode("latin1")


class Package:
    def __init__(self, path):
        self.d = open(path, "rb").read()
        self.parse_header()
        self.parse_names()
        self.parse_imports()
        self.parse_exports()

    def parse_header(self):
        r = Reader(self.d)
        h = {}
        h["tag"] = r.u32()
        packed = r.u32()
        h["epic"] = packed & 0xFFFF
        h["licensee"] = (packed >> 16) & 0xFFFF
        h["total_header_size"] = r.i32()
        h["folder"] = r.fstr()
        h["flags"] = r.u32()
        h["name_count"] = r.i32()
        h["name_offset"] = r.i32()
        h["export_count"] = r.i32()
        h["export_offset"] = r.i32()
        h["import_count"] = r.i32()
        h["import_offset"] = r.i32()
        h["depends_offset"] = r.i32()
        h["unk_after_depends"] = r.i32()
        # Fields after this point have only been checked on editor packages
        # (epic 845): zeros, a GUID, generations, engine/cooker version.
        self.header = h

    def parse_names(self):
        r = Reader(self.d)
        r.p = self.header["name_offset"]
        self.names = []
        for _ in range(self.header["name_count"]):
            s = r.fstr()
            r.u64()  # name flags
            self.names.append(s)

    def name(self, idx):
        return self.names[idx] if 0 <= idx < len(self.names) else f"<{idx}>"

    def parse_imports(self):
        r = Reader(self.d)
        r.p = self.header["import_offset"]
        self.imports = []
        for _ in range(self.header["import_count"]):
            cp = (r.i32(), r.i32())
            cn = (r.i32(), r.i32())
            pkg = r.i32()
            on = (r.i32(), r.i32())
            self.imports.append({
                "class_package": self.name(cp[0]),
                "class_name": self.name(cn[0]),
                "package_index": pkg,
                "object_name": self.name(on[0]),
            })

    def parse_exports(self):
        r = Reader(self.d)
        r.p = self.header["export_offset"]
        self.exports = []
        for _ in range(self.header["export_count"]):
            e = {}
            e["class_index"] = r.i32()
            e["super_index"] = r.i32()
            e["outer_index"] = r.i32()
            e["name"] = self.name(r.i32())
            r.i32()  # name number
            e["archetype"] = r.i32()
            e["object_flags"] = r.u64()
            e["serial_size"] = r.i32()
            e["serial_offset"] = r.i32()
            cc = r.i32()
            e["component_map"] = []
            for _ in range(cc):
                nm = self.name(r.i32())
                r.i32()
                e["component_map"].append((nm, r.i32()))
            e["export_flags"] = r.u32()
            gc = r.i32()
            e["gen_net_object_count"] = [r.i32() for _ in range(gc)]
            e["package_guid"] = [r.u32() for _ in range(4)]
            self.exports.append(e)
        self.exports_end = r.p

    def export_class(self, e):
        ci = e["class_index"]
        if ci < 0:
            imp = self.imports[-ci - 1]
            return imp["class_name"]
        return self.name(0)

    def properties(self, e):
        """Tagged property list of an export (editor format)."""
        off = e["serial_offset"]
        r = Reader(self.d)
        r.p = off
        r.i32()  # unknown leading int (11 on DefaultTexture, 8 on Gray)
        props = []
        while True:
            nm = self.name(r.i32())
            r.i32()
            if nm == "None":
                break
            ty = self.name(r.i32())
            r.i32()
            size = r.i32()
            arr = r.i32()
            extra = None
            if ty in ("ByteProperty", "StructProperty", "ArrayProperty"):
                extra = self.name(r.i32())
                r.i32()
            if ty == "BoolProperty":
                val = r.d[r.p]
                r.p += 1
                props.append((nm, ty, arr, val, extra))
                continue
            val = r.d[r.p:r.p + size]
            r.p += size
            props.append((nm, ty, arr, val, extra))
        return props, r.p

    def dump(self):
        print("epic %d licensee %d header %d names %d@%d imports %d@%d exports %d@%d depends %d"
              % (self.header["epic"], self.header["licensee"],
                 self.header["total_header_size"],
                 self.header["name_count"], self.header["name_offset"],
                 self.header["import_count"], self.header["import_offset"],
                 self.header["export_count"], self.header["export_offset"],
                 self.header["depends_offset"]))
        for i, imp in enumerate(self.imports):
            print("  import[%d] %s %s %s pkg=%d" % (i + 1, imp["class_package"],
                                                   imp["class_name"], imp["object_name"],
                                                   imp["package_index"]))
        for e in self.exports:
            print("  export %-28s class=%d super=%d outer=%d size=%d off=%d"
                  % (e["name"], e["class_index"], e["super_index"], e["outer_index"],
                     e["serial_size"], e["serial_offset"]))


if __name__ == "__main__":
    pkg = Package(sys.argv[1])
    pkg.dump()
    if len(sys.argv) > 2:
        want = sys.argv[2]
        for e in pkg.exports:
            if e["name"] == want:
                props, end = pkg.properties(e)
                print("properties end at relative", end - e["serial_offset"], "of", e["serial_size"])
                for nm, ty, arr, val, extra in props:
                    v = val.hex() if isinstance(val, (bytes, bytearray)) else val
                    print("   ", nm, ty, arr, extra, str(v)[:32])
