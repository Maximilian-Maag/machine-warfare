#!/usr/bin/env python3
"""Build Art/MachineWarfare_Art.upk: the 24 icon textures as Texture2D exports.

Route 1 (template clone): every icon is a copy of the texture export that
ships in the SDK package UI_Grapple.upk (T_GrappleUI01, 128x128 DXT5,
single mip). Only the name and the DXT5 payload change, so the object layout
stays exactly what the SDK editor produced; the package is assembled from
that template's tables:

  header prefix (0..name_offset) | name table | import table | export table |
  header tail (depends + search tables, copied verbatim) | export data

The header tail is copied as-is; it holds no export counts, and the name
indices it uses stay valid because the template's names keep their order and
the new names are appended.

Run with the repo venv:  .venv/bin/python tools/make_art_upk.py
"""
import os
import struct
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from dxt import encode_dxt5, decode_dxt5  # noqa: E402

TEMPLATE = os.path.expanduser(
    "~/Games/Steam/steamapps/common/XCOM 2 War of the Chosen SDK/"
    "XComGame/Content/Common/Packages/UI_3D/UI_Grapple.upk")
TEMPLATE_TEX = "T_GrappleUI01"
SIZE = 128
OUT = os.path.join(ROOT, "Art", "MachineWarfare_Art.upk")

# Icons in a stable order.
ICONS = [
    "facility_mecha_workshop", "facility_refit_bay", "facility_salvage_yard",
    "facility_test_range", "facility_uplink_control",
    "class_gremlin", "class_drone", "class_mec", "class_heavy", "class_camo",
    "class_shiv",
    "module_third_arm", "module_plating", "module_targeting_module",
    "module_sensor_array", "module_jump_jets", "module_hover_conversion",
    "module_signal_jammer", "module_shield_projector", "module_pile_bunker",
    "module_repair_rig", "module_overdrive_core", "module_trojan_suite",
    "relic_rifle",
]


# ----------------------------------------------------------------- template

class Template:
    """Parsed slices of the UI_Grapple template package."""

    def __init__(self, path):
        d = open(path, "rb").read()
        self.d = d
        assert struct.unpack_from("<I", d, 0)[0] == 0x9E2A83C1
        self.epic, self.lic = struct.unpack_from("<HH", d, 4)
        (self.total_header, ) = struct.unpack_from("<i", d, 8)
        # folder FString at 12
        n = struct.unpack_from("<i", d, 12)[0]
        p = 12 + 4 + n
        self.flags = struct.unpack_from("<I", d, p)[0]
        (self.name_count, self.name_offset, self.export_count, self.export_offset,
         self.import_count, self.import_offset) = struct.unpack_from("<6i", d, p + 4)
        self.depends_offset, self.after_depends = struct.unpack_from("<2i", d, p + 28)
        self.header_prefix = d[:self.name_offset]
        self.name_bytes = d[self.name_offset:self.import_offset]
        self.import_bytes = d[self.import_offset:self.export_offset]
        self.export_bytes = d[self.export_offset:self.depends_offset]
        self.tail = d[self.depends_offset:self.total_header]
        self.names = self._parse_names(self.name_bytes, self.name_count)
        self.exports = self._parse_exports(self.export_bytes, self.export_count)
        for e in self.exports:
            e["name"] = self.names[e["name_index"]][0]
        # export data, in export-table order
        self.export_data = {}
        for e in self.exports:
            self.export_data[e["name"]] = d[e["serial_offset"]:
                                            e["serial_offset"] + e["serial_size"]]

    @staticmethod
    def _parse_names(raw, count):
        out = []
        p = 0
        for _ in range(count):
            n = struct.unpack_from("<i", raw, p)[0]
            p += 4
            s = raw[p:p + n].split(b"\0")[0].decode("latin1")
            p += n
            flags = struct.unpack_from("<Q", raw, p)[0]
            p += 8
            out.append((s, flags))
        assert p == len(raw), (p, len(raw))
        return out

    @staticmethod
    def _parse_exports(raw, count):
        out = []
        p = 0
        for _ in range(count):
            e = {}
            e["class_index"], e["super_index"], e["outer_index"] = struct.unpack_from("<3i", raw, p)
            p += 12
            e["name_index"], e["name_number"] = struct.unpack_from("<2i", raw, p)
            p += 8
            (e["archetype"], ) = struct.unpack_from("<i", raw, p)
            p += 4
            (e["object_flags"], ) = struct.unpack_from("<Q", raw, p)
            p += 8
            e["serial_size"], e["serial_offset"] = struct.unpack_from("<2i", raw, p)
            p += 8
            (cc, ) = struct.unpack_from("<i", raw, p)
            p += 4
            assert cc == 0
            (e["export_flags"], ) = struct.unpack_from("<I", raw, p)
            p += 4
            (gc, ) = struct.unpack_from("<i", raw, p)
            p += 4
            assert gc == 0
            e["package_guid"] = raw[p:p + 16]
            p += 16
            out.append(e)
        assert p == len(raw), (p, len(raw))
        return out


# ------------------------------------------------------------------ texture

def mip_payload_offset(blob):
    """Offset of the DXT5 128x128 payload inside the T_GrappleUI01 export."""
    # properties end at a 'None' entry; then the source-art block (0, len,
    # len, ?) and the PNG; then the mip record (8, 0, 16384, 16384, hash).
    png = blob.find(b"\x89PNG")
    assert png > 0
    iend = blob.find(b"IEND", png)
    after = iend + 8
    hdr = struct.unpack_from("<5i", blob, after)
    assert hdr[0] == 8 and hdr[2] == hdr[3] == SIZE * SIZE
    return after + 20, hdr[2]


def make_icon_blob(template_blob, png_path, log):
    off, length = mip_payload_offset(template_blob)
    im = Image.open(png_path).convert("RGBA")
    # the icons are 1024x1024 with a flat #0d1418 background: trim to the
    # square and resample once, no alpha tricks
    im = im.resize((SIZE, SIZE), getattr(Image, "Resampling", Image).LANCZOS)
    a = np.asarray(im)
    enc = encode_dxt5(a)
    assert len(enc) == length, (len(enc), length)
    dec = decode_dxt5(enc, SIZE, SIZE)
    mse = ((a.astype(float) - dec.astype(float)) ** 2).mean()
    log.append((os.path.basename(png_path), round(10 * np.log10(255 * 255 / mse), 2)))
    return template_blob[:off] + enc + template_blob[off + length:]


# ------------------------------------------------------------------- package

def build():
    t = Template(TEMPLATE)
    base = [e for e in t.exports if e["name"] == TEMPLATE_TEX][0]
    template_blob = t.export_data[TEMPLATE_TEX]

    log = []
    new_blobs = []
    for name in ICONS:
        new_blobs.append(make_icon_blob(template_blob, os.path.join(ROOT, "Art", name + ".png"), log))

    # names: template entries kept in order, then the icon names
    names = list(t.names)
    name_flags = [f for s, f in t.names if s == TEMPLATE_TEX][0]
    name_index = {}
    for name in ICONS:
        name_index[name] = len(names)
        names.append((name, name_flags))

    name_bytes = bytearray()
    for s, fl in names:
        raw = s.encode("latin1") + b"\0"
        name_bytes += struct.pack("<i", len(raw)) + raw + struct.pack("<Q", fl)

    # exports: template exports, then one clone of the template texture per icon
    exports = []
    for e in t.exports:
        exports.append(dict(e, data=t.export_data[e["name"]]))
    for name, blob in zip(ICONS, new_blobs):
        e = dict(base)
        e["name_index"] = name_index[name]
        e["name_number"] = 0
        e["data"] = blob
        exports.append(e)

    export_bytes = bytearray()
    for e in exports:
        export_bytes += struct.pack("<3i", e["class_index"], e["super_index"], e["outer_index"])
        export_bytes += struct.pack("<2i", e["name_index"], e["name_number"])
        export_bytes += struct.pack("<i", e["archetype"])
        export_bytes += struct.pack("<Q", e["object_flags"])
        export_bytes += struct.pack("<2i", e["serial_size"], e["serial_offset"])
        export_bytes += struct.pack("<i", 0)          # component map count
        export_bytes += struct.pack("<I", e["export_flags"])
        export_bytes += struct.pack("<i", 0)          # generation net object count
        export_bytes += e["package_guid"]

    # lay the header out: prefix | names | imports | exports | tail
    name_off = len(t.header_prefix)
    import_off = name_off + len(name_bytes)
    export_off = import_off + len(t.import_bytes)
    depends_off = export_off + len(export_bytes)
    total_header = depends_off + len(t.tail)

    # data after the header: template exports first (original order), then icons
    data_start = total_header
    data = bytearray()
    for e in exports:
        e["serial_offset"] = data_start + len(data)
        e["serial_size"] = len(e["data"])
        data += e["data"]

    # rebuild export table with final offsets
    export_bytes = bytearray()
    for e in exports:
        export_bytes += struct.pack("<3i", e["class_index"], e["super_index"], e["outer_index"])
        export_bytes += struct.pack("<2i", e["name_index"], e["name_number"])
        export_bytes += struct.pack("<i", e["archetype"])
        export_bytes += struct.pack("<Q", e["object_flags"])
        export_bytes += struct.pack("<2i", e["serial_size"], e["serial_offset"])
        export_bytes += struct.pack("<i", 0)
        export_bytes += struct.pack("<I", e["export_flags"])
        export_bytes += struct.pack("<i", 0)
        export_bytes += e["package_guid"]
    assert len(export_bytes) == depends_off - export_off

    prefix = bytearray(t.header_prefix)
    # total_header_size at 8 (i32)
    struct.pack_into("<i", prefix, 8, total_header)
    # folder FString is at 12; flags and the six counts follow it
    n = struct.unpack_from("<i", prefix, 12)[0]
    p = 12 + 4 + n
    struct.pack_into("<6i", prefix, p + 4, len(names), name_off, len(exports), export_off,
                     t.import_count, import_off)
    struct.pack_into("<2i", prefix, p + 28, depends_off, t.after_depends + (depends_off - t.depends_offset))

    out = bytes(prefix) + bytes(name_bytes) + t.import_bytes + bytes(export_bytes) + t.tail + bytes(data)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    open(OUT, "wb").write(out)

    print("wrote", OUT, len(out), "bytes;", len(exports), "exports;", len(names), "names")
    worst = min(log, key=lambda x: x[1])
    print("PSNR per icon: min %.2f (%s), max %.2f" % (worst[1], worst[0], max(x[1] for x in log)))
    return out


if __name__ == "__main__":
    build()
