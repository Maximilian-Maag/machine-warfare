"""Minimal BC3 (DXT5) encoder/decoder, pure Python + numpy.

Only what MachineWaterfare's icon package needs: RGBA images whose side is a
multiple of 4, top-down rows, one 16-byte block per 4x4 pixels:
  alpha: 8 bytes (a0, a1, 16 x 3-bit indices packed LSB-first)
  colour: 8 bytes BC1-style (c0, c1 RGB565, 16 x 2-bit indices)
"""
import numpy as np


def _rgb565_pack(r, g, b):
    return ((int(r) >> 3) << 11) | ((int(g) >> 2) << 5) | (int(b) >> 3)


def _rgb565_unpack(c):
    r = (c >> 11) & 0x1F
    g = (c >> 5) & 0x3F
    b = c & 0x1F
    return ((r << 3) | (r >> 2), (g << 2) | (g >> 4), (b << 3) | (b >> 2))


def _bc1_palette(c0, c1):
    p0 = _rgb565_unpack(c0)
    p1 = _rgb565_unpack(c1)
    if c0 > c1:
        p2 = tuple((2 * p0[i] + p1[i]) // 3 for i in range(3))
        p3 = tuple((p0[i] + 2 * p1[i]) // 3 for i in range(3))
        return [p0, p1, p2, p3]
    p2 = tuple((p0[i] + p1[i]) // 2 for i in range(3))
    return [p0, p1, p2, (0, 0, 0)]


def _alpha_palette(a0, a1):
    if a0 > a1:
        return [a0, a1] + [((7 - i) * a0 + i * a1) // 7 for i in range(1, 7)]
    return [a0, a1] + [((5 - i) * a0 + i * a1) // 5 for i in range(1, 5)] + [0, 255]


def _encode_block(rgba):
    """rgba: 4x4x4 uint8 -> 16 bytes."""
    px = rgba.reshape(16, 4).astype(np.int32)
    r, g, b, a = px[:, 0], px[:, 1], px[:, 2], px[:, 3]

    # --- alpha ---
    a0 = int(a.max())
    a1 = int(a.min())
    ap = _alpha_palette(a0, a1)
    idx = np.argmin(np.abs(a[:, None] - np.array(ap)[None, :]), axis=1)
    bits = 0
    for i, v in enumerate(idx):
        bits |= int(v) << (3 * i)
    alpha = bytes([a0, a1]) + bits.to_bytes(6, "little")

    # --- colour: the two block colours farthest apart (bounding box by
    # max pairwise distance), then quantise to RGB565 ---
    rgb = px[:, :3]
    d2 = ((rgb[:, None, :] - rgb[None, :, :]) ** 2).sum(axis=2)
    flat = int(np.argmax(d2))
    hi, lo = divmod(flat, 16)
    c0 = _rgb565_pack(rgb[hi, 0], rgb[hi, 1], rgb[hi, 2])
    c1 = _rgb565_pack(rgb[lo, 0], rgb[lo, 1], rgb[lo, 2])
    if c0 < c1:
        c0, c1 = c1, c0
    if c0 == c1:
        c1 = max(0, c0 - 1)  # keep 4-colour mode (c0 > c1)
    pal = np.array(_bc1_palette(c0, c1), dtype=np.int32)
    d = ((px[:, :3][:, None, :] - pal[None, :, :]) ** 2).sum(axis=2)
    ci = np.argmin(d, axis=1)
    cbits = 0
    for i, v in enumerate(ci):
        cbits |= int(v) << (2 * i)
    colour = c0.to_bytes(2, "little") + c1.to_bytes(2, "little") + cbits.to_bytes(4, "little")
    return alpha + colour


def encode_dxt5(img):
    """img: HxWx4 uint8 (H, W multiples of 4) -> bytes."""
    h, w = img.shape[0], img.shape[1]
    assert h % 4 == 0 and w % 4 == 0
    out = bytearray()
    for by in range(0, h, 4):
        for bx in range(0, w, 4):
            out += _encode_block(img[by:by + 4, bx:bx + 4])
    return bytes(out)


def decode_dxt5(data, w, h):
    out = np.zeros((h, w, 4), dtype=np.uint8)
    p = 0
    for by in range(0, h, 4):
        for bx in range(0, w, 4):
            blk = data[p:p + 16]
            p += 16
            a0, a1 = blk[0], blk[1]
            bits = int.from_bytes(blk[2:8], "little")
            ap = _alpha_palette(a0, a1)
            c0 = int.from_bytes(blk[8:10], "little")
            c1 = int.from_bytes(blk[10:12], "little")
            cp = _bc1_palette(c0, c1)
            cbits = int.from_bytes(blk[12:16], "little")
            for i in range(16):
                row, col = divmod(i, 4)
                ai = (bits >> (3 * i)) & 7
                ci = (cbits >> (2 * i)) & 3
                out[by + row, bx + col] = (*cp[ci], ap[ai])
    return out
