import { ReactNode } from "react";
export function Icon({ name }: { name: string }) {
  return (
    <span aria-hidden="true" className="material-symbols-outlined">
      {name}
    </span>
  );
}
export function Brand({ subtitle }: { subtitle: string }) {
  return (
    <div className="flex items-center gap-3">
      <span className="bg-black text-white rounded-xl grid place-items-center size-10 shrink-0">
        <Icon name="shield_with_heart" />
      </span>
      <div>
        <h2>Uber AI Resolve</h2>
        <small>{subtitle}</small>
      </div>
    </div>
  );
}
export function Badge({
  children,
  tone = "",
  icon,
}: {
  children: ReactNode;
  tone?: string;
  icon?: string;
}) {
  return (
    <span className={"tag " + tone}>
      {icon && <Icon name={icon} />}
      {children}
    </span>
  );
}
export function Row({
  label,
  children,
}: {
  label: string;
  children: ReactNode;
}) {
  return (
    <div className="line">
      <p>{label}</p>
      <strong>{children}</strong>
    </div>
  );
}
export function Back({
  title,
  detail,
  go,
}: {
  title: string;
  detail: string;
  go: () => void;
}) {
  return (
    <header className="bar">
      <button className="w-11" onClick={go} aria-label="Back">
        <Icon name="arrow_back" />
      </button>
      <div>
        <h1 className="text-base">{title}</h1>
        <small>{detail}</small>
      </div>
    </header>
  );
}
export const money = (n: number) =>
  new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    minimumFractionDigits: 0,
    maximumFractionDigits: 2,
  }).format(n / 100);
export const when = (s: string) =>
  new Date(s).toLocaleString("en-IN", {
    day: "numeric",
    month: "short",
    hour: "2-digit",
    minute: "2-digit",
    timeZone: "Asia/Kolkata",
  });
export const label = (s: string) =>
  s.replaceAll("_", " ").replace(/^./, (v) => v.toUpperCase());
