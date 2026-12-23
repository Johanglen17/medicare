"use client";

import { useEffect, useState } from "react";
import { collection, onSnapshot, query, where } from "firebase/firestore";
import { db } from "@/lib/firebase";
import { AppUser, readAppUser } from "@/types/user";

export function useUsers() {
  const [users, setUsers] = useState<AppUser[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    // Only caretakers show up in user-management views — admin accounts
    // are excluded so they don't appear in the caretaker table/rankings.
    const q = query(collection(db, "users"), where("role", "==", "caretaker"));

    const unsubscribe = onSnapshot(
      q,
      (snapshot) => {
        const rows: AppUser[] = snapshot.docs.map((d) => {
          const data = d.data();
          return readAppUser(d.id, data);
        });
        setUsers(rows);
        setLoading(false);
      },
      (err) => { setError(err.message); setLoading(false); }
    );

    return unsubscribe;
  }, []);

  return { users, loading, error };
}
