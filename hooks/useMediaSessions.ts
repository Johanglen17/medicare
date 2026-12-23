"use client";

import { useEffect, useState } from "react";
import { collection, collectionGroup, limit, onSnapshot, orderBy, query, Timestamp, where } from "firebase/firestore";
import { db } from "@/lib/firebase";
import { MediaSession, readSession } from "@/types/media";

export function useMediaSessions(uid?: string) {
  const [sessions, setSessions] = useState<MediaSession[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  useEffect(() => {
    setLoading(true);
    setError(null);
    setSessions([]);
    const since = Timestamp.fromMillis(Date.now() - 90 * 86400000);
    const q = uid
      ? query(collection(db, "users", uid, "playbackSessions"), orderBy("lastActivityAt", "desc"), limit(100))
      : query(collectionGroup(db, "playbackSessions"), where("lastActivityAt", ">=", since), orderBy("lastActivityAt", "desc"));
    return onSnapshot(q, (snap) => {
      setSessions(snap.docs.map((d) => readSession(d.id, uid ?? d.ref.parent.parent?.id ?? "", d.data()))
        .filter((s): s is MediaSession => s !== null));
      setLoading(false);
    }, (err) => {
      setError(err.message);
      setLoading(false);
    });
  }, [uid]);
  return { sessions, loading, error };
}
