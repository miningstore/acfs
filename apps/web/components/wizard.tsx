"use client";

import { useEffect, useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Progress } from "@/components/ui/progress";

const STORAGE_KEY = "acfs-wizard";

type InstallMode = "vibe" | "safe";

type ManifestSummary = {
  version: string;
  categories: string[];
  total_tools: number;
  install_modes: string[];
  tools_by_category: Record<
    string,
    {
      description: string;
      tool_count: number;
      tools: Array<{ name: string; description: string; install_method: string }>;
    }
  >;
};

type WizardState = {
  step: number;
  mode: InstallMode;
};

type WizardProps = {
  summary: ManifestSummary;
};

const steps = [
  {
    title: "Choose your lane",
    subtitle: "Pick the vibe or safe installation path.",
  },
  {
    title: "Prep your VPS",
    subtitle: "Get credentials and verify the machine.",
  },
  {
    title: "Install ACFS",
    subtitle: "Run the installer and watch the checklist light up.",
  },
  {
    title: "Lock it in",
    subtitle: "Confirm everything and learn what to do next.",
  },
];

const defaultState: WizardState = {
  step: 0,
  mode: "safe",
};

export function Wizard({ summary }: WizardProps) {
  const router = useRouter();
  const [state, setState] = useState<WizardState>(() => {
    if (typeof window === "undefined") return defaultState;

    const params = new URLSearchParams(window.location.search);
    const urlStep = Number(params.get("step"));
    const urlMode = params.get("mode") as InstallMode | null;
    let nextState = defaultState;

    const stored = window.localStorage.getItem(STORAGE_KEY);
    if (stored) {
      try {
        nextState = { ...nextState, ...JSON.parse(stored) } as WizardState;
      } catch {
        window.localStorage.removeItem(STORAGE_KEY);
      }
    }

    if (!Number.isNaN(urlStep)) {
      nextState.step = Math.min(Math.max(urlStep, 0), steps.length - 1);
    }

    if (urlMode === "vibe" || urlMode === "safe") {
      nextState.mode = urlMode;
    }

    return nextState;
  });
  const [copyLabel, setCopyLabel] = useState("Copy command");
  const [showNotes, setShowNotes] = useState(false);

  useEffect(() => {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));

    const params = new URLSearchParams();
    params.set("step", String(state.step));
    params.set("mode", state.mode);

    router.replace(`/?${params.toString()}`, { scroll: false });
  }, [router, state]);

  const progress = useMemo(() => {
    if (steps.length <= 1) return 100;
    return (state.step / (steps.length - 1)) * 100;
  }, [state.step]);

  const activeStep = steps[state.step];
  const modeDescription =
    state.mode === "vibe"
      ? "Passwordless sudo and permissive agent flags for throwaway VPS experiments."
      : "Standard sudo restrictions and confirmation dialogs for production-like environments.";

  const installCommand = `curl -fsSL https://acfs.sh/install | bash -s -- --mode=${state.mode}`;
  const skipUpgradeCommand = `${installCommand} --skip-ubuntu-upgrade`;

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(installCommand);
      setCopyLabel("Copied!");
      window.setTimeout(() => setCopyLabel("Copy command"), 1600);
    } catch {
      setCopyLabel("Copy failed");
      window.setTimeout(() => setCopyLabel("Copy command"), 1600);
    }
  };

  return (
    <div className="space-y-10">
      <section className="space-y-6">
        <Badge tone="teal">ACFS Wizard v{summary.version}</Badge>
        <h1 className="font-display text-4xl md:text-6xl text-ink">
          Turn a fresh Ubuntu VPS into an AI-native workstation.
        </h1>
        <p className="max-w-2xl text-lg text-muted">
          This wizard keeps the setup calm, deliberate, and beginner-friendly. We
          lean on progressive disclosure so you can start fast, then drill into
          the details only when you need them.
        </p>
        <div className="flex flex-wrap gap-3">
          <Button onClick={() => setState((prev) => ({ ...prev, step: 0 }))}>
            Start the walkthrough
          </Button>
          <Button
            variant="outline"
            onClick={() => setState((prev) => ({ ...prev, step: 2 }))}
          >
            Jump to install
          </Button>
          <Button variant="ghost" onClick={() => setState((prev) => ({ ...prev, step: 3 }))}>
            Review checklist
          </Button>
        </div>
      </section>

      <Card className="space-y-8">
        <CardHeader>
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div>
              <CardTitle>{activeStep.title}</CardTitle>
              <CardDescription>{activeStep.subtitle}</CardDescription>
            </div>
            <Badge tone="muted">
              Step {state.step + 1} of {steps.length}
            </Badge>
          </div>
          <Progress value={progress} />
        </CardHeader>
        <CardContent className="grid gap-6 md:grid-cols-[1.2fr_0.8fr]">
          <div className="space-y-5">
            {state.step === 0 && (
              <div className="space-y-4">
                <p className="text-muted">
                  Choose the installation temperament. Both modes install the
                  same tools, but they handle sudo permissions and prompts
                  differently.
                </p>
                <div className="grid gap-3 sm:grid-cols-2">
                  <button
                    className={`rounded-2xl border px-4 py-4 text-left transition hover:border-accent ${
                      state.mode === "vibe"
                        ? "border-accent bg-accent/10"
                        : "border-border"
                    }`}
                    onClick={() =>
                      setState((prev) => ({ ...prev, mode: "vibe" }))
                    }
                    type="button"
                  >
                    <div className="font-display text-lg">Vibe mode</div>
                    <p className="text-sm text-muted">
                      Fast iteration, generous defaults, best for throwaway VPS
                      experiments.
                    </p>
                  </button>
                  <button
                    className={`rounded-2xl border px-4 py-4 text-left transition hover:border-accent ${
                      state.mode === "safe"
                        ? "border-accent bg-accent/10"
                        : "border-border"
                    }`}
                    onClick={() =>
                      setState((prev) => ({ ...prev, mode: "safe" }))
                    }
                    type="button"
                  >
                    <div className="font-display text-lg">Safe mode</div>
                    <p className="text-sm text-muted">
                      More confirmations, closer to production guardrails.
                    </p>
                  </button>
                </div>
                <div className="rounded-2xl border border-border bg-white/70 p-4 text-sm text-muted">
                  {modeDescription}
                </div>
              </div>
            )}

            {state.step === 1 && (
              <div className="space-y-4">
                <p className="text-muted">
                  We assume a fresh Ubuntu 22.04+ VPS with SSH access. Gather the
                  basics before you run anything.
                </p>
                <ul className="list-disc space-y-2 pl-5 text-sm text-muted">
                  <li>SSH into the VPS as a sudo-capable user.</li>
                  <li>Check disk space: aim for at least 20GB free.</li>
                  <li>Confirm outbound HTTPS access (curl is required).</li>
                  <li>Decide whether to allow automatic Ubuntu upgrades.</li>
                </ul>
                <details className="rounded-2xl border border-border bg-white/60 p-4 text-sm">
                  <summary className="cursor-pointer font-semibold text-ink">
                    Why the Ubuntu upgrade step exists
                  </summary>
                  <p className="mt-2 text-muted">
                    ACFS upgrades systems to Ubuntu 25.10 to keep package
                    versions consistent across all installs. Use
                    <code className="ml-1 rounded bg-ink/5 px-1 py-0.5">
                      --skip-ubuntu-upgrade
                    </code>
                    if your environment requires a pinned OS version.
                  </p>
                </details>
              </div>
            )}

            {state.step === 2 && (
              <div className="space-y-4">
                <p className="text-muted">
                  Run the installer as a single command. It is idempotent and
                  keeps progress in <code className="rounded bg-ink/5 px-1">~/.acfs/state.json</code>.
                </p>
                <div className="rounded-2xl border border-border bg-ink/95 p-4 font-mono text-sm text-white">
                  {installCommand}
                </div>
                <div className="flex flex-wrap gap-3">
                  <Button variant="outline" onClick={handleCopy}>
                    {copyLabel}
                  </Button>
                  <Button
                    variant="ghost"
                    onClick={() => setShowNotes((prev) => !prev)}
                  >
                    {showNotes ? "Hide dry-run notes" : "Show dry-run notes"}
                  </Button>
                </div>
                {showNotes ? (
                  <div className="rounded-2xl border border-border bg-white/70 p-4 text-sm text-muted">
                    Use <code className="rounded bg-ink/5 px-1">--skip-ubuntu-upgrade</code> to keep the
                    current OS version, or append <code className="rounded bg-ink/5 px-1">--quiet</code> if
                    you are piping logs. Example:
                    <div className="mt-2 rounded-xl bg-ink/95 p-3 font-mono text-xs text-white">
                      {skipUpgradeCommand}
                    </div>
                  </div>
                ) : null}
                <details className="rounded-2xl border border-border bg-white/60 p-4 text-sm">
                  <summary className="cursor-pointer font-semibold text-ink">
                    Troubleshooting installer failures
                  </summary>
                  <ul className="mt-2 list-disc space-y-2 pl-5 text-muted">
                    <li>Check <code className="rounded bg-ink/5 px-1">~/.acfs/state.json</code> for last checkpoint.</li>
                    <li>Rerun the same command; completed steps are skipped.</li>
                    <li>Use <code className="rounded bg-ink/5 px-1">--quiet</code> to suppress progress output.</li>
                  </ul>
                </details>
              </div>
            )}

            {state.step === 3 && (
              <div className="space-y-4">
                <p className="text-muted">
                  Verify the toolchain, then explore the onboarding lessons.
                </p>
                <div className="grid gap-3 md:grid-cols-2">
                  <div className="rounded-2xl border border-border bg-white/70 p-4 text-sm text-muted">
                    <div className="font-display text-base text-ink">Quick checks</div>
                    <ul className="mt-2 list-disc space-y-2 pl-5">
                      <li><code className="rounded bg-ink/5 px-1">zsh --version</code></li>
                      <li><code className="rounded bg-ink/5 px-1">bun --version</code></li>
                      <li><code className="rounded bg-ink/5 px-1">tmux -V</code></li>
                      <li><code className="rounded bg-ink/5 px-1">mcp-agent-mail --version</code></li>
                    </ul>
                  </div>
                  <div className="rounded-2xl border border-border bg-white/70 p-4 text-sm text-muted">
                    <div className="font-display text-base text-ink">Next moves</div>
                    <ul className="mt-2 list-disc space-y-2 pl-5">
                      <li>Run the 9-lesson onboarding TUI.</li>
                      <li>Sync your dotfiles into <code className="rounded bg-ink/5 px-1">~/.acfs</code>.</li>
                      <li>Invite other agents and claim your first beads.</li>
                    </ul>
                  </div>
                </div>
              </div>
            )}

            <div className="flex items-center gap-3">
              <Button
                variant="outline"
                onClick={() =>
                  setState((prev) => ({
                    ...prev,
                    step: Math.max(prev.step - 1, 0),
                  }))
                }
              >
                Back
              </Button>
              <Button
                onClick={() =>
                  setState((prev) => ({
                    ...prev,
                    step: Math.min(prev.step + 1, steps.length - 1),
                  }))
                }
              >
                Next
              </Button>
            </div>
          </div>

          <div className="space-y-4">
            <Card className="space-y-4 bg-white/80">
              <CardHeader>
                <CardTitle>What gets installed</CardTitle>
                <CardDescription>
                  {summary.total_tools} tools across {summary.categories.length} categories.
                </CardDescription>
              </CardHeader>
              <CardContent className="space-y-3">
                {summary.categories.map((category) => {
                  const detail = summary.tools_by_category[category];
                  return (
                    <div
                      key={category}
                      className="rounded-2xl border border-border bg-white/70 p-3"
                    >
                      <div className="flex items-center justify-between">
                        <span className="text-sm font-semibold text-ink">
                          {detail.description}
                        </span>
                        <Badge tone="muted">{detail.tool_count} tools</Badge>
                      </div>
                      <p className="mt-2 text-xs text-muted">
                        {detail.tools.slice(0, 3).map((tool) => tool.name).join(", ")}
                        {detail.tools.length > 3 ? ", …" : ""}
                      </p>
                    </div>
                  );
                })}
              </CardContent>
            </Card>

            <div className="rounded-3xl border border-border bg-ink/90 p-4 text-white">
              <div className="text-xs uppercase tracking-[0.2em] text-white/70">
                Command recap
              </div>
              <div className="mt-3 font-mono text-sm text-white/90">
                {installCommand}
              </div>
            </div>
          </div>
        </CardContent>
      </Card>

      <section className="grid gap-4 md:grid-cols-3">
        <Card>
          <CardHeader>
            <CardTitle>Progressive disclosure</CardTitle>
            <CardDescription>
              Beginner-friendly by default, with deeper context on tap.
            </CardDescription>
          </CardHeader>
        </Card>
        <Card>
          <CardHeader>
            <CardTitle>Built for agents</CardTitle>
            <CardDescription>
              The wizard mirrors the flow of beads + Agent Mail.
            </CardDescription>
          </CardHeader>
        </Card>
        <Card>
          <CardHeader>
            <CardTitle>Idempotent installs</CardTitle>
            <CardDescription>
              Safe to rerun. Checkpoints keep it calm and predictable.
            </CardDescription>
          </CardHeader>
        </Card>
      </section>
    </div>
  );
}
