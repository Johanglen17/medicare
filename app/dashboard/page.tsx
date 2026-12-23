"use client";

import { useMemo } from "react";
import { Users, Activity, Clock, PlayCircle, Headphones, CheckCircle, Video, UserCheck, Clock3 } from "lucide-react";
import { useUsers } from "@/hooks/useUsers";
import StatCard from "@/components/StatCard";
import { formatWatchTime, formatDateTime } from "@/utils/format";
import Link from "next/link";

const WEEK_MS = 7 * 24 * 60 * 60 * 1000;

export default function DashboardPage() {
  const { users, loading, error } = useUsers();

  const stats = useMemo(() => {
    const now = Date.now();
    return users.reduce((s, u) => {
      const last = Math.max(u.media.lastLoginAt ?? 0, u.media.lastActivityAt ?? 0);
      s.active += last > 0 && now - last < WEEK_MS ? 1 : 0;
      s.approved += u.approvalStatus === "approved" ? 1 : 0;
      s.pending += u.approvalStatus === "pending" ? 1 : 0;
      s.hasApproval ||= u.approvalStatus !== null;
      s.video += u.media.videoWatchSeconds;
      s.audio += u.media.audioWatchSeconds;
      s.videoPlays += u.media.videoPlays;
      s.audioPlays += u.media.audioPlays;
      s.completed += u.media.completedVideos;
      return s;
    }, { total: users.length, active: 0, approved: 0, pending: 0, hasApproval: false,
      video: 0, audio: 0, videoPlays: 0, audioPlays: 0, completed: 0 });
  }, [users]);

  const recentlyWatched = useMemo(
    () =>
      [...users]
        .filter((u) => u.media.lastActivityAt)
        .sort((a, b) => (b.media.lastActivityAt ?? 0) - (a.media.lastActivityAt ?? 0))
        .slice(0, 6),
    [users]
  );

  if (error) return <p role="alert" className="text-sm text-red-600">Could not load caretakers: {error}</p>;

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard label="Registered caretakers" value={loading ? "…" : String(stats.total)} icon={Users} />
        {stats.hasApproval && <StatCard label="Approved caretakers" value={String(stats.approved)} icon={UserCheck} />}
        {stats.hasApproval && <StatCard label="Pending approvals" value={String(stats.pending)} icon={Clock3} />}
        <StatCard
          label="Active in last 7 days"
          value={String(stats.active)}
          icon={Activity}
          accent="emerald"
        />
        <StatCard
          label="Video watch time"
          value={formatWatchTime(stats.video)}
          icon={Clock}
          accent="amber"
        />
        <StatCard
          label="Audio listening time"
          value={formatWatchTime(stats.audio)}
          icon={Headphones}
        />
        <StatCard
          label="Video plays"
          value={String(stats.videoPlays)}
          icon={Video}
          accent="slate"
        />
        <StatCard label="Audio plays" value={String(stats.audioPlays)} icon={PlayCircle} />
        <StatCard label="Completed videos" value={String(stats.completed)} icon={CheckCircle} />
      </div>

      <div className="rounded-xl2 border border-surface-border bg-surface-card p-5 shadow-soft">
        <div className="mb-4 flex items-center justify-between">
          <h2 className="font-display text-base font-semibold text-slate-900">
            Recent Activity
          </h2>
          <Link
            href="/dashboard/users"
            className="focus-ring text-sm font-medium text-brand-600 hover:text-brand-700"
          >
            View all users →
          </Link>
        </div>

        {loading && (
          <p className="py-6 text-center text-sm text-slate-400">Loading…</p>
        )}

        {!loading && recentlyWatched.length === 0 && (
          <p className="py-6 text-center text-sm text-slate-400">
            No activity yet — activity appears here once caretakers start
            watching videos in the app.
          </p>
        )}

        <ul className="divide-y divide-surface-border">
          {recentlyWatched.map((u) => (
            <li key={u.id} className="flex items-center justify-between py-3">
              <div className="flex items-center gap-3">
                <div className="flex h-8 w-8 items-center justify-center rounded-full bg-brand-50 text-xs font-semibold text-brand-700">
                  {u.name?.[0]?.toUpperCase() ?? "?"}
                </div>
                <p className="text-sm text-slate-700">
                  <span className="font-medium text-slate-900">{u.name}</span>{" "}
                  used training materials
                </p>
              </div>
              <span className="text-xs text-slate-400">
                  {formatDateTime(u.media.lastActivityAt)}
              </span>
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}
