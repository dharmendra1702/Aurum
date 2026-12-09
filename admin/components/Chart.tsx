type Series = { label: string; color: string; values: number[] };

/** A small dependency-free line chart. */
export default function Chart({ labels, series }: { labels: string[]; series: Series[] }) {
  const W = 600;
  const H = 150;
  const pad = 6;
  const all = series.flatMap((s) => s.values);
  const max = Math.max(1, ...all);
  const n = Math.max(2, labels.length);
  const x = (i: number) => pad + (i * (W - pad * 2)) / (n - 1);
  const y = (v: number) => H - pad - (v / max) * (H - pad * 2);
  return (
    <div>
      <svg className="chart" viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="none" role="img" aria-label="Trend chart">
        {[0.25, 0.5, 0.75].map((f) => (
          <line key={f} x1={0} x2={W} y1={H * f} y2={H * f} stroke="#2a2a31" strokeWidth={1} />
        ))}
        {series.map((s) => (
          <polyline
            key={s.label}
            fill="none"
            stroke={s.color}
            strokeWidth={2.5}
            strokeLinejoin="round"
            points={s.values.map((v, i) => `${x(i)},${y(v)}`).join(' ')}
          />
        ))}
      </svg>
      <div className="row" style={{ fontSize: 12, color: 'var(--sub)', justifyContent: 'space-between' }}>
        <span>{labels[0] ?? ''}</span>
        <span className="row">
          {series.map((s) => (
            <span key={s.label} style={{ color: s.color }}>
              ● {s.label}
            </span>
          ))}
        </span>
        <span>{labels[labels.length - 1] ?? ''}</span>
      </div>
    </div>
  );
}
