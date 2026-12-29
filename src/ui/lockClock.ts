/**
 * Authentic iOS 26 tall, stretched Liquid Glass Lock Screen clock (HH:MM)
 * built with explicit even-odd SVG paths — identical geometry to our verified
 * Flutter clock with crisp translucent glass fill & specular rim highlight.
 */

function rrectPath(
  x: number,
  y: number,
  w: number,
  h: number,
  r: number,
): string {
  const rad = Math.min(r, w / 2, h / 2);
  const x2 = x + w;
  const y2 = y + h;
  return (
    `M ${x + rad} ${y} ` +
    `H ${x2 - rad} ` +
    `A ${rad} ${rad} 0 0 1 ${x2} ${y + rad} ` +
    `V ${y2 - rad} ` +
    `A ${rad} ${rad} 0 0 1 ${x2 - rad} ${y2} ` +
    `H ${x + rad} ` +
    `A ${rad} ${rad} 0 0 1 ${x} ${y2 - rad} ` +
    `V ${y + rad} ` +
    `A ${rad} ${rad} 0 0 1 ${x + rad} ${y} Z`
  );
}

function buildDigitPath(digit: number, w: number, h: number): string {
  const t = w * 0.205;
  const ty = t * 1.06;

  switch (digit) {
    case 0: {
      const r = w * 0.48;
      return (
        rrectPath(0, 0, w, h, r) +
        ' ' +
        rrectPath(t, ty, w - t * 2, h - ty * 2, Math.max(4, r - t))
      );
    }
    case 1: {
      const sx = w * 0.54;
      const beakX = w * 0.14;
      const beakTopY = h * 0.105;
      return (
        `M ${sx} 0 L ${sx + t} 0 L ${sx + t} ${h} L ${sx} ${h} ` +
        `L ${sx} ${ty * 1.25} L ${beakX} ${beakTopY + ty * 1.02} ` +
        `L ${beakX} ${beakTopY} Z`
      );
    }
    case 2:
      return (
        `M 0 ${h * 0.25} ` +
        `C 0 ${h * 0.05}, ${w * 0.18} 0, ${w * 0.5} 0 ` +
        `C ${w * 0.82} 0, ${w} ${h * 0.06}, ${w} ${h * 0.24} ` +
        `C ${w} ${h * 0.48}, ${w * 0.62} ${h * 0.66}, ${t * 1.18} ${h - ty} ` +
        `L ${w} ${h - ty} L ${w} ${h} L 0 ${h} L 0 ${h - ty * 0.95} ` +
        `C ${w * 0.4} ${h * 0.6}, ${w - t} ${h * 0.43}, ${w - t} ${h * 0.24} ` +
        `C ${w - t} ${h * 0.12}, ${w * 0.74} ${ty}, ${w * 0.5} ${ty} ` +
        `C ${w * 0.26} ${ty}, ${t} ${h * 0.12}, ${t} ${h * 0.25} Z`
      );
    case 3: {
      const midY = h * 0.48;
      return (
        `M ${w * 0.04} ${h * 0.22} ` +
        `C ${w * 0.04} ${h * 0.04}, ${w * 0.22} 0, ${w * 0.5} 0 ` +
        `C ${w * 0.8} 0, ${w * 0.96} ${h * 0.06}, ${w * 0.96} ${h * 0.23} ` +
        `C ${w * 0.96} ${h * 0.37}, ${w * 0.86} ${midY - h * 0.04}, ${w * 0.68} ${midY} ` +
        `C ${w * 0.9} ${midY + h * 0.04}, ${w} ${midY + h * 0.12}, ${w} ${h * 0.75} ` +
        `C ${w} ${h * 0.94}, ${w * 0.8} ${h}, ${w * 0.5} ${h} ` +
        `C ${w * 0.18} ${h}, 0 ${h * 0.94}, 0 ${h * 0.76} ` +
        `L ${t} ${h * 0.76} ` +
        `C ${t} ${h * 0.89}, ${w * 0.26} ${h - ty}, ${w * 0.5} ${h - ty} ` +
        `C ${w * 0.74} ${h - ty}, ${w - t} ${h * 0.89}, ${w - t} ${h * 0.75} ` +
        `C ${w - t} ${midY + h * 0.1}, ${w * 0.76} ${midY + ty * 0.48}, ${w * 0.38} ${midY + ty * 0.48} ` +
        `L ${w * 0.38} ${midY - ty * 0.48} ` +
        `C ${w * 0.74} ${midY - ty * 0.48}, ${w * 0.96 - t} ${h * 0.36}, ${w * 0.96 - t} ${h * 0.23} ` +
        `C ${w * 0.96 - t} ${h * 0.11}, ${w * 0.74} ${ty}, ${w * 0.5} ${ty} ` +
        `C ${w * 0.26} ${ty}, ${w * 0.04 + t} ${h * 0.11}, ${w * 0.04 + t} ${h * 0.22} Z`
      );
    }
    case 4: {
      const sx = w * 0.62;
      const barY = h * 0.7;
      const diagHorizT = t * 1.12;
      const innerTopY = barY * (diagHorizT / sx);
      return (
        `M ${sx} 0 L ${sx + t} 0 L ${sx + t} ${barY} L ${w} ${barY} ` +
        `L ${w} ${barY + ty} L ${sx + t} ${barY + ty} L ${sx + t} ${h} ` +
        `L ${sx} ${h} L ${sx} ${barY + ty} L 0 ${barY + ty} L 0 ${barY} Z ` +
        `M ${sx} ${innerTopY} L ${sx} ${barY} L ${diagHorizT} ${barY} Z`
      );
    }
    case 5: {
      const leftX = w * 0.05;
      return (
        `M ${leftX} 0 L ${w * 0.94} 0 L ${w * 0.94} ${ty} ` +
        `L ${leftX + t} ${ty} L ${leftX + t} ${h * 0.4} ` +
        `C ${w * 0.34} ${h * 0.34}, ${w * 0.7} ${h * 0.34}, ${w * 0.87} ${h * 0.43} ` +
        `C ${w} ${h * 0.5}, ${w} ${h * 0.6}, ${w} ${h * 0.7} ` +
        `C ${w} ${h * 0.92}, ${w * 0.82} ${h}, ${w * 0.5} ${h} ` +
        `C ${w * 0.18} ${h}, 0 ${h * 0.92}, 0 ${h * 0.76} ` +
        `L ${t} ${h * 0.76} ` +
        `C ${t} ${h * 0.88}, ${w * 0.26} ${h - ty}, ${w * 0.5} ${h - ty} ` +
        `C ${w * 0.74} ${h - ty}, ${w - t} ${h * 0.88}, ${w - t} ${h * 0.7} ` +
        `C ${w - t} ${h * 0.51}, ${w * 0.76} ${h * 0.42}, ${w * 0.5} ${h * 0.42} ` +
        `C ${w * 0.3} ${h * 0.42}, ${w * 0.16} ${h * 0.46}, ${leftX} ${h * 0.5} Z`
      );
    }
    case 6: {
      const bowlTop = h * 0.38;
      const innerR = Math.max(4, (w - t * 2) * 0.48);
      return (
        `M ${w - t} ${h * 0.22} L ${w} ${h * 0.22} ` +
        `C ${w} ${h * 0.05}, ${w * 0.8} 0, ${w * 0.5} 0 ` +
        `C ${w * 0.18} 0, 0 ${h * 0.07}, 0 ${h * 0.28} ` +
        `L 0 ${h * 0.74} ` +
        `C 0 ${h * 0.94}, ${w * 0.18} ${h}, ${w * 0.5} ${h} ` +
        `C ${w * 0.82} ${h}, ${w} ${h * 0.94}, ${w} ${h * 0.74} ` +
        `L ${w} ${h * 0.64} ` +
        `C ${w} ${h * 0.44}, ${w * 0.8} ${bowlTop}, ${w * 0.52} ${bowlTop} ` +
        `C ${w * 0.32} ${bowlTop}, ${w * 0.18} ${h * 0.42}, ${t} ${h * 0.47} ` +
        `L ${t} ${h * 0.27} ` +
        `C ${t} ${h * 0.12}, ${w * 0.26} ${ty}, ${w * 0.5} ${ty} ` +
        `C ${w * 0.74} ${ty}, ${w - t} ${h * 0.12}, ${w - t} ${h * 0.22} Z ` +
        rrectPath(t, bowlTop + ty, w - t * 2, h - ty - (bowlTop + ty), innerR)
      );
    }
    case 7:
      return (
        `M 0 0 L ${w} 0 L ${w} ${ty} L ${w * 0.44} ${h} ` +
        `L ${w * 0.44 - t} ${h} L ${w - t * 1.15} ${ty} L 0 ${ty} Z`
      );
    case 8: {
      const midY = h * 0.48;
      const upperR = Math.max(4, (w * 0.94 - t * 2) * 0.48);
      const lowerR = Math.max(4, (w - t * 2) * 0.48);
      return (
        `M ${w * 0.03} ${h * 0.22} ` +
        `C ${w * 0.03} ${h * 0.05}, ${w * 0.2} 0, ${w * 0.5} 0 ` +
        `C ${w * 0.8} 0, ${w * 0.97} ${h * 0.05}, ${w * 0.97} ${h * 0.22} ` +
        `C ${w * 0.97} ${h * 0.37}, ${w * 0.89} ${midY - h * 0.04}, ${w * 0.8} ${midY} ` +
        `C ${w * 0.93} ${midY + h * 0.04}, ${w} ${midY + h * 0.12}, ${w} ${h * 0.74} ` +
        `C ${w} ${h * 0.94}, ${w * 0.82} ${h}, ${w * 0.5} ${h} ` +
        `C ${w * 0.18} ${h}, 0 ${h * 0.94}, 0 ${h * 0.74} ` +
        `C 0 ${midY + h * 0.12}, ${w * 0.07} ${midY + h * 0.04}, ${w * 0.2} ${midY} ` +
        `C ${w * 0.11} ${midY - h * 0.04}, ${w * 0.03} ${h * 0.37}, ${w * 0.03} ${h * 0.22} Z ` +
        rrectPath(
          w * 0.03 + t,
          ty,
          w * 0.94 - t * 2,
          midY - ty * 1.46,
          upperR,
        ) +
        ' ' +
        rrectPath(
          t,
          midY + ty * 0.48,
          w - t * 2,
          h - ty - (midY + ty * 0.48),
          lowerR,
        )
      );
    }
    case 9:
      return buildDigitPath(6, w, h);
    default:
      return buildDigitPath(0, w, h);
  }
}

export function renderGlassClockSvg(hour: number, minute: number): string {
  const hStr = String(hour).padStart(2, '0');
  const mStr = String(minute).padStart(2, '0');
  const digits = [
    Number(hStr[0]),
    Number(hStr[1]),
    Number(mStr[0]),
    Number(mStr[1]),
  ];

  const vh = 200;
  const vw = vh * 1.66;
  const digitW = vw * 0.198;
  const gap = vw * 0.026;
  const colonW = vw * 0.148;
  const totalW = digitW * 4 + gap * 2 + colonW;
  const startX = (vw - totalW) / 2;

  const xs = [
    startX,
    startX + digitW + gap,
    startX + digitW * 2 + gap + colonW,
    startX + digitW * 3 + gap * 2 + colonW,
  ];
  const colonX = xs[1] + digitW + colonW / 2;
  const dotR = digitW * 0.135;

  const digitEls = digits
    .map((d, idx) => {
      const path = buildDigitPath(d, digitW, vh);
      const transform =
        d === 9
          ? `translate(${xs[idx] + digitW}, ${vh}) rotate(180)`
          : `translate(${xs[idx]}, 0)`;
      return `<path d="${path}" transform="${transform}"/>`;
    })
    .join('');

  const colonEls =
    `<circle cx="${colonX}" cy="${vh * 0.34}" r="${dotR}"/>` +
    `<circle cx="${colonX}" cy="${vh * 0.66}" r="${dotR}"/>`;

  return `<svg class="lock-clock-svg" viewBox="0 0 ${vw} ${vh}" role="img" aria-label="${hStr}:${mStr} Alkmaar time">
    <defs>
      <linearGradient id="clk-fill" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="#D0D5F4" stop-opacity="0.72"/>
        <stop offset="36%" stop-color="#929AC8" stop-opacity="0.48"/>
        <stop offset="68%" stop-color="#6A72A0" stop-opacity="0.40"/>
        <stop offset="100%" stop-color="#D8DDF8" stop-opacity="0.66"/>
      </linearGradient>
      <linearGradient id="clk-sheen" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.34"/>
        <stop offset="26%" stop-color="#FFFFFF" stop-opacity="0.08"/>
        <stop offset="65%" stop-color="#FFFFFF" stop-opacity="0"/>
        <stop offset="100%" stop-color="#CBD1FA" stop-opacity="0.24"/>
      </linearGradient>
      <linearGradient id="clk-rim" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="#F7F8FF" stop-opacity="0.95"/>
        <stop offset="35%" stop-color="#B8BEE6" stop-opacity="0.56"/>
        <stop offset="70%" stop-color="#858DB8" stop-opacity="0.38"/>
        <stop offset="100%" stop-color="#F2F4FF" stop-opacity="0.86"/>
      </linearGradient>
      <filter id="clk-shadow" x="-12%" y="-12%" width="124%" height="128%">
        <feDropShadow dx="0" dy="5" stdDeviation="8" flood-color="#04050B" flood-opacity="0.48"/>
      </filter>
    </defs>
    <g fill-rule="evenodd" filter="url(#clk-shadow)">
      <g fill="url(#clk-fill)">${digitEls}${colonEls}</g>
      <g fill="url(#clk-sheen)">${digitEls}${colonEls}</g>
      <g fill="none" stroke="url(#clk-rim)" stroke-width="1.6" stroke-linejoin="round">${digitEls}${colonEls}</g>
    </g>
  </svg>`;
}
