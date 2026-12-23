"use client";

import { useEffect, useState } from "react";
import { collection, onSnapshot } from "firebase/firestore";
import { db } from "@/lib/firebase";

export interface MediaItem {
  id: string;
  title: string;
  kind: "video" | "audio";
  durationMs: number;
  watchSeconds: number;
  plays: number;
  completions: number;
  completionPercent: number;
  lastActivityAt: number | null;
}

export function useMediaItems(uid: string) {
  const [items, setItems] = useState<MediaItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  useEffect(() => {
    setLoading(true);
    setItems([]);
    setError(null);
    return onSnapshot(collection(db, "users", uid, "mediaAnalytics"), (snap) => {
      setItems(snap.docs.flatMap((d) => {
        const m = d.data();
        if (m.kind !== "video" && m.kind !== "audio") return [];
        return [{ id: d.id, title: m.title ?? "Untitled media", kind: m.kind,
          durationMs: m.durationMs ?? 0, watchSeconds: m.watchSeconds ?? 0,
          plays: m.plays ?? 0, completions: m.completions ?? 0,
          completionPercent: m.completionPercent ?? 0, lastActivityAt: m.lastActivityAt?.toMillis?.() ?? null }];
      }));
      setLoading(false);
    }, (e) => { setError(e.message); setLoading(false); });
  }, [uid]);
  return { items, loading, error };
}
