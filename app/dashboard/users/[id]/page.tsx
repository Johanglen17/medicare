"use client";

import { useMemo } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { Video, Headphones, Play, Music2, Clock } from "lucide-react";
import { useUsers } from "@/hooks/useUsers";
import StatCard from "@/components/StatCard";
import { formatWatchTime, formatDateTime } from "@/utils/format";
import CaretakerMediaDetails from "@/components/CaretakerMediaDetails";

export default function UserDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { users, loading, error } = useUsers();

  const user = useMemo(() => users.find((u) => u.id === id), [users, id]);

  if (loading) {
    return <p className="py-10 text-center text-sm text-slate-400">Loading caretaker…</p>;
  }
  if (error) {
    return <p role="alert" className="text-sm text-red-600">Could not load caretaker: {error}</p>;
  }
  if (!user) {
    return (
      <p className="py-10 text-center text-sm text-slate-400">
        Caretaker not found.
      </p>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <Link
            href="/dashboard/users"
            className="text-sm text-brand-600 hover:text-brand-700"
          >
            ← Back to caretakers
          </Link>
          <h1 className="font-display text-xl font-semibold text-slate-900 mt-1">
            {user.name}
          </h1>
          <p className="text-sm text-slate-500">{user.email}</p>
          <p className="text-xs text-slate-400 mt-1">
            Last login: {formatDateTime(user.media.lastLoginAt)}
          </p>
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard
          label="Total video watch time"
          value={formatWatchTime(user.media.videoWatchSeconds)}
          icon={Video}
          accent="amber"
        />
        <StatCard
          label="Total audio listening time"
          value={formatWatchTime(user.media.audioWatchSeconds)}
          icon={Headphones}
        />
        <StatCard
          label="Video plays"
          value={String(user.media.videoPlays)}
          icon={Play}
          accent="slate"
        />
        <StatCard
          label="Audio plays"
          value={String(user.media.audioPlays)}
          icon={Music2}
        />
        <StatCard
          label="Last media activity"
          value={formatDateTime(user.media.lastActivityAt)}
          icon={Clock}
        />
      </div>

      <CaretakerMediaDetails uid={user.id} />
    </div>
  );
}
