export type Role = "rider" | "support_agent" | "administrator";
export type Payment = {
  status: string;
  amount_paise: number;
  upi_reference: string;
  initiated_at: string;
};
export type Trip = {
  trip_ref: string;
  city: string;
  pickup: string;
  destination: string;
  service_type: string;
  driver_name: string;
  vehicle_ref: string;
  distance_metres: number;
  trip_at: string;
  started_at: string | null;
  completed_at: string | null;
  cancelled_at: string | null;
  fare_paise: number;
  fare_components: Record<string, number>;
  payments: Payment[];
};
export type Ticket = {
  revision?: number;
  ref: string;
  trip: string;
  category: string;
  opened: string;
  status: string;
  queue: string | null;
  rider: string;
  messages: { sender: string; text: string; at: string }[];
  note?: string;
  receipt?: string;
  amount?: number;
  offer?: string;
  rating?: number;
  summary?: string;
};
export type Stats = {
  periods?: Record<string, Stats>;
  invites?: number;
  referrals?: number;
  mean_seconds?: number | null;
  median_auto?: number | null;
  live?: Record<string, number>;
  contacts: number;
  roots: number;
  eligible: number;
  mature: number;
  repeats: number;
  completed: number;
  human: number;
  ratings: number;
  positive: number;
  categories: Record<string, number>;
};
export type Space = {
  reported?: string;
  benchmark?: {
    name: string;
    model: string;
    prompt: string;
    count: number;
    passed: number;
    metrics: Record<string, string>;
    segments: { name: string; count: number; passed: number }[];
    failures: { id: string; reason: string }[];
  };
  runs?: {
    run_ref: string;
    dataset_version: string;
    model_id: string;
    status: string;
    expected_case_count: number;
    evaluation_results: {
      passed: boolean;
      classification_correct: boolean | null;
      resolution_correct: boolean | null;
      latency_ms: number | null;
    }[];
  }[];
  role: Role;
  preview: boolean;
  name: string;
  trips: Trip[];
  cases: Ticket[];
  stats?: Stats;
};
export type Action = (
  op: string,
  fields?: Record<string, string | number>,
) => Promise<boolean>;
export type View = {
  data: Space;
  go: (screen: number, ref?: string) => void;
  act: Action;
  busy: boolean;
  selected: string;
};
export async function request(
  op: string,
  fields: Record<string, string | number> = {},
): Promise<Space> {
  const r = await fetch("/api/workspace", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ op, ...fields }),
    signal: AbortSignal.timeout(80000),
    cache: "no-store",
  });
  if (!r.ok)
    throw Error(
      r.status === 429
        ? "Demo quota reached. Please try again later."
        : r.status === 401
          ? "Session expired. Choose your role again."
          : r.status === 409
            ? "This case changed. Reload before continuing."
            : "Workspace unavailable. Check your connection and reload before resubmitting.",
    );
  return r.json();
}
