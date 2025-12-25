import * as React from "react";
import { cn } from "@/lib/utils";

type ButtonVariant = "primary" | "ghost" | "outline";

type ButtonProps = React.ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: ButtonVariant;
};

export function Button({
  className,
  variant = "primary",
  ...props
}: ButtonProps) {
  const base =
    "inline-flex items-center justify-center gap-2 rounded-full px-5 py-2 text-sm font-semibold transition hover:-translate-y-0.5 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2";
  const variants: Record<ButtonVariant, string> = {
    primary:
      "bg-accent text-white shadow-[0_12px_28px_rgba(226,122,43,0.35)] focus-visible:outline-accent",
    ghost:
      "text-ink hover:bg-accent/10 focus-visible:outline-accent",
    outline:
      "border border-border text-ink hover:border-accent hover:text-accent focus-visible:outline-accent",
  };

  return (
    <button
      className={cn(base, variants[variant], className)}
      {...props}
    />
  );
}
