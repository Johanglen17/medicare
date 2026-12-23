import { DocumentData } from "firebase/firestore";

export interface MediaTotals {
  videoWatchSeconds: number;
  audioWatchSeconds: number;
  videoPlays: number;
  audioPlays: number;
  uniqueVideos: number;
  completedVideos: number;
  lastLoginAt: number | null;
  lastActivityAt: number | null;
}

export interface MediaSession {
  id: string;
  uid: string;
  mediaId: string;
  title: string;
  kind: "video" | "audio";
  durationMs: number;
  watchMs: number;
  positionMs: number;
  completed: boolean;
  startedAt: number;
  lastActivityAt: number;
  dailyMs: Record<string, number>;
}

export function readMediaTotals(data: DocumentData): MediaTotals {
  const t = data.mediaTotals ?? {};
  return {
    videoWatchSeconds: t.videoWatchSeconds ?? 0,
    audioWatchSeconds: t.audioWatchSeconds ?? 0,
    videoPlays: t.videoPlays ?? 0,
    audioPlays: t.audioPlays ?? 0,
    uniqueVideos: t.uniqueVideos ?? 0,
    completedVideos: t.completedVideos ?? 0,
    lastLoginAt: t.lastLoginAt?.toMillis?.() ?? null,
    lastActivityAt: t.lastActivityAt?.toMillis?.() ?? null,
  };
}

export function readSession(id: string, uid: string, data: DocumentData): MediaSession | null {
  if (data.kind !== "video" && data.kind !== "audio") return null;
  return {
    id, uid, kind: data.kind, mediaId: data.mediaId ?? "", title: data.title ?? "Untitled media",
    durationMs: data.durationMs ?? 0, watchMs: data.watchMs ?? 0, positionMs: data.positionMs ?? 0,
    completed: data.completed === true, startedAt: data.startedAt?.toMillis?.() ?? 0,
    lastActivityAt: data.lastActivityAt?.toMillis?.() ?? 0, dailyMs: data.dailyMs ?? {},
  };
}
