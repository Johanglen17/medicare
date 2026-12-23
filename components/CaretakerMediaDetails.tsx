"use client";

import { useState } from "react";
import { useMediaItems } from "@/hooks/useMediaItems";
import { useMediaSessions } from "@/hooks/useMediaSessions";
import { formatDateTime, formatWatchTime } from "@/utils/format";

export default function CaretakerMediaDetails({ uid }: { uid: string }) {
  const media = useMediaItems(uid);
  const history = useMediaSessions(uid);
  const [sort, setSort] = useState("recent");
  const [days, setDays] = useState(30);
  const items = [...media.items].sort((a, b) => sort === "time" ? b.watchSeconds - a.watchSeconds :
    sort === "title" ? a.title.localeCompare(b.title) : (b.lastActivityAt ?? 0) - (a.lastActivityAt ?? 0));
  const sessions = history.sessions.filter((s) => s.lastActivityAt >= Date.now() - days * 86400000);
  return <div className="space-y-4">
    <section className="space-y-4 rounded-xl2 border border-surface-border bg-surface-card p-5 shadow-soft">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2 className="font-display text-lg font-semibold">Media statistics</h2>
        <select value={sort} onChange={(e) => setSort(e.target.value)} aria-label="Sort media" className="rounded-lg border border-surface-border px-3 py-2 text-sm">
          <option value="recent">Most recent</option><option value="time">Most time</option><option value="title">Title</option>
        </select>
      </div>
      {media.loading ? <p>Loading media…</p> : media.error ? <p role="alert">Could not load media: {media.error}</p> : items.length === 0 ? <p className="text-sm text-slate-500">No media activity recorded.</p> :
        (["video", "audio"] as const).map((kind) => <div key={kind} className="space-y-3">
          <h3 className="font-semibold capitalize">{kind} resources</h3>
          {items.filter((m) => m.kind === kind).length === 0 && <p className="text-sm text-slate-500">No {kind} activity.</p>}
          {items.filter((m) => m.kind === kind).map((m) => <div key={m.id} className="rounded-lg border border-surface-border p-4 text-sm">
            <div className="font-semibold text-slate-900">{m.title}</div>
            <p className="mt-1 text-slate-500">Duration {formatWatchTime(m.durationMs / 1000)} · Time {formatWatchTime(m.watchSeconds)} · Plays {m.plays} · Completions {m.completions}</p>
            <div className="mt-3 flex items-center gap-3"><div className="h-2 flex-1 rounded-full bg-slate-100"><div className="h-2 rounded-full bg-brand-600" style={{ width: `${Math.max(0, Math.min(100, m.completionPercent))}%` }} /></div><span>{Math.round(m.completionPercent)}%</span></div>
            <p className="mt-2 text-xs text-slate-500">Last activity {formatDateTime(m.lastActivityAt)}</p>
          </div>)}
        </div>)}
    </section>
    <section className="space-y-3 rounded-xl2 border border-surface-border bg-surface-card p-5 shadow-soft">
      <div className="flex items-center justify-between gap-3"><h2 className="font-display text-lg font-semibold">Recent playback sessions</h2>
        <select value={days} onChange={(e) => setDays(Number(e.target.value))} aria-label="Session date range" className="rounded-lg border border-surface-border px-3 py-2 text-sm"><option value={7}>7 days</option><option value={30}>30 days</option><option value={90}>90 days</option></select>
      </div>
      {history.loading ? <p>Loading sessions…</p> : history.error ? <p role="alert">Could not load sessions: {history.error}</p> : sessions.length === 0 ? <p className="text-sm text-slate-500">No sessions in this period.</p> : sessions.map((s) =>
        <div key={s.id} className="flex flex-wrap justify-between gap-2 border-b border-surface-border py-2 text-sm"><span>{s.title} <span className="capitalize text-slate-500">· {s.kind}</span></span><span className="text-slate-500">{formatWatchTime(s.watchMs / 1000)} · {formatDateTime(s.lastActivityAt)}</span></div>)}
      <p className="text-xs text-slate-500">Shows up to 100 most recent sessions.</p>
    </section>
  </div>;
}
