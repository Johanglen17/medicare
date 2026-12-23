import { DocumentData } from "firebase/firestore";
import { MediaTotals, readMediaTotals } from "@/types/media";

export type UserRole = "admin" | "caretaker";

export interface AppUser {
  id: string;
  name: string;
  email: string;
  role: UserRole;
  watchTimeSeconds: number;
  createdAt: number; // ms epoch, converted from Firestore Timestamp
  lastWatched: number | null;
  media: MediaTotals;
  approvalStatus: string | null;
}

export function readAppUser(id: string, data: DocumentData): AppUser {
  return {
    id, name: data.name ?? "", email: data.email ?? "", role: data.role ?? "caretaker",
    watchTimeSeconds: data.watchTimeSeconds ?? 0,
    createdAt: data.createdAt?.toMillis?.() ?? 0,
    lastWatched: data.lastWatched?.toMillis?.() ?? null,
    media: readMediaTotals(data), approvalStatus: data.approvalStatus ?? null,
  };
}

export interface CreateUserInput {
  name: string;
  email: string;
  password: string;
}

export interface UpdateUserInput {
  name?: string;
  email?: string;
}

