import { readFile } from "fs/promises";
import path from "path";
import { Wizard } from "@/components/wizard";

type ManifestSummary = Parameters<typeof Wizard>[0]["summary"];

async function loadManifestSummary(): Promise<ManifestSummary> {
  const fallback: ManifestSummary = {
    version: "1.0.0",
    categories: [],
    total_tools: 0,
    install_modes: ["vibe", "safe"],
    tools_by_category: {},
  };

  try {
    const summaryPath = path.resolve(
      process.cwd(),
      "../scripts/generated/manifest-summary.json"
    );
    const raw = await readFile(summaryPath, "utf8");
    return JSON.parse(raw) as ManifestSummary;
  } catch {
    return fallback;
  }
}

export default async function Home() {
  const summary = await loadManifestSummary();
  return (
    <div className="px-4 pb-24 pt-16 md:px-10">
      <main className="mx-auto flex w-full max-w-6xl flex-col gap-12">
        <Wizard summary={summary} />
      </main>
    </div>
  );
}
