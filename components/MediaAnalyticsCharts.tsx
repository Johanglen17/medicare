"use client";

import { useMemo, useState } from "react";
import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { useMediaSessions } from "@/hooks/useMediaSessions";
import { AppUser } from "@/types/user";
import { formatWatchTime } from "@/utils/format";

const DAY = 86400000;
type Group = "day" | "week" | "month";

export default function MediaAnalyticsCharts({ users }: { users: AppUser[] }) {
  const { sessions, loading, error } = useMediaSessions();
  const [days, setDays] = useState(30);
  const [group, setGroup] = useState<Group>("day");
  const data = useMemo(() => {
    const cutoff = new Date();
    cutoff.setUTCHours(0, 0, 0, 0);
    const start = cutoff.getTime() - (days - 1) * DAY;
    const buckets = new Map<string, { label: string; video: number; audio: number }>();
    const media = new Map<string, { title: string; seconds: number; kind: "video" | "audio" }>();
    const people = new Map<string, number>();
    function bucketKey(ms: number) {
      const date = new Date(ms);
      date.setUTCHours(0, 0, 0, 0);
      if (group === "week") date.setUTCDate(date.getUTCDate() - (date.getUTCDay() + 6) % 7);
      if (group === "month") date.setUTCDate(1);
      return date.toISOString().slice(0, 10);
    }
    for (let day = start; day <= cutoff.getTime(); day += DAY) {
      const key = bucketKey(day);
      if (!buckets.has(key)) buckets.set(key, { label: key, video: 0, audio: 0 });
    }
    for (const session of sessions) {
      let seconds = 0;
      for (const [day, ms] of Object.entries(session.dailyMs)) {
        const time = Date.parse(`${day}T00:00:00Z`);
        if (!Number.isFinite(time) || time < start || time > cutoff.getTime()) continue;
        const bucket = buckets.get(bucketKey(time));
        if (!bucket || !Number.isFinite(ms) || ms <= 0) continue;
        bucket[session.kind] += ms / 1000;
        seconds += ms / 1000;
      }
      if (seconds > 0) {
        const key = `${session.kind}:${session.mediaId}`;
        const item = media.get(key) ?? { title: session.title, seconds: 0, kind: session.kind };
        item.seconds += seconds;
        media.set(key, item);
        people.set(session.uid, (people.get(session.uid) ?? 0) + seconds);
      }
    }
    return {
      chart: [...buckets.values()],
      media: [...media.values()].filter((m) => m.kind === "video").sort((a, b) => b.seconds - a.seconds).slice(0, 10),
      people: [...people].sort((a, b) => b[1] - a[1]).slice(0, 10),
    };
  }, [sessions, days, group]);
  return <section className="space-y-5 rounded-xl2 border border-surface-border bg-surface-card p-5 shadow-soft">
    <div className="flex flex-wrap items-center justify-between gap-3">
      <h2 className="font-display text-lg font-semibold text-slate-900">Media activity</h2>
      <div className="flex gap-2 text-sm">
        <select aria-label="Date range" value={days} onChange={(e) => setDays(Number(e.target.value))} className="rounded-lg border border-surface-border px-3 py-2">
          <option value={7}>7 days</option><option value={30}>30 days</option><option value={90}>90 days</option>
        </select>
        <select aria-label="Group activity" value={group} onChange={(e) => setGroup(e.target.value as Group)} className="rounded-lg border border-surface-border px-3 py-2">
          <option value="day">Daily</option><option value="week">Weekly</option><option value="month">Monthly</option>
        </select>
      </div>
    </div>
    {loading ? <p className="text-sm text-slate-500">Loading media activity…</p> : error ?
      <p role="alert" className="text-sm text-red-600">Could not load media activity: {error}</p> : <>
        <p className="text-xs text-slate-500">Listening and watching time in seconds, grouped by UTC date.</p>
        <ResponsiveContainer width="100%" height={260}>
          <BarChart data={data.chart}>
            <CartesianGrid strokeDasharray="3 3" vertical={false} />
            <XAxis dataKey="label" tick={{ fontSize: 10 }} /><YAxis tick={{ fontSize: 11 }} />
            <Tooltip formatter={(v) => formatWatchTime(Number(v))} />
            <Bar dataKey="video" name="Video" stackId="time" fill="#2568e8" />
            <Bar dataKey="audio" name="Audio" stackId="time" fill="#14b8a6" />
          </BarChart>
        </ResponsiveContainer>
        <div className="grid gap-5 md:grid-cols-2">
          <div><h3 className="mb-2 font-semibold">Most watched videos</h3>
            {data.media.length === 0 ? <p className="text-sm text-slate-500">No media activity in this period.</p> : data.media.map((m, i) =>
              <div key={i} className="flex justify-between gap-3 border-b border-surface-border py-2 text-sm"><span>{m.title}</span><span>{formatWatchTime(m.seconds)}</span></div>)}
          </div>
          <div><h3 className="mb-2 font-semibold">Most active caretakers</h3>
            {data.people.length === 0 ? <p className="text-sm text-slate-500">No activity in this period.</p> : data.people.map(([uid, seconds]) =>
              <div key={uid} className="flex justify-between gap-3 border-b border-surface-border py-2 text-sm"><span>{users.find((u) => u.id === uid)?.name || uid}</span><span>{formatWatchTime(seconds)}</span></div>)}
          </div>
        </div>
      </>}
  </section>;
}
