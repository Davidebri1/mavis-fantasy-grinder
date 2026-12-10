import zlib from 'node:zlib';

/* --- minimal PNG decoder (8-bit, non-interlaced, RGB/RGBA) --- */
export function decodePng(buf){
  if (buf.readUInt32BE(0) !== 0x89504e47) throw new Error('not a png');
  let off = 8, width = 0, height = 0, colorType = 0, interlace = 0;
  const idat = [];
  while (off < buf.length){
    const len = buf.readUInt32BE(off);
    const type = buf.toString('ascii', off + 4, off + 8);
    const data = buf.subarray(off + 8, off + 8 + len);
    if (type === 'IHDR'){
      width = data.readUInt32BE(0); height = data.readUInt32BE(4);
      colorType = data[9]; interlace = data[12];
    } else if (type === 'IDAT') idat.push(data);
    else if (type === 'IEND') break;
    off += 12 + len;
  }
  if (interlace !== 0) throw new Error('interlaced png unsupported');
  const channels = colorType === 6 ? 4 : colorType === 2 ? 3 : 0;
  if (!channels) throw new Error('color type ' + colorType + ' unsupported');
  const bpp = channels, stride = width * bpp;
  const raw = zlib.inflateSync(Buffer.concat(idat));
  const out = Buffer.alloc(height * stride);
  let pos = 0;
  for (let y = 0; y < height; y++){
    const filter = raw[pos++];
    const line = raw.subarray(pos, pos + stride); pos += stride;
    const prev = y > 0 ? out.subarray((y - 1) * stride, y * stride) : null;
    const cur = out.subarray(y * stride, (y + 1) * stride);
    for (let x = 0; x < stride; x++){
      const a = x >= bpp ? cur[x - bpp] : 0;
      const b = prev ? prev[x] : 0;
      const c = (prev && x >= bpp) ? prev[x - bpp] : 0;
      let v = line[x];
      if (filter === 1) v = (v + a) & 255;
      else if (filter === 2) v = (v + b) & 255;
      else if (filter === 3) v = (v + ((a + b) >> 1)) & 255;
      else if (filter === 4){
        const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
        v = (v + ((pa <= pb && pa <= pc) ? a : (pb <= pc ? b : c))) & 255;
      }
      cur[x] = v;
    }
  }
  return { width, height, channels, data: out };
}

export function pixelStats(png){
  const { width, height, channels, data } = decodePng(png);
  let hh = 2166136261 >>> 0, luma = 0, n = 0, bright = 0;
  const colors = new Set();
  const bbox = { x0: width, y0: height, x1: -1, y1: -1 };
  const step = Math.max(1, Math.floor(Math.min(width, height) / 300));
  for (let y = 0; y < height; y += step){
    for (let x = 0; x < width; x += step){
      const i = (y * width + x) * channels;
      const r = data[i], g = data[i + 1], b = data[i + 2];
      const l = 0.2126 * r + 0.7152 * g + 0.0722 * b;
      luma += l; n++;
      hh ^= r; hh = Math.imul(hh, 16777619) >>> 0;
      hh ^= g; hh = Math.imul(hh, 16777619) >>> 0;
      hh ^= b; hh = Math.imul(hh, 16777619) >>> 0;
      colors.add(((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3));
      if (l > 140){
        bright++;
        if (x < bbox.x0) bbox.x0 = x;
        if (y < bbox.y0) bbox.y0 = y;
        if (x > bbox.x1) bbox.x1 = x;
        if (y > bbox.y1) bbox.y1 = y;
      }
    }
  }
  return {
    width, height,
    pixelHash: hh.toString(16),
    uniqueColors: colors.size,
    meanLuma: +(luma / n).toFixed(2),
    brightPixelPct: +((bright / n) * 100).toFixed(3),
    brightBox: bbox.x1 < 0 ? null : { x0: bbox.x0, y0: bbox.y0, x1: bbox.x1, y1: bbox.y1 }
  };
}

/* ascii luminance map so the layout can be reviewed as text */
export function asciiMap(png, cols){
  const { width, height, channels, data } = decodePng(png);
  const rows = Math.max(6, Math.round(cols * (height / width) * 0.5));
  const ramp = ' .:-=+*#%@';
  const lines = [];
  for (let r = 0; r < rows; r++){
    let line = '';
    const y0 = Math.floor(r * height / rows), y1 = Math.max(y0 + 1, Math.floor((r + 1) * height / rows));
    for (let c = 0; c < cols; c++){
      const x0 = Math.floor(c * width / cols), x1 = Math.max(x0 + 1, Math.floor((c + 1) * width / cols));
      let sum = 0, n = 0, peak = 0;
      for (let y = y0; y < y1; y += 2){
        for (let x = x0; x < x1; x += 2){
          const i = (y * width + x) * channels;
          const l = 0.2126 * data[i] + 0.7152 * data[i + 1] + 0.0722 * data[i + 2];
          sum += l; n++;
          if (l > peak) peak = l;
        }
      }
      const avg = n ? sum / n : 0;
      const v = Math.max(avg / 255 * 0.75, peak / 255 * 0.55);
      line += ramp[Math.min(ramp.length - 1, Math.floor(v * ramp.length))];
    }
    lines.push(line);
  }
  return lines.join('\n');
}


/* WCAG contrast estimate for text rendered over the scene.
   text luminance = 99th percentile of the rect (glyph pixels)
   background luminance = median of the rect (the gradient behind the glyphs) */
export function textContrast(png, rect, dsf){
  const { width, height, channels, data } = decodePng(png);
  const rel = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); };
  const lums = [];
  const x0 = Math.max(0, Math.round(rect.x * dsf)), x1 = Math.min(width, Math.round((rect.x + rect.w) * dsf));
  const y0 = Math.max(0, Math.round(rect.y * dsf)), y1 = Math.min(height, Math.round((rect.y + rect.h) * dsf));
  for (let y = y0; y < y1; y++){
    for (let x = x0; x < x1; x++){
      const i = (y * width + x) * channels;
      lums.push(0.2126 * rel(data[i]) + 0.7152 * rel(data[i + 1]) + 0.0722 * rel(data[i + 2]));
    }
  }
  if (!lums.length) return null;
  lums.sort((a, b) => a - b);
  const median = lums[Math.floor(lums.length * 0.5)];
  const text = lums[Math.min(lums.length - 1, Math.floor(lums.length * 0.99))];
  const ratio = (a, b) => { const hi = Math.max(a, b), lo = Math.min(a, b); return +((hi + 0.05) / (lo + 0.05)).toFixed(2); };
  return { textL: +text.toFixed(4), bgL: +median.toFixed(4), ratio: ratio(text, median), samples: lums.length };
}
